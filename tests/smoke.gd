extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	if scene == null:
		quit(1)
		return
	var view := scene.instantiate()
	root.add_child(view)
	if view.get("choices") == null or view.choices.size() != 3:
		push_error("Missing formation controls")
		quit(1)
		return
	view.launch.pressed.emit()
	if not view.expedition.active() or not view.launch.disabled:
		push_error("Expedition did not start through the main scene")
		quit(1)
		return
	for round_index in 80:
		view._tick()
		if not view.expedition.active():
			break
	if view.expedition.active() or view.launch.disabled or view.expedition.xp[0] <= 0:
		push_error("Expedition did not resolve and reward the party")
		quit(1)
		return
	print("PASS main scene, formation, expedition and XP")
	quit()
