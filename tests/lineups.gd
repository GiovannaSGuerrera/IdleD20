extends SceneTree

const Expedition = preload("res://campaign/expedition.gd")

func _initialize() -> void:
	var count := 0
	var skills := {}
	for a in 3:
		for b in range(a + 1, 4):
			for c in range(b + 1, 5):
				var totals := {"wins": 0, "damage": 0, "healing": 0, "rounds": 0, "alive": 0}
				for sample in 10:
					var run := Expedition.new()
					var team: Array[int] = [a, b, c]
					run.set_party(team)
					for attempt in 60:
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
						totals.rounds += run.battle.round_number
						totals.wins += int(run.battle.result == Expedition.Battle.Result.VICTORY)
						for ally in run.battle.allies:
							totals.alive += int(ally.hp > 0)
						count += 1
				print("%d%d%d %s" % [a, b, c, totals])
	print("Skills: ", skills)
	print("Total: ", count)
	quit()
