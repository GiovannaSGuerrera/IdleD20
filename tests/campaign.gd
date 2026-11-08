extends SceneTree

const Expedition = preload("res://campaign/expedition.gd")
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
