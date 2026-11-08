extends SceneTree

const Expedition = preload("res://campaign/expedition.gd")
const Offline = preload("res://campaign/offline.gd")
const SaveStore = preload("res://campaign/save_store.gd")
var failures := 0

func _initialize() -> void:
	var run := Expedition.new()
	var duplicate_party: Array[int] = [0, 0]
	check(not run.set_party(duplicate_party), "duplicate hero rejected")
	run.start(9)
	while run.active():
		run.tick()
	check(run.stage == 2 and run.inventory.size() == 1, "victory yields one item and next stage")
	run.tick()
	check(run.inventory.size() == 1, "resolved battle cannot grant loot again")
	run.inventory = [{"family": 0, "rarity": 0, "quality": 3}]
	check(not run.equip(1, 0), "class restriction")
	check(run.equip(0, 0) and run.inventory.is_empty(), "equip from inventory")
	run.start(10)
	check(run.battle.allies[0].power == 17, "bonus applied next battle")
	check(not run.unequip(0, 0), "gear locked during combat")
	var rear := Expedition.new()
	var single: Array[int] = [0]
	var rear_slot: Array[int] = [2]
	check(rear.set_party(single, rear_slot) and rear.start(1), "rear slot accepts a lone hero")
	check(rear.battle.allies[0].position == 2, "rear hero retains position")
	var fallen := Expedition.new()
	fallen.start(11, 100)
	for hero in fallen.battle.allies:
		hero.hp = 0
	fallen.tick(100)
	check(fallen.recovery_remaining(100) == 10, "defeat starts recovery")
	check(fallen.stage == 1 and fallen.xp[0] == 5, "defeat retains stage and grants XP")
	var reloaded := Expedition.new()
	check(reloaded.restore(fallen.snapshot()), "restore pending recovery")
	check(not reloaded.start(12, 109), "recovery blocks early launch")
	check(reloaded.start(12, 110), "recovery expires at deadline")
	var legacy := fallen.snapshot()
	legacy.erase("recovery_until")
	var older := Expedition.new()
	check(older.restore(legacy) and older.recovery_remaining(100) == 0, "old save still loads")
	var offline := Expedition.new()
	var untouched := offline.snapshot()
	check(Offline.simulate(offline, 100, 99).wins == 0, "clock rollback")
	check(Offline.simulate(offline, 100, 101).wins == 0, "partial battle not credited")
	check(offline.snapshot() == untouched, "no partial reward")
	var replay := Expedition.new()
	var report := Offline.simulate(offline, 100, 5000)
	check(report == Offline.simulate(replay, 100, 5000), "offline deterministic")
	check(offline.snapshot() == replay.snapshot(), "offline state deterministic")
	check(report.wins > 0 and report.wins + report.losses <= Offline.MAX_BATTLES, "offline cap")
	check(Offline.simulate(offline, 5000, 5000).wins == 0, "no repeated timestamp")
	var veteran := Expedition.new()
	check(not veteran.ascend(), "prestige rejects early request")
	veteran.stage = Expedition.PRESTIGE_STAGE
	veteran.xp[0] = 50
	veteran.inventory.append({"family": 0, "rarity": 0, "quality": 2})
	check(veteran.ascend() and veteran.stage == 1 and veteran.xp[0] == 0, "prestige resets campaign")
	check(veteran.inventory.size() == 1 and not veteran.ascend(), "retains gear and rejects duplicate prestige")
	var veteran_loaded := Expedition.new()
	check(veteran_loaded.restore(veteran.snapshot()) and veteran_loaded.start(1), "prestige reload")
	check(veteran_loaded.battle.allies[0].max_hp == 102 and veteran_loaded.battle.allies[0].power == 15, "prestige bonus")
	var base := Expedition.Heroes.ROSTER
	var expected := [{"max_hp": 10, "armor": 3}, {"power": 3, "speed": 1},
		{"power": 2, "speed": 2}, {"max_hp": 8, "power": 2}, {"power": 2, "armor": 2}]
	for index in base.size():
		var hero: Dictionary = base[index].duplicate()
		for seed_value in [42, 43]:
			var battle := Expedition.Battle.new([hero], [], seed_value)
			for stat in expected[index]:
				check(battle.allies[0][stat] == base[index][stat] + expected[index][stat],
					"passive %s %s applied once" % [hero.name, stat])
		check(hero == base[index], "passives leave source intact")
	var file := OS.get_environment("D20_TEST_SAVE")
	if file.is_empty():
		push_error("D20_TEST_SAVE required")
		quit(1)
		return
	check(SaveStore.write(file, run.snapshot()) == OK, "write save")
	var restored := Expedition.new()
	check(restored.restore(SaveStore.read(file)), "load save")
	check(restored.snapshot() == run.snapshot(), "round trip")
	check(SaveStore.write(file, run.snapshot()) == OK, "rotate backup")
	var corrupt := FileAccess.open(file, FileAccess.WRITE)
	corrupt.store_string("{}")
	corrupt.close()
	check(SaveStore.read(file).is_empty(), "corrupt primary rejected")
	check(restored.restore(SaveStore.read(file + ".bak")), "backup recovery")
	check(not restored.restore({"stage": -5}), "malformed state rejected")
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(file + suffix):
			DirAccess.remove_absolute(file + suffix)
	print("Campaign: equipment, reward, save and backup, %d failures" % failures)
	quit(int(failures != 0))

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)
