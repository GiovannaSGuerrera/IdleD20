extends Control
## Presentation only. The arena receives snapshots and action events from Expedition.

const HERO_ATLASES := {
	"burst": preload("res://assets/heroes/neria-playtest.png"),
	"guard": preload("res://assets/heroes/aurel-playtest.png"),
	"pierce": preload("res://assets/heroes/teo-playtest.png"),
	"heal": preload("res://assets/heroes/ione-playtest.png"),
	"flank": preload("res://assets/heroes/sira-playtest.png"),
}
const ENEMY_ATLAS = preload("res://assets/enemies/animated-playtest.png")
const FRAME_SIZE := 128
enum Pose { IDLE, WALK, ATTACK, SKILL, HIT, DEATH, VICTORY }
const EFFECTS := {"burst": Color("#df9cff"), "guard": Color("#ffd688"),
	"heal": Color("#94f5c9"), "pierce": Color("#d3ee8e"), "flank": Color("#ff9da6")}
var actors: Array[Dictionary] = []
var motions := {}
var hit_targets := {}
var effects: Array[Dictionary] = []
var elapsed := 0.0
var death_ages := {}
var entering := false
var result_text := ""
var region_index := 0
var overlay := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func preview(units: Array[Dictionary]) -> void:
	actors = units.duplicate(true)
	death_ages.clear()
	entering = false
	motions.clear()
	hit_targets.clear()
	effects.clear()
	result_text = ""
	queue_redraw()

func present(allies: Array[Dictionary], enemies: Array[Dictionary], events: Array[Dictionary]) -> void:
	actors.clear()
	entering = events.is_empty()
	if entering:
		death_ages.clear()
	for unit in allies:
		actors.append(unit.duplicate())
	for unit in enemies:
		var enemy := unit.duplicate()
		enemy.enemy = true
		actors.append(enemy)
	effects = events.duplicate()
	motions.clear()
	hit_targets.clear()
	for event in events:
		motions[event.source] = 2 if event.action == "attack" else 3
	for event in events:
		if event.amount > 0 and event.has("roll"):
			hit_targets[event.target] = true
	for unit in actors:
		if unit.hp <= 0 and not death_ages.has(unit.name):
			death_ages[unit.name] = 0.0
	elapsed = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if not visible or get_window().mode == Window.MODE_MINIMIZED:
		return
	elapsed += delta
	for actor_name in death_ages:
		death_ages[actor_name] += delta
	queue_redraw()

func _foot(unit: Dictionary) -> Vector2:
	var x := 0.59 + 0.105 * float(unit.position) if unit.get("enemy", false) else 0.42 - 0.135 * float(unit.position)
	return Vector2(roundf(size.x * x), size.y - (26 if size.y < 120 else 35) - unit.position * (3 if size.y < 120 else 6))

func _draw() -> void:
	if not overlay:
		var ground := size.y - 42
		draw_rect(Rect2(Vector2.ZERO, size), Color("#141b31"))
		for band in 7:
			draw_rect(Rect2(0, band * ground / 7.0, size.x, ceilf(ground / 7.0)),
				[Color("#172239"), Color("#132c29"), Color("#152337")][region_index].lerp([Color("#574458"), Color("#42594a"), Color("#47617c")][region_index], band / 7.0))
		draw_circle(Vector2(size.x * 0.77, 38), 23, Color("#d8b590"))
		for index in int(size.x / 37) + 1:
			var x := index * 37.0
			var height := 18 + (index * 31 % 47)
			draw_rect(Rect2(x, ground - height, minf(32, size.x - x), height), Color("#283147"))
			draw_rect(Rect2(x, ground - height - 5, minf(14, size.x - x), 5), Color("#283147"))
		draw_rect(Rect2(0, ground, size.x, 5), Color("#887079"))
		draw_rect(Rect2(0, ground + 5, size.x, 37), Color("#2c2838"))
		for index in int(size.x / 15) + 1:
			draw_rect(Rect2(index * 15, ground + 9 + index * 7 % 23, 8, 2), Color("#45394a"))
	if overlay:
		draw_rect(Rect2(size.x * 0.10, size.y - 35, size.x * 0.80, 2), Color("#94734d65"))
	var spots := {}
	for unit in actors:
		var foot := _foot(unit)
		spots[unit.name] = foot
		_draw_actor(unit, foot)
	if elapsed < 0.45:
		var labels_by_target := {}
		for event in effects:
			if not spots.has(event.target):
				continue
			var impact: Vector2 = spots[event.target] - Vector2(0, 29 if size.y < 140 else 53)
			var label_index: int = labels_by_target.get(event.target, 0)
			labels_by_target[event.target] = label_index + 1
			var critical: bool = event.get("roll", 0) == 20 and event.amount > 0
			var shield: bool = event.action == "guard" and not event.has("roll")
			var tint: Color = Color("#ffcc65") if critical else EFFECTS.get(event.action, Color("#fff2d2"))
			var amount_label := str(event.amount)
			if critical:
				amount_label = "CRIT " + amount_label
			elif shield:
				amount_label = "Escudo " + amount_label
			elif event.action == "heal":
				amount_label = "+" + amount_label
			if event.action != "attack":
				draw_arc(impact, 8 + elapsed * 35, 0, TAU, 12, tint, 2)
			draw_string(ThemeDB.fallback_font, impact + Vector2(10, -elapsed * 45 - label_index * 13),
				amount_label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tint)
	if not result_text.is_empty() and size.y >= 140:
		draw_rect(Rect2(0, 8, size.x, 25), Color("#151624da"))
		draw_string(ThemeDB.fallback_font, Vector2(12, 26), result_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffe2ae"))

func _draw_actor(unit: Dictionary, foot: Vector2) -> void:
	var enemy: bool = unit.get("enemy", false)
	var frame := 0
	if elapsed < 0.14 and motions.has(unit.name):
		frame = motions[unit.name]
	elif elapsed < 0.31 and hit_targets.has(unit.name):
		frame = 4
	elif unit.hp <= 0:
		frame = 5
	elif effects.is_empty() and elapsed < 0.25:
		frame = int(elapsed * 12) % 2
	if frame == 0:
		foot.y -= floorf(elapsed * 3.0) - floorf(elapsed * 3.0 / 2.0) * 2.0

	var sprite_scale := clampf((size.y - 37.0) / 104.0, 0.47, 1.0) if size.y < 140 else 1.0
	draw_set_transform(foot, 0, Vector2.ONE * sprite_scale)
	draw_rect(Rect2(-21, -3, 47, 5), Color("#181624"))
	if enemy:
		_draw_enemy(unit, frame)
	else:
		_draw_hero(unit)
	draw_set_transform(Vector2.ZERO)
	var width := 58.0 * float(unit.hp) / float(unit.max_hp)
	draw_rect(Rect2(foot.x - 30, foot.y + 6, 60, 7), Color("#b9a587"))
	draw_rect(Rect2(foot.x - 29, foot.y + 7, 58, 5), Color("#181624"))
	draw_rect(Rect2(foot.x - 29, foot.y + 7, width, 5), Color("#ef8d8f") if enemy else Color("#8adbb6"))
	draw_string(ThemeDB.fallback_font, foot + Vector2(-25, 19 if size.y < 120 else 25), unit.name.get_slice(" ", 0),
		HORIZONTAL_ALIGNMENT_CENTER, 50, 11 if size.x < 600 else 14, Color("#f1e4d3"))

func _draw_hero(unit: Dictionary) -> void:
	var pose := Pose.IDLE
	var column := int(elapsed * 5) % 4
	var offset := 0.0
	if unit.hp <= 0:
		pose = Pose.DEATH
		column = mini(3, int(float(death_ages.get(unit.name, 0.0)) * 10))
	elif result_text.begins_with("Vitória") and elapsed >= 0.42:
		pose = Pose.VICTORY
		column = mini(3, int((elapsed - 0.42) * 10))
	elif elapsed < 0.24 and motions.has(unit.name):
		pose = motions[unit.name]
		column = mini(3, int(elapsed * 17))
	elif elapsed < 0.42 and elapsed >= 0.24 and hit_targets.has(unit.name):
		pose = Pose.HIT
		column = mini(3, int((elapsed - 0.24) * 23))
	elif entering and elapsed < 0.42:
		pose = Pose.WALK
		column = mini(3, int(elapsed * 10))
		offset = -12.0 * (1.0 - elapsed / 0.42)
	draw_texture_rect_region(HERO_ATLASES[unit.role], Rect2(-64 + roundf(offset), -124, FRAME_SIZE, FRAME_SIZE),
		Rect2(column * FRAME_SIZE, pose * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE))

func _draw_enemy(unit: Dictionary, frame: int) -> void:
	var row := 0
	match unit.role:
		"guard": row = 4
		"heal": row = 2
		"flank": row = 3
		_:
			if unit.armor >= 8:
				row = 1
	var pose := 0
	if unit.hp <= 0:
		pose = 2 if float(death_ages.get(unit.name, 0.0)) < 0.12 else 3
	elif frame in [2, 3]:
		pose = 1
	elif frame == 4:
		pose = 2
	draw_texture_rect_region(ENEMY_ATLAS, Rect2(-64, -124, FRAME_SIZE, FRAME_SIZE),
		Rect2(pose * FRAME_SIZE, row * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE))
