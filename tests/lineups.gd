extends SceneTree

const Expedition = preload("res://campaign/expedition.gd")

func _initialize() -> void:
	var count := 0
	var skills := {}
	var bands := {}
	var loot := {}
	var damage_by_class := {}
	for a in 3:
		for b in range(a + 1, 4):
			for c in range(b + 1, 5):
				var totals := {"wins": 0, "damage": 0, "healing": 0, "rounds": 0, "alive": 0}
				for sample in 10:
					var run := Expedition.new()
					var team: Array[int] = [a, b, c]
					run.set_party(team)
					for attempt in 60:
						var band := "%d-%d" % [1 + (run.stage - 1) / 10 * 10, 10 + (run.stage - 1) / 10 * 10]
						if not bands.has(band):
							bands[band] = [0, 0, 0]
						run.start(sample * 100 + attempt, attempt * 100)
						while run.active():
							for event in run.tick(attempt * 100):
								if not event.get("skill", "").is_empty():
									skills[event.skill] = skills.get(event.skill, 0) + 1
								if event.action == "heal":
									totals.healing += event.amount
								elif event.has("roll"):
									for ally in run.battle.allies:
										if ally.name == event.source:
											totals.damage += event.amount
											damage_by_class[ally.role] = damage_by_class.get(ally.role, 0) + event.amount
						bands[band][0] += 1
						bands[band][1] += int(run.battle.result == Expedition.Battle.Result.VICTORY)
						bands[band][2] += run.battle.round_number
						if not run.last_loot.is_empty():
							var rarity: int = run.last_loot.rarity
							loot[rarity] = loot.get(rarity, 0) + 1
						totals.rounds += run.battle.round_number
						totals.wins += int(run.battle.result == Expedition.Battle.Result.VICTORY)
						for ally in run.battle.allies:
							totals.alive += int(ally.hp > 0)
						count += 1
				print("%d%d%d %s" % [a, b, c, totals])
	print("Skills: ", skills)
	print("Bands [attempts, wins, rounds]: ", bands)
	print("Loot by rarity: ", loot)
	print("Damage by role: ", damage_by_class)
	print("Total: ", count)
	var veteran := Expedition.new()
	for cycle in 3:
		var attempts := 0
		while veteran.stage < Expedition.PRESTIGE_STAGE and attempts < 100:
			var now := (cycle * 100 + attempts) * 100
			veteran.start(1900 + now, now)
			while veteran.active():
				veteran.tick(now)
			attempts += 1
		print("Prestige cycle %d: %d attempts, stage %d, %d retained items" %
			[cycle + 1, attempts, veteran.stage, veteran.inventory.size()])
		if not veteran.ascend():
			push_error("Prestige cycle failed to reach threshold")
			quit(1)
			return
	quit()
