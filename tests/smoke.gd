extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	if scene == null:
		push_error("Missing main scene")
		quit(1)
		return
	var view := scene.instantiate()
	root.add_child(view)
	if view.get_node_or_null("Title") == null:
		push_error("Missing title")
		quit(1)
		return
	print("PASS main scene")
	quit()
