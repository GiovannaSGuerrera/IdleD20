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
	view.expedition.inventory.append({"family": 0, "rarity": 0, "quality": 3})
	view.expedition.inventory.append({"family": 0, "rarity": 4, "quality": 9})
	view._refresh_inventory()
	if view.details.get_tab_count() != 5 or view.item_grid.item_count != 2:
		push_error("Management tabs or inventory grid missing")
		quit(1)
		return
	view.item_grid.select(1)
	view.item_grid.item_selected.emit(1)
	view.equip_button.pressed.emit()
	if not view.expedition.equipped[0].has(0) or view.expedition.equipped[0][0].quality != 9:
		push_error("Inventory UI did not equip the selected item")
		quit(1)
		return
	view.launch.pressed.emit()
	if not view.expedition.active() or not view.launch.disabled:
		push_error("Expedition did not start through the main scene")
		quit(1)
		return
	var same_battle = view.expedition.battle
	view._set_desktop(view.DesktopWindow.Mode.FLOATING)
	if view.expedition.battle != same_battle or not view.expedition.active() or not view.is_compact:
		push_error("Floating mode replaced the active expedition")
		quit(1)
		return
	view._set_desktop(view.DesktopWindow.Mode.STRIP)
	view._set_desktop(view.DesktopWindow.Mode.EXPANDED)
	view._tick()
	if view.arena.effects.is_empty() or view.arena.actors.size() != view.expedition.battle.allies.size() + view.expedition.battle.enemies.size():
		push_error("Arena did not receive real combat events and units")
		quit(1)
		return
	for unit in view.expedition.battle.enemies:
		var drawn: Dictionary = view.arena.actors[view.expedition.battle.allies.size() + unit.position]
		if drawn.hp != unit.hp:
			push_error("Displayed health diverged from the combat engine")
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
	if view.arena.result_text.is_empty():
		push_error("Missing visual result")
		quit(1)
		return
	view.compact.pressed.emit()
	if not view.is_compact or view.details.visible:
		push_error("Compact controls did not hide the expanded panel")
		quit(1)
		return
	view.compact.pressed.emit()
	var restored := scene.instantiate()
	root.add_child(restored)
	if restored.expedition.snapshot() != view.expedition.snapshot():
		push_error("Main scene did not reload expedition progress")
		quit(1)
		return
	restored.repeat.button_pressed = true
	if not restored.expedition.active():
		push_error("Automatic expedition did not launch")
		quit(1)
		return
	restored.repeat.button_pressed = false
	view._tick()
	if view.arena.effects.is_empty() or view.arena.actors.size() != view.expedition.battle.allies.size() + view.expedition.battle.enemies.size():
		push_error("Arena did not receive real combat events and units")
		quit(1)
		return
	for unit in view.expedition.battle.enemies:
		var drawn: Dictionary = view.arena.actors[view.expedition.battle.allies.size() + unit.position]
		if drawn.hp != unit.hp:
			push_error("Displayed health diverged from the combat engine")
			quit(1)
			return
	for round_index in 80:
		restored._tick()
		if not restored.expedition.active():
			break
	restored._tick()
	if restored.expedition.active():
		push_error("Disabling repeat failed to stop after the current battle")
		quit(1)
		return
	var fallen: Array[Dictionary] = [{"name": "Néria", "role": "burst", "position": 0, "hp": 0, "max_hp": 48}]
	var living: Array[Dictionary] = []
	var events: Array[Dictionary] = [{"source": "Errante", "target": "Néria", "action": "attack", "amount": 48, "roll": 20}]
	view.arena.present(fallen, living, events)
	view.arena.death_ages["Néria"] = 0.4
	view.arena.present(fallen, living, events)
	if view.arena.death_ages["Néria"] < 0.4:
		push_error("Death animation restarted on the next combat round")
		quit(1)
		return
	restored.expedition.stage = 21
	restored.expedition.recovery_until = 0
	restored.choices[1].select(3)
	restored.team_apply.pressed.emit()
	var expected_party: Array[int] = [0, 2, 3]
	if restored.expedition.selected != expected_party:
		push_error("Formation controls failed to save the selected hero")
		quit(1)
		return
	restored.settings_panel.find_child("Volume", true, false).value = 0.25
	restored.ascend_button.pressed.emit()
	if not restored.prestige_confirmation.visible or restored.expedition.stage != 21:
		push_error("Prestige must require a second action")
		quit(1)
		return
	restored.prestige_cancel.pressed.emit()
	if restored.prestige_confirmation.visible or restored.expedition.stage != 21:
		push_error("Cancelling prestige altered the campaign")
		quit(1)
		return
	restored.ascend_button.pressed.emit()
	restored.prestige_confirm.pressed.emit()
	var after_prestige := scene.instantiate()
	root.add_child(after_prestige)
	if after_prestige.expedition.stage != 1 or after_prestige.expedition.prestige != 1 or after_prestige.expedition.selected != expected_party or not is_equal_approx(after_prestige.sound.level, 0.25):
		push_error("Prestige, party or volume did not persist")
		quit(1)
		return
	print("PASS main scene, formation, arena animation state, equipment UI, reload and repeat")
	quit()
