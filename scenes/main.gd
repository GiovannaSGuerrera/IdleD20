extends CenterContainer

const Expedition = preload("res://campaign/expedition.gd")
const Heroes = preload("res://data/heroes.gd")
const ACTIONS := {"attack": "Ataque", "guard": "Juramento do Guardião", "heal": "Prece Vital",
	"burst": "Lança Arcana", "flank": "Lâmina Oculta", "pierce": "Disparo Perfurante"}

var expedition := Expedition.new()
var choices: Array[OptionButton] = []
var status := Label.new()
var field := RichTextLabel.new()
var feed := RichTextLabel.new()
var launch := Button.new()
var timer := Timer.new()

func _ready() -> void:
	var layout := VBoxContainer.new()
	layout.custom_minimum_size.x = 680
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)
	var title: Label = $Title
	remove_child(title)
	layout.add_child(title)
	layout.add_child(status)
	var formation := HBoxContainer.new()
	layout.add_child(formation)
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
		choice.select(expedition.selected[index] + 1)
	launch.text = "Iniciar expedição"
	launch.pressed.connect(_start)
	layout.add_child(launch)
	field.custom_minimum_size.y = 95
	feed.custom_minimum_size.y = 160
	feed.scroll_following = true
	layout.add_child(field)
	layout.add_child(feed)
	add_child(timer)
	timer.wait_time = 0.65
	timer.timeout.connect(_tick)
	_refresh()

func _start() -> void:
	var selected: Array[int] = []
	for choice in choices:
		if choice.selected > 0:
			selected.append(choice.selected - 1)
	if not expedition.set_party(selected):
		status.text = "Selecione de um a três heróis diferentes."
		return
	expedition.start(randi())
	feed.clear()
	launch.disabled = true
	for choice in choices:
		choice.disabled = true
	_refresh()
	timer.start()

func _tick() -> void:
	for event in expedition.tick():
		feed.append_text("%s · %s → %s · %d\n" % [event.source, ACTIONS[event.action], event.target, event.amount])
	_refresh()
	if not expedition.active():
		timer.stop()
		launch.disabled = false
		for choice in choices:
			choice.disabled = false
		var won := expedition.battle.result == expedition.Battle.Result.VICTORY
		feed.append_text("\n" + ("Vitória. Próxima fase disponível." if won else "Derrota. A equipe voltou e está pronta para tentar novamente."))

func _refresh() -> void:
	status.text = "%s  /  Fase %d" % [expedition.region(), expedition.stage]
	field.clear()
	if expedition.battle == null:
		field.add_text("Escolha a formação e inicie a primeira batalha.")
		return
	for unit in expedition.battle.allies:
		field.add_text("%s · PV %d/%d\n" % [unit.name, unit.hp, unit.max_hp])
	for unit in expedition.battle.enemies:
		field.add_text("%s · PV %d/%d\n" % [unit.name, unit.hp, unit.max_hp])
	for index in choices.size():
		for hero_index in Heroes.ROSTER.size():
			var hero: Dictionary = Heroes.ROSTER[hero_index]
			choices[index].set_item_text(hero_index + 1, "%s · Nv. %d" % [hero.name, expedition.level_of(hero_index)])
