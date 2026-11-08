extends RefCounted

const Battle = preload("res://combat/battle.gd")
const Heroes = preload("res://data/heroes.gd")
const REGIONS := ["Estrada de Sal", "Bosque das Cinzas", "Faróis Afogados"]

var stage := 1
var selected: Array[int] = [0, 1, 3]
var xp := [0, 0, 0, 0, 0]
var attempts := 0
var battle: Battle

func region() -> String:
	return REGIONS[((stage - 1) / 5) % REGIONS.size()]

func start(seed_value: int) -> void:
	if active():
		return
	attempts += 1
	var allies: Array[Dictionary] = []
	for index in selected:
		var hero: Dictionary = Heroes.ROSTER[index].duplicate()
		var level := level_of(index)
		hero.max_hp += 9 * (level - 1)
		hero.power += 3 * (level - 1)
		hero.armor += level - 1
		allies.append(hero)
	var boss := stage % 5 == 0
	var enemy := {"name": "Sentinela do Eclipse" if boss else "Errante de Sal",
		"role": "guard" if boss else "attack", "max_hp": 46 + 16 * stage + (40 if boss else 0),
		"power": 9 + stage * 3, "armor": 2 + stage / 3, "speed": 2}
	var enemies: Array[Dictionary] = [enemy]
	if stage % 3 == 0:
		enemies.append({"name": "Espectro da Orla", "role": "flank", "max_hp": 25 + stage * 7,
			"power": 5 + stage * 2, "armor": stage / 4, "speed": 4})
	battle = Battle.new(allies, enemies, seed_value)

func tick() -> Array[Dictionary]:
	if not active():
		return []
	var events := battle.tick()
	if battle.result != Battle.Result.ACTIVE:
		var won := battle.result == Battle.Result.VICTORY
		var reward := 12 + stage * 3 if won else 5
		for index in selected:
			xp[index] += reward
		if won:
			stage += 1
	return events

func active() -> bool:
	return battle != null and battle.result == Battle.Result.ACTIVE

func level_of(index: int) -> int:
	return 1 + xp[index] / 35

func set_party(party: Array[int]) -> bool:
	if active() or party.is_empty() or party.size() > 3:
		return false
	var seen := {}
	for index in party:
		if index < 0 or index >= Heroes.ROSTER.size() or seen.has(index):
			return false
		seen[index] = true
	selected = party.duplicate()
	return true
