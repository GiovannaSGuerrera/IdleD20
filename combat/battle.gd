extends RefCounted
## A round advances once per tick. Events are plain data for any presentation.

enum Result { ACTIVE, VICTORY, DEFEAT }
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
	_turn(allies, enemies, events)
	_turn(enemies, allies, events)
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
		if actor.cooldown == 0 and actor.role == "heal" and wounded.hp * 2 <= wounded.max_hp:
			var amount := mini(actor.power * 2, wounded.max_hp - wounded.hp)
			wounded.hp += amount
			actor.cooldown = 3
			events.append({"action": "heal", "source": actor.name, "target": wounded.name, "amount": amount})
			continue
		var target: Dictionary = targets[0]
		var power: int = actor.power
		var action := "attack"
		if actor.cooldown == 0:
			match actor.role:
				"guard":
					actor.shield = actor.power
					action = "guard"
				"burst", "flank", "pierce":
					power += maxi(1, power / 2)
					action = actor.role
			if action != "attack":
				actor.cooldown = 3
		if actor.role == "flank":
			target = targets.back()
		var armor: int = target.armor + (2 if target.position == 0 else 0)
		if action == "pierce":
			armor /= 2
		var roll := rng.randi_range(1, 20)
		var raw := damage(power, armor, roll)
		var absorbed := mini(raw, target.shield)
		target.shield -= absorbed
		var dealt := mini(target.hp, raw - absorbed)
		target.hp -= dealt
		events.append({"action": action, "source": actor.name, "target": target.name,
			"amount": dealt, "roll": roll, "absorbed": absorbed})

func _most_wounded(team: Array[Dictionary]) -> Dictionary:
	var living := _living(team)
	var weakest := living[0]
	for unit in living:
		if unit.hp * weakest.max_hp < weakest.hp * unit.max_hp:
			weakest = unit
	return weakest

func _living(team: Array[Dictionary]) -> Array[Dictionary]:
	return team.filter(func(unit: Dictionary) -> bool: return unit.hp > 0)
