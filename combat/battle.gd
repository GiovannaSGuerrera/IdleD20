extends RefCounted
## A round advances once per tick. Events are plain data for any presentation.

enum Result { ACTIVE, VICTORY, DEFEAT }
const Passives = preload("res://combat/passives.gd")
const ROUND_LIMIT := 80
var allies: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var round_number := 0
var result := Result.ACTIVE
var rng := RandomNumberGenerator.new()

func _init(party: Array, opponents: Array, seed_value: int) -> void:
	rng.seed = seed_value
	allies = _prepare(party)
	enemies = _prepare(opponents)

func _prepare(team: Array) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	for index in team.size():
		var unit: Dictionary = team[index].duplicate(true)

		unit.merge({"hp": unit.max_hp, "position": unit.get("position", index), "shield": 0,
			"cooldown": 0}, true)
		units.append(unit)
	return units

static func damage(power: int, armor: int, roll: int) -> int:
	if roll == 1:
		return 0
	return maxi(1, power * (2 if roll == 20 else 1) - armor)

func tick() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if result != Result.ACTIVE:
		return events
	round_number += 1
	var ambushers := enemies.filter(func(unit: Dictionary) -> bool: return unit.get("ambush", false))
	var defenders := enemies.filter(func(unit: Dictionary) -> bool: return not unit.get("ambush", false))
	_turn(ambushers, allies, events)
	_turn(allies, enemies, events)
	_turn(defenders, allies, events)
	if _living(enemies).is_empty():
		result = Result.VICTORY
	elif _living(allies).is_empty() or round_number >= ROUND_LIMIT:
		result = Result.DEFEAT
	return events

func _turn(team: Array[Dictionary], opposition: Array[Dictionary], events: Array[Dictionary]) -> void:
	var actors := _living(team)
	actors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.speed == b.speed:
			return a.position < b.position
		return a.speed > b.speed)
	for actor in actors:
		var targets := _living(opposition)
		if targets.is_empty():
			return
		actor.cooldown = maxi(0, actor.cooldown - 1)
		var wounded := _most_wounded(team)
		var hero: bool = actor.has("class")
		if hero and actor.cooldown == 0 and _support(actor, wounded, team, events):
			continue
		if actor.cooldown == 0 and actor.role == "heal" and wounded.hp * 2 <= wounded.max_hp:
			var amount := Passives.healing(actor, wounded, actor.power * 2)
			wounded.hp += amount
			actor.cooldown = 3
			events.append({"action": "heal", "skill": "Prece Vital", "source": actor.name, "target": wounded.name, "amount": amount})
			continue
		var target: Dictionary = targets[0]
		var power: int = actor.power
		var action := "attack"
		var skill := ""
		if actor.cooldown == 0:
			match actor.role:
				"guard":
					actor.shield = Passives.shield(actor, actor, actor.power)
					action = "guard"
				"burst", "flank", "pierce":
					power += maxi(1, power / 2)
					action = actor.role
			if action != "attack":
				actor.cooldown = 3
		if actor.role == "flank":
			target = targets.back()
		if hero and action == "attack":
			match actor.role:
				"flank":
					if actor.hp * 2 <= actor.max_hp and actor.shield == 0:
						actor.shield = maxi(1, actor.power / 3)
						skill = "Dança das Sombras"
						action = "flank"
					elif round_number % 3 == 2:
						target.exposed = maxi(target.get("exposed", 0), actor.power / 4)
						skill = "Corte Venenoso"
						action = "flank"
				"pierce":
					if round_number % 3 == 2:
						target.exposed = maxi(target.get("exposed", 0), actor.power / 3)
						skill = "Marca da Caçada"
						action = "pierce"
					elif target.speed > 1:
						target.speed -= 1
						skill = "Armadilha Enraizante"
						action = "pierce"
		if hero and actor.cooldown == 3 and action != "attack":
			match actor.role:
				"guard":
					skill = "Golpe Radiante" if target.hp * 3 <= target.max_hp else "Juramento do Guardião"
					if skill == "Golpe Radiante":
						power += actor.power / 2
				"burst":
					skill = "Lança Arcana"
					if target.armor >= 8 and targets.size() == 1:
						skill = "Ruptura Elemental"
						target.armor = maxi(0, target.armor - maxi(1, actor.power / 4))
					elif targets.size() > 1:
						skill = "Chuva de Brasas"
						for extra in targets.slice(1):
							_strike(actor, extra, actor.power / 2, "burst", skill, events)
				"flank":
					skill = "Execução Silenciosa" if target.hp * 3 <= target.max_hp else "Lâmina Oculta"
					if skill == "Execução Silenciosa":
						power += actor.power / 2
				"pierce":
					skill = "Disparo Perfurante"
					if targets.size() > 1:
						skill = "Rajada de Flechas"
						_strike(actor, targets.back(), actor.power / 2, "pierce", skill, events)
		_strike(actor, target, power, action, skill, events)

func _strike(actor: Dictionary, target: Dictionary, power: int, action: String, skill: String, events: Array[Dictionary]) -> void:
	var armor: int = target.armor + (2 if target.position == 0 else 0)
	if action == "pierce":
		armor /= 2
	var roll := rng.randi_range(1, 20)
	var raw := Passives.outgoing(actor, target, action, roll, damage(power, armor, roll))
	if raw > 0 and skill not in ["Marca da Caçada", "Corte Venenoso"] and target.get("exposed", 0) > 0:
		raw += target.exposed
		target.exposed = 0
	raw = Passives.incoming(target, raw)
	var absorbed := mini(raw, target.shield)
	target.shield -= absorbed
	var dealt := mini(target.hp, raw - absorbed)
	target.hp -= dealt
	events.append({"action": action, "source": actor.name, "target": target.name,
		"skill": skill, "amount": dealt, "roll": roll, "absorbed": absorbed})

func _most_wounded(team: Array[Dictionary]) -> Dictionary:
	var living := _living(team)
	var weakest := living[0]
	for unit in living:
		if unit.hp * weakest.max_hp < weakest.hp * unit.max_hp:
			weakest = unit
	return weakest

func _living(team: Array[Dictionary]) -> Array[Dictionary]:
	return team.filter(func(unit: Dictionary) -> bool: return unit.hp > 0)

func _support(actor: Dictionary, wounded: Dictionary, team: Array[Dictionary], events: Array[Dictionary]) -> bool:
	var skill := ""
	var target := wounded
	var amount := 0
	var action := "guard"
	match actor.role:
		"guard":
			if wounded != actor and wounded.hp * 2 <= wounded.max_hp and wounded.shield == 0:
				skill = "Luz Restauradora"
				action = "heal"
				amount = mini(actor.power, wounded.max_hp - wounded.hp)
			elif wounded != actor and wounded.hp < wounded.max_hp and wounded.shield == 0:
				skill = "Aura da Coragem"
				amount = maxi(1, actor.power / 2)
		"burst":
			if actor.hp * 2 <= actor.max_hp and actor.shield == 0:
				skill = "Barreira Etérea"
				target = actor
				amount = actor.power
		"heal":
			if wounded.hp * 3 <= wounded.max_hp:
				skill = "Segundo Alento"
				action = "heal"
				amount = mini(actor.power * 3, wounded.max_hp - wounded.hp)
			elif round_number % 3 == 1 and wounded.hp * 2 > wounded.max_hp and team.size() > 1 and wounded.shield == 0:
				skill = "Santuário Luminoso"
				amount = actor.power / 2
			elif wounded.hp * 2 > wounded.max_hp and wounded.hp < wounded.max_hp:
				skill = "Bênção da Aurora"
				action = "heal"
				amount = mini(actor.power, wounded.max_hp - wounded.hp)
	if skill.is_empty():
		return false
	if action == "heal":
		amount = Passives.healing(actor, target, amount)
		target.hp += amount
	else:
		amount = Passives.shield(actor, target, amount)
		target.shield = amount
	actor.cooldown = 3
	events.append({"action": action, "skill": skill, "source": actor.name, "target": target.name, "amount": amount})
	return true
