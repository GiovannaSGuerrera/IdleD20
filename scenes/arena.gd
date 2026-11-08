extends Control
## Presentation only. The arena receives snapshots and action events from Expedition.

const NERIA = preload("res://assets/heroes/neria-playtest.png")
const SHEETS := {
	"burst": preload("res://assets/provisional/burst.svg"),
	"guard": preload("res://assets/provisional/guard.svg"),
	"heal": preload("res://assets/provisional/heal.svg"),
	"pierce": preload("res://assets/provisional/pierce.svg"),
	"flank": preload("res://assets/provisional/flank.svg"),
	"enemy": preload("res://assets/provisional/enemy.svg"),
}
const EFFECTS := {"burst": Color("#df9cff"), "guard": Color("#ffd688"),
	"heal": Color("#94f5c9"), "pierce": Color("#d3ee8e"), "flank": Color("#ff9da6")}
var actors: Array[Dictionary] = []
var motions := {}
var hit_targets := {}
var effects: Array[Dictionary] = []
var elapsed := 0.0
var result_text := ""
var region_index := 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func preview(units: Array[Dictionary]) -> void:
	actors = units.duplicate(true)
	motions.clear()
	hit_targets.clear()
	effects.clear()
	result_text = ""
	queue_redraw()

func present(allies: Array[Dictionary], enemies: Array[Dictionary], events: Array[Dictionary]) -> void:
	actors.clear()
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
		if event.amount > 0 and event.action != "heal":
			hit_targets[event.target] = true
	elapsed = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if not visible or get_window().mode == Window.MODE_MINIMIZED:
		return
	elapsed += delta
	queue_redraw()

func _foot(unit: Dictionary) -> Vector2:
	var x := 0.59 + 0.105 * float(unit.position) if unit.get("enemy", false) else 0.42 - 0.135 * float(unit.position)
	return Vector2(roundf(size.x * x), size.y - 35 - unit.position * 6)

func _draw() -> void:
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
	var spots := {}
	for unit in actors:
		var foot := _foot(unit)
		spots[unit.name] = foot
		_draw_actor(unit, foot)
	if elapsed < 0.45:
		for event in effects:
			if not spots.has(event.target):
				continue
			var impact: Vector2 = spots[event.target] - Vector2(0, 53)
			var tint: Color = EFFECTS.get(event.action, Color("#fff2d2"))
			if event.action != "attack":
				draw_arc(impact, 8 + elapsed * 35, 0, TAU, 12, tint, 2)
			draw_string(ThemeDB.fallback_font, impact + Vector2(10, -elapsed * 45),
				"+%d" % event.amount if event.action == "heal" else str(event.amount),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tint)
	if not result_text.is_empty():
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
	var sheet: Texture2D = SHEETS["enemy" if enemy else unit.role]
	draw_set_transform(foot, 0, Vector2(-1 if enemy else 1, 1))
	draw_rect(Rect2(-21, -3, 47, 5), Color("#181624"))
	if not enemy and unit.role == "burst":
		_draw_neria(unit, frame)
	else:
		draw_texture_rect_region(sheet, Rect2(-38, -108, 80, 112), Rect2(frame * 40, 0, 40, 56))
	draw_set_transform(Vector2.ZERO)
	var width := 58.0 * float(unit.hp) / float(unit.max_hp)
	draw_rect(Rect2(foot.x - 29, foot.y + 7, 58, 5), Color("#181624"))
	draw_rect(Rect2(foot.x - 29, foot.y + 7, width, 5), Color("#ef8d8f") if enemy else Color("#8adbb6"))
	draw_string(ThemeDB.fallback_font, foot + Vector2(-32, 25), unit.name.get_slice(" ", 0),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f1e4d3"))

func _draw_neria(unit: Dictionary, legacy_frame: int) -> void:
	var row := legacy_frame
	var column := mini(3, int(elapsed * 30))
	if unit.hp <= 0:
		row = 5
		column = mini(3, int(elapsed * 9))
	elif result_text.begins_with("Vitória") and elapsed > 0.32:
		row = 6
		column = mini(3, int((elapsed - 0.32) * 10))
	elif effects.is_empty() and elapsed < 0.42:
		row = 1
		column = mini(3, int(elapsed * 10))
	elif row == 0:
		column = int(elapsed * 5) % 4
	elif row == 4:
		column = clampi(int((elapsed - 0.14) * 24), 0, 3)
	draw_texture_rect_region(NERIA, Rect2(-64, -124, 128, 128), Rect2(column * 128, row * 128, 128, 128))
