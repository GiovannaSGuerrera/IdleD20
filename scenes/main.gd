extends CenterContainer

const GameAudio = preload("res://scenes/game_audio.gd")
const DesktopWindow = preload("res://scenes/desktop_window.gd")
const Arena = preload("res://scenes/arena.gd")
const Expedition = preload("res://campaign/expedition.gd")
const Heroes = preload("res://data/heroes.gd")
const Gear = preload("res://campaign/gear.gd")
const Offline = preload("res://campaign/offline.gd")
const SaveStore = preload("res://campaign/save_store.gd")
const ACTIONS := {"attack": "Ataque", "guard": "Juramento do Guardião", "heal": "Prece Vital",
	"burst": "Lança Arcana", "flank": "Lâmina Oculta", "pierce": "Disparo Perfurante"}

var expedition := Expedition.new()
var choices: Array[OptionButton] = []
var status := Label.new()
var arena := Arena.new()
var sound := GameAudio.new()
var layout := VBoxContainer.new()
var details := VBoxContainer.new()
var inventory := VBoxContainer.new()
var compact := Button.new()
var desktop: DesktopWindow
var title_label: Label
var swap := Button.new()
var manage := Button.new()
var minimize := Button.new()
var drag := Button.new()
var grip := Button.new()
var manager := Window.new()
var manager_content := VBoxContainer.new()
var last_area := Rect2i()
var pinned := CheckButton.new()
var is_compact := false
var feed := RichTextLabel.new()
var launch := Button.new()
var ascend_button := Button.new()
var timer := Timer.new()
var repeat := CheckButton.new()
var offline := CheckButton.new()
var last_saved_at := 0

var gear_hero := OptionButton.new()
var gear_slot := OptionButton.new()
var gear_item := OptionButton.new()
var gear_detail := Label.new()
var equip_button := Button.new()
var remove_button := Button.new()
var save_notice := Label.new()
var save_path := "user://expedition.json"

func _ready() -> void:
	var test_path := OS.get_environment("D20_SMOKE_SAVE")
	if not test_path.is_empty():
		save_path = test_path
	desktop = DesktopWindow.new(get_window())
	var saved := SaveStore.read(save_path)
	if not expedition.restore(saved):
		saved = SaveStore.read(save_path + ".bak")
		if expedition.restore(saved):
			save_notice.text = "Campanha recuperada do backup."
		else:
			saved = {}
	var stamp: Variant = saved.get("saved_at")
	if stamp is int and stamp > 0:
		last_saved_at = stamp
	offline.set_pressed_no_signal(saved.get("offline_enabled") == true)
	layout.custom_minimum_size.x = 760
	layout.add_theme_constant_override("separation", 7)
	add_child(layout)
	title_label = $Title
	remove_child(title_label)
	layout.add_child(title_label)
	layout.add_child(status)
	var formation := HBoxContainer.new()
	details.add_child(formation)
	for index in 3:
		var slot := VBoxContainer.new()
		formation.add_child(slot)
		var label := Label.new()
		label.text = ["Frente", "Meio", "Retaguarda"][index]
		slot.add_child(label)
		var choice := OptionButton.new()
		slot.add_child(choice)
		choices.append(choice)
		choice.add_item("Vazio")
		for hero in Heroes.ROSTER:
			choice.add_item(hero.name + " · " + hero.class)
			choice.set_item_tooltip(choice.item_count - 1, hero.story)
		var member := expedition.positions.find(index)
		choice.select(expedition.selected[member] + 1 if member >= 0 else 0)
	launch.text = "Iniciar expedição"
	launch.pressed.connect(_start)
	var actions := HBoxContainer.new()
	layout.add_child(actions)
	actions.add_child(launch)
	repeat.text = "Expedição automática"
	repeat.toggled.connect(func(enabled: bool) -> void:
		if enabled and timer.is_stopped():
			_start())
	actions.add_child(repeat)
	offline.text = "Progresso offline"
	offline.toggled.connect(func(_enabled: bool) -> void: _save())
	actions.add_child(offline)
	compact.text = "Compacto"
	compact.pressed.connect(func() -> void: _set_compact(not is_compact))
	actions.add_child(compact)
	pinned.text = "Sempre visível"
	pinned.toggled.connect(func(enabled: bool) -> void:
		desktop.pinned = enabled
		get_window().always_on_top = enabled
		_save())
	actions.add_child(pinned)
	swap.pressed.connect(func() -> void:
		_set_desktop(DesktopWindow.Mode.STRIP if desktop.mode == DesktopWindow.Mode.FLOATING else DesktopWindow.Mode.FLOATING)
		_save())
	manage.text = "Gestão"
	manage.pressed.connect(_open_manager)
	minimize.text = "—"
	minimize.tooltip_text = "Minimizar"
	minimize.pressed.connect(func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	drag.text = "Mover"
	drag.button_down.connect(func() -> void: get_window().start_drag())
	grip.text = "↘"
	grip.tooltip_text = "Redimensionar"
	grip.button_down.connect(func() -> void: get_window().start_resize(DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT))
	for control in [swap, manage, minimize, drag, grip]:
		actions.add_child(control)
	manager.title = "D20 · Gestão da Vigília"
	manager.visible = false
	manager.min_size = Vector2i(550, 300)
	manager.close_requested.connect(_close_manager)
	add_child(manager)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	manager.add_child(scroll)
	manager_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(manager_content)
	arena.custom_minimum_size.y = 228
	layout.add_child(arena)
	layout.add_child(details)
	var open_inventory := CheckButton.new()
	open_inventory.text = "Inventário"
	open_inventory.button_pressed = true
	open_inventory.toggled.connect(func(enabled: bool) -> void: inventory.visible = enabled)
	details.add_child(open_inventory)
	var confirm := ConfirmationDialog.new()
	confirm.title = "Prestígio da Vigília"
	confirm.ok_button_text = "Recomeçar"
	confirm.cancel_button_text = "Cancelar"
	confirm.dialog_text = "Voltar à fase 1 e zerar o XP.
A equipe e os itens ficam com você.
Cada prestígio concede +4 PV e +1 dano a todos os heróis."
	details.add_child(confirm)
	ascend_button.text = "Prestígio"
	ascend_button.tooltip_text = "Disponível após vencer a fase 20. Mantém itens e formação."
	ascend_button.pressed.connect(func() -> void: confirm.popup_centered())
	confirm.confirmed.connect(_ascend)
	details.add_child(ascend_button)
	feed.custom_minimum_size.y = 54
	feed.scroll_following = true
	details.add_child(feed)
	details.add_child(save_notice)
	details.add_child(inventory)
	var volume_row := HBoxContainer.new()
	volume_row.add_theme_constant_override("separation", 12)
	inventory.add_child(volume_row)
	sound.effects_level = _saved_gain(saved, "effects_volume", 0.8)
	sound.ambience_level = _saved_gain(saved, "ambience_volume", 0.5)
	sound.set_level(_saved_gain(saved, "volume", 0.55))
	add_child(sound)
	_add_gain(volume_row, "Volume", sound.level, func(value: float) -> void: sound.set_level(value))
	_add_gain(volume_row, "Efeitos", sound.effects_level, func(value: float) -> void: sound.effects_level = value)
	_add_gain(volume_row, "Ambiência", sound.ambience_level, func(value: float) -> void:
		sound.ambience_level = value
		sound.set_level(sound.level))
	_build_inventory(inventory)
	var preferences: Variant = saved.get("desktop", {})
	if preferences is Dictionary:
		desktop.restore(preferences)
	_build_desktop_settings()
	add_child(timer)
	timer.wait_time = 0.65
	timer.timeout.connect(_tick)
	get_window().focus_entered.connect(func() -> void: Engine.max_fps = desktop.fps)
	get_window().focus_exited.connect(func() -> void: Engine.max_fps = 15)
	Engine.max_fps = desktop.fps
	if expedition.recovery_remaining(_now()) > 0:
		timer.start()
	_refresh()
	_refresh_inventory()
	var initial := desktop.mode
	desktop.mode = DesktopWindow.Mode.EXPANDED
	_set_desktop(initial, false)
	if offline.button_pressed and _now() > last_saved_at:
		var before := expedition.snapshot()
		var summary := Offline.simulate(expedition, last_saved_at, _now())
		if _save():
			save_notice.text = "Offline: %d vitórias, %d derrotas, %d itens." % [summary.wins, summary.losses, summary.items]
		else:
			expedition.restore(before)
	_refresh()
	_refresh_inventory()
	var monitor := Timer.new()
	monitor.wait_time = 1.0
	monitor.autostart = true
	monitor.timeout.connect(_check_work_area)
	add_child(monitor)

func _start() -> void:
	if expedition.active() or expedition.recovery_remaining(_now()) > 0:
		return
	var selected: Array[int] = []
	var positions: Array[int] = []
	for index in choices.size():
		if choices[index].selected > 0:
			selected.append(choices[index].selected - 1)
			positions.append(index)
	if not expedition.set_party(selected, positions):
		repeat.set_pressed_no_signal(false)
		status.text = "Selecione de um a três heróis diferentes."
		return
	_save()
	expedition.start(randi(), _now())
	arena.result_text = ""
	arena.present(expedition.battle.allies, expedition.battle.enemies, [])
	_refresh_inventory()
	feed.clear()
	launch.disabled = true
	for choice in choices:
		choice.disabled = true
	_refresh()
	timer.start()

func _now() -> int:
	return int(Time.get_unix_time_from_system())

func _tick() -> void:
	if not expedition.active():
		_refresh()
		if expedition.recovery_remaining(_now()) == 0:
			timer.stop()
			if repeat.button_pressed:
				_start()
		return
	var events := expedition.tick(_now())
	sound.battle_round(events)
	arena.present(expedition.battle.allies, expedition.battle.enemies, events)
	for event in events:
		feed.append_text("%s · %s → %s · %d\n" % [event.source, event.skill if not event.get("skill", "").is_empty() else ACTIONS[event.action], event.target, event.amount])
	_refresh()
	if not expedition.active():
		for choice in choices:
			choice.disabled = false
		var won := expedition.battle.result == expedition.Battle.Result.VICTORY
		sound.cue("victory" if won else "defeat")
		arena.result_text = "Vitória · fase %d liberada" % expedition.stage if won else ("Derrota · limite de rodadas" if expedition.battle.round_number >= expedition.Battle.ROUND_LIMIT and expedition.battle.allies.any(func(unit: Dictionary) -> bool: return unit.hp > 0) else "Derrota · equipe abatida")
		feed.append_text("\n" + ("Vitória. Próxima fase disponível." if won else "Derrota. A equipe está se recuperando."))
		if not expedition.last_loot.is_empty():
			feed.append_text("\nRecompensa: " + Gear.describe(expedition.last_loot))
		elif won:
			feed.append_text("\nInventário cheio.")
		_save()
		_refresh_inventory()

func _ascend() -> void:
	var previous := expedition.snapshot()
	if not expedition.ascend():
		return
	if not _save():
		expedition.restore(previous)
	else:
		timer.stop()
		repeat.set_pressed_no_signal(false)
		feed.clear()
		feed.add_text("Prestígio concluído. A Vigília retorna à fase 1.")
	_refresh()
	_refresh_inventory()

func _refresh() -> void:
	arena.region_index = ((expedition.stage - 1) / 5) % Expedition.REGIONS.size()
	ascend_button.disabled = not expedition.can_prestige()
	status.text = "%s  /  Fase %d" % [expedition.region(), expedition.stage]
	status.text += "  ·  Prestígio %d" % expedition.prestige
	if is_compact and not expedition.last_loot.is_empty():
		status.text += "  ·  Saque: " + Gear.RARITIES[expedition.last_loot.rarity]
	if expedition.stage % 5 == 0:
		status.text += " · Chefe"
	var remaining := expedition.recovery_remaining(_now())
	launch.disabled = expedition.active() or remaining > 0
	if remaining > 0:
		status.text += "  ·  Recuperação %ds" % remaining
	if expedition.battle == null:
		var preview: Array[Dictionary] = []
		for slot in expedition.selected.size():
			var hero: Dictionary = Heroes.ROSTER[expedition.selected[slot]].duplicate()
			hero.position = expedition.positions[slot]
			hero.hp = hero.max_hp
			preview.append(hero)
		arena.preview(preview)
	for index in choices.size():
		for hero_index in Heroes.ROSTER.size():
			var hero: Dictionary = Heroes.ROSTER[hero_index]
			choices[index].set_item_text(hero_index + 1, "%s · Nv. %d" % [hero.name, expedition.level_of(hero_index)])

func _saved_gain(saved: Dictionary, key: String, fallback: float) -> float:
	var value: Variant = saved.get(key, fallback)
	return clampf(value, 0.0, 1.0) if value is float else fallback

func _add_gain(row: HBoxContainer, label_text: String, initial: float, apply: Callable) -> void:
	var label := Label.new()
	label.text = label_text
	row.add_child(label)
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = initial
	slider.tooltip_text = label_text
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	slider.value_changed.connect(func(value: float) -> void:
		apply.call(value)
		_save())

func _build_inventory(layout: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	layout.add_child(row)
	for hero in Heroes.ROSTER:
		gear_hero.add_item(hero.name)
	for slot_name in Gear.SLOTS:
		gear_slot.add_item(slot_name)
	equip_button.text = "Equipar"
	remove_button.text = "Remover"
	for control in [gear_hero, gear_slot, gear_item, equip_button, remove_button]:
		row.add_child(control)
	gear_item.fit_to_longest_item = false
	gear_item.custom_minimum_size.x = 180
	gear_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(gear_detail)
	gear_hero.item_selected.connect(func(_index: int) -> void: _refresh_inventory())
	gear_slot.item_selected.connect(func(_index: int) -> void: _refresh_inventory())
	gear_item.item_selected.connect(func(_index: int) -> void: _describe_inventory())
	equip_button.pressed.connect(func() -> void:
		if gear_item.selected >= 0 and expedition.equip(gear_hero.selected, gear_item.get_selected_id()):
			sound.cue("ui")
			_save()
			_refresh_inventory())
	remove_button.pressed.connect(func() -> void:
		if expedition.unequip(gear_hero.selected, gear_slot.selected):
			sound.cue("ui")
			_save()
			_refresh_inventory())

func _refresh_inventory() -> void:
	gear_item.clear()
	for index in expedition.inventory.size():
		var item: Dictionary = expedition.inventory[index]
		if Gear.slot(item) == gear_slot.selected and Gear.eligible(item, gear_hero.selected):
			gear_item.add_item(Gear.describe(item), index)
	if gear_item.item_count == 0:
		gear_item.add_item("Sem item compatível", 0)
		gear_item.set_item_disabled(0, true)
		gear_item.select(-1)
	else:
		gear_item.select(0)
	_describe_inventory()

func _describe_inventory() -> void:
	var worn: Dictionary = expedition.equipped[gear_hero.selected].get(gear_slot.selected, {})
	var hero: Dictionary = Heroes.ROSTER[gear_hero.selected]
	var level := expedition.level_of(gear_hero.selected)
	gear_detail.tooltip_text = "%s · nível %d · %d XP\nBase: %d PV, %d dano, %d defesa, %d velocidade" % [hero["class"], level, expedition.xp[gear_hero.selected], hero.max_hp, hero.power, hero.armor, hero.speed]
	var equipped_label := "Vazio" if worn.is_empty() else Gear.describe(worn)
	gear_detail.text = "Equipado: %s  |  Bolsa %d/%d" % [equipped_label, expedition.inventory.size(), expedition.INVENTORY_LIMIT]
	equip_button.disabled = expedition.active() or gear_item.selected < 0
	remove_button.disabled = expedition.active() or worn.is_empty() or expedition.inventory.size() >= expedition.INVENTORY_LIMIT

func _save() -> bool:
	var snapshot := expedition.snapshot()
	snapshot.desktop = desktop.snapshot()
	snapshot.volume = sound.level
	snapshot.effects_volume = sound.effects_level
	snapshot.ambience_volume = sound.ambience_level
	snapshot.saved_at = maxi(last_saved_at, _now())
	snapshot.offline_enabled = offline.button_pressed
	var error := SaveStore.write(save_path, snapshot)
	if error == OK:
		last_saved_at = snapshot.saved_at
	save_notice.text = "Progresso salvo" if error == OK else "Falha ao salvar (%s)" % error_string(error)
	return error == OK

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()

func _set_compact(enabled: bool) -> void:
	_set_desktop(DesktopWindow.Mode.STRIP if enabled else DesktopWindow.Mode.EXPANDED)
	_save()

func _set_desktop(next: int, resize_window := true) -> void:
	if manager.visible:
		_close_manager()
	is_compact = next != DesktopWindow.Mode.EXPANDED
	var floating := next == DesktopWindow.Mode.FLOATING
	var floating_transparent := false
	if resize_window or is_compact:
		floating_transparent = desktop.apply(next)
	last_area = desktop.usable()
	arena.overlay = floating_transparent
	arena.clip_contents = not floating
	arena.queue_redraw()
	title_label.visible = not is_compact
	details.visible = not is_compact
	offline.visible = not is_compact
	pinned.set_pressed_no_signal(desktop.pinned)
	get_window().always_on_top = desktop.pinned
	pinned.text = "Topo" if is_compact else "Sempre visível"
	launch.text = "Iniciar" if is_compact else "Iniciar expedição"
	repeat.text = "Auto" if is_compact else "Expedição automática"
	compact.text = "Ampliar" if is_compact else "Faixa"
	swap.text = "Faixa" if floating else "Flutuar"
	manage.visible = is_compact
	minimize.visible = is_compact
	drag.visible = floating
	grip.visible = floating
	arena.custom_minimum_size.y = 92 if is_compact else 208
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	Engine.max_fps = desktop.fps
	_resize_layout()
	if not get_window().size_changed.is_connected(_resize_layout):
		get_window().size_changed.connect(_resize_layout)

func _resize_layout() -> void:
	if is_compact:
		layout.custom_minimum_size = Vector2(maxi(460, get_window().size.x - 12), maxi(0, get_window().size.y - 8))
	else:
		layout.custom_minimum_size = Vector2(760, 0)

func _check_work_area() -> void:
	var area := desktop.usable()
	if area == last_area or get_window().mode == Window.MODE_MINIMIZED:
		return
	last_area = area
	if desktop.mode == DesktopWindow.Mode.STRIP:
		desktop.dock(area)
	elif desktop.mode == DesktopWindow.Mode.FLOATING:
		desktop.apply(desktop.mode)

func _open_manager() -> void:
	if manager.visible:
		manager.grab_focus()
		return
	details.reparent(manager_content)
	details.show()
	var area := desktop.usable()
	manager.size = Vector2i(800, 440).min(area.size)
	manager.position = area.position + (area.size - manager.size) / 2
	manager.show()
	manager.grab_focus()

func _close_manager() -> void:
	manager.hide()
	details.reparent(layout)
	details.visible = not is_compact

func _build_desktop_settings() -> void:
	var row := HBoxContainer.new()
	details.add_child(row)
	var position := OptionButton.new()
	for label in ["Faixa à esquerda", "Faixa central", "Faixa à direita"]:
		position.add_item(label)
	row.add_child(position)
	position.select(desktop.alignment)
	position.item_selected.connect(func(index: int) -> void:
		desktop.alignment = index
		if desktop.mode == DesktopWindow.Mode.STRIP:
			desktop.dock(desktop.usable())
		_save())
	var height := OptionButton.new()
	for value in [160, 180, 210, 240]:
		height.add_item("Faixa: %d px" % value, value)
	row.add_child(height)
	height.select(height.get_item_index(desktop.strip_height))
	height.item_selected.connect(func(_index: int) -> void:
		desktop.strip_height = height.get_selected_id()
		if desktop.mode == DesktopWindow.Mode.STRIP:
			desktop.dock(desktop.usable())
		_save())
	var fps := OptionButton.new()
	for value in [15, 30, 60]:
		fps.add_item("%d FPS" % value, value)
	row.add_child(fps)
	fps.select(fps.get_item_index(desktop.fps))
	fps.item_selected.connect(func(_index: int) -> void:
		desktop.fps = fps.get_selected_id()
		Engine.max_fps = desktop.fps
		_save())
