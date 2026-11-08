extends RefCounted

const Battle = preload("res://combat/battle.gd")
const Heroes = preload("res://data/heroes.gd")
const Gear = preload("res://campaign/gear.gd")
const REGIONS := ["Estrada de Sal", "Bosque das Cinzas", "Faróis Afogados"]
const INVENTORY_LIMIT := 100
const RECOVERY_SECONDS := 10

const PRESTIGE_STAGE := 21
var prestige := 0
var stage := 1
var recovery_until := 0
var selected: Array[int] = [0, 1, 3]
var positions: Array[int] = [0, 1, 2]
var xp := [0, 0, 0, 0, 0]
var inventory: Array = []
var equipped := [{}, {}, {}, {}, {}]
var last_loot := {}
var battle: Battle

func region() -> String:
	return REGIONS[((stage - 1) / 5) % REGIONS.size()]

func start(seed_value: int, now: int = 0) -> bool:
	if active() or recovery_remaining(now) > 0:
		return false
	recovery_until = 0
	last_loot = {}
	var allies: Array[Dictionary] = []
	for slot in selected.size():
		var index := selected[slot]
		var hero: Dictionary = Heroes.ROSTER[index].duplicate()
		hero.position = positions[slot]
		var level := level_of(index)
		hero.max_hp += 9 * (level - 1) + prestige * 4
		hero.power += 3 * (level - 1) + prestige
		hero.armor += level - 1
		for item in equipped[index].values():
			var bonuses := Gear.bonus(item)
			for stat in bonuses:
				hero[stat] += bonuses[stat]
		allies.append(hero)
	var boss := stage % 5 == 0
	var enemy := {"name": "Sentinela do Eclipse" if boss else "Errante de Sal",
		"role": "guard" if boss else "attack", "max_hp": 46 + 16 * stage + (40 if boss else 0),
		"power": 9 + stage * 3, "armor": 2 + stage / 3, "speed": 2}
	var enemies: Array[Dictionary] = [enemy]
	if stage % 3 == 0:
		enemies.append({"name": "Espectro da Orla", "role": "flank", "max_hp": 25 + stage * 7,
			"power": 5 + stage * 2, "armor": stage / 4, "speed": 4})
	if stage >= 8 and stage % 4 == 0:
		enemies.append({"name": "Batedor da Névoa", "role": "flank", "ambush": true,
			"max_hp": 26 + stage * 6, "power": 8 + stage * 2, "armor": stage / 5, "speed": 6})
	if stage >= 10 and boss:
		enemy.armor += stage / 2
		enemies.append({"name": "Vigia da Maré", "role": "heal", "ambush": true,
			"max_hp": 35 + stage * 9, "power": 8 + stage * 2, "armor": stage / 4, "speed": 4})
	battle = Battle.new(allies, enemies, seed_value)
	return true

func tick(now: int = 0) -> Array[Dictionary]:
	if not active():
		return []
	var events := battle.tick()
	if battle.result != Battle.Result.ACTIVE:
		var won := battle.result == Battle.Result.VICTORY
		var reward := mini(28, 12 + stage * 3) if won else 5
		for index in selected:
			xp[index] += reward
		if won:
			if inventory.size() < INVENTORY_LIMIT:
				last_loot = Gear.roll(battle.rng, stage)
				inventory.append(last_loot)
			stage += 1
		else:
			recovery_until = now + RECOVERY_SECONDS
	return events

func recovery_remaining(now: int) -> int:
	return clampi(recovery_until - now, 0, RECOVERY_SECONDS)

func active() -> bool:
	return battle != null and battle.result == Battle.Result.ACTIVE

func level_of(index: int) -> int:
	return 1 + xp[index] / 35

func set_party(party: Array[int], slots: Array[int] = []) -> bool:
	if active() or not _valid_party(party):
		return false
	if slots.is_empty():
		slots.assign(range(party.size()))
	if not _valid_positions(slots, party.size()):
		return false
	selected = party.duplicate()
	positions = slots.duplicate()
	return true

func equip(hero: int, index: int) -> bool:
	if active() or hero < 0 or hero >= equipped.size() or index < 0 or index >= inventory.size():
		return false
	var item: Dictionary = inventory[index]
	if not Gear.eligible(item, hero):
		return false
	var slot := Gear.slot(item)
	var previous: Dictionary = equipped[hero].get(slot, {})
	inventory.remove_at(index)
	if not previous.is_empty():
		inventory.append(previous)
	equipped[hero][slot] = item
	return true

func unequip(hero: int, slot: int) -> bool:
	if active() or hero < 0 or hero >= equipped.size() or inventory.size() >= INVENTORY_LIMIT:
		return false
	if not equipped[hero].has(slot):
		return false
	inventory.append(equipped[hero][slot])
	equipped[hero].erase(slot)
	return true

func snapshot() -> Dictionary:
	return {"stage": stage, "prestige": prestige, "recovery_until": recovery_until, "party": selected.duplicate(), "positions": positions.duplicate(), "xp": xp.duplicate(),
		"inventory": inventory.duplicate(true), "equipped": equipped.duplicate(true)}

func restore(state: Dictionary) -> bool:
	if active() or not state.get("stage") is int or state.stage < 1:
		return false
	if not state.get("party") is Array or not _valid_party(state.party):
		return false
	if not state.get("xp") is Array or state.xp.size() != Heroes.ROSTER.size():
		return false
	if not state.get("inventory") is Array or state.inventory.size() > INVENTORY_LIMIT:
		return false
	if not state.get("equipped") is Array or state.equipped.size() != Heroes.ROSTER.size():
		return false
	for experience in state.xp:
		if not experience is int or experience < 0:
			return false
	for item in state.inventory:
		if not Gear.valid(item):
			return false
	for hero in state.equipped.size():
		var slots: Variant = state.equipped[hero]
		if not slots is Dictionary:
			return false
		for slot in slots:
			var item: Variant = slots[slot]
			if not Gear.valid(item) or Gear.slot(item) != slot or not Gear.eligible(item, hero):
				return false
	var deadline: Variant = state.get("recovery_until", 0)
	if not deadline is int or deadline < 0:
		return false
	var slots: Variant = state.get("positions", range(state.party.size()))
	if not slots is Array or not _valid_positions(slots, state.party.size()):
		return false
	var rank: Variant = state.get("prestige", 0)
	if not rank is int or rank < 0 or rank > 10000:
		return false
	prestige = rank
	positions.assign(slots)
	recovery_until = deadline
	stage = state.stage
	selected.assign(state.party)
	xp = state.xp.duplicate()
	inventory = state.inventory.duplicate(true)
	equipped = state.equipped.duplicate(true)
	battle = null
	last_loot = {}
	return true

func _valid_party(party: Array) -> bool:
	if party.is_empty() or party.size() > 3:
		return false
	var seen := {}
	for index in party:
		if not index is int or index < 0 or index >= Heroes.ROSTER.size() or seen.has(index):
			return false
		seen[index] = true
	return true

func _valid_positions(slots: Array, party_size: int) -> bool:
	if slots.size() != party_size:
		return false
	var previous := -1
	for slot in slots:
		if not slot is int or slot <= previous or slot >= 3:
			return false
		previous = slot
	return true

func can_prestige() -> bool:
	return not active() and stage >= PRESTIGE_STAGE and prestige < 10000

func ascend() -> bool:
	if not can_prestige():
		return false
	prestige += 1
	stage = 1
	xp.fill(0)
	recovery_until = 0
	battle = null
	last_loot = {}
	return true
