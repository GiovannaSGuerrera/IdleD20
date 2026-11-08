extends SceneTree

const Battle = preload("res://combat/battle.gd")
var failures := 0

func _initialize() -> void:
	check(Battle.damage(12, 5, 10) == 7, "armor")
	check(Battle.damage(12, 5, 20) == 19, "critical")
	check(Battle.damage(12, 5, 1) == 0, "natural one")
	check(Battle.damage(3, 20, 10) == 1, "minimum hit")
	var guard := unit("guard", "guard", 60, 9, 3, 1)
	var healer := unit("cleric", "heal", 60, 8, 2, 2)
	var raider := unit("raider", "attack", 100, 22, 1, 1)
	var trial := Battle.new([guard, healer], [raider], 17)
	trial.allies[0].hp = 15
	var actions := trial.tick()
	check(actions[0].action == "heal" and actions[0].amount == 16, "heal priority")
	check(actions[1].action == "guard", "guard skill")
	check(actions[2].target == "guard" and actions[2].absorbed > 0, "front target and shield")
	var wins := 0
	var losses := 0
	var rounds := 0
	for seed_value in 2000:
		var enemy: Dictionary = raider if seed_value % 2 else unit("scout", "attack", 27, 5, 1, 1)
		var first := Battle.new([guard, healer], [enemy], seed_value)
		var replay := Battle.new([guard, healer], [enemy], seed_value)
		for step in Battle.ROUND_LIMIT:
			check(first.tick() == replay.tick(), "deterministic replay")
			if first.result != Battle.Result.ACTIVE:
				break
		check(first.result != Battle.Result.ACTIVE, "bounded result")
		wins += int(first.result == Battle.Result.VICTORY)
		losses += int(first.result == Battle.Result.DEFEAT)
		rounds += first.round_number
	check(wins > 0 and losses > 0, "win and defeat")
	print("Combat: 2000 seeded encounters, %d wins, %d defeats, %d rounds, %d failures" % [wins, losses, rounds, failures])
	quit(int(failures > 0))

func unit(name_value: String, role: String, hp: int, power: int, armor: int, speed: int) -> Dictionary:
	return {"name": name_value, "role": role, "max_hp": hp, "power": power, "armor": armor, "speed": speed}

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)
