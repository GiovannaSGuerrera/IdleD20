extends RefCounted
## Geometry and compositor policy. No campaign or scene state.

enum Mode { EXPANDED, STRIP, FLOATING }
const MIN_FLOAT := Vector2i(570, 170)
var mode := Mode.EXPANDED
var floating_size := Vector2i(600, 240)
var floating_position := Vector2i(-100000, -100000)
var alignment := 1
var strip_height := 160
var fps := 60
var pinned := false
var window: Window

func _init(target: Window) -> void:
	window = target

func usable() -> Rect2i:
	var area := DisplayServer.screen_get_usable_rect(window.current_screen)
	return area if area.size.x > 0 else Rect2i(0, 0, 1366, 768)

func remember() -> void:
	if mode == Mode.FLOATING and window.mode == Window.MODE_WINDOWED:
		floating_size = window.size
		floating_position = window.position

func apply(next: int) -> bool:
	remember()
	mode = next
	var area := usable()
	var floating := mode == Mode.FLOATING
	var transparent := floating and DisplayServer.is_window_transparency_available()
	window.min_size = Vector2i.ZERO
	window.borderless = mode != Mode.EXPANDED
	window.transparent_bg = transparent
	window.transparent = transparent
	window.always_on_top = pinned
	match mode:
		Mode.STRIP:
			dock(area)
		Mode.FLOATING:
			window.size = floating_size.clamp(MIN_FLOAT, area.size.max(MIN_FLOAT))
			var requested := floating_position
			if requested == Vector2i(-100000, -100000):
				requested = area.end - window.size - Vector2i(24, 24)
			window.position = requested.clamp(area.position, (area.end - window.size).max(area.position))
			window.min_size = MIN_FLOAT
		_:
			window.size = Vector2i(960, 670).min(area.size)
			window.position = area.position + (area.size - window.size) / 2
	return transparent

func dock(area: Rect2i) -> void:
	window.size = Vector2i(clampi(roundi(area.size.x * 0.65), mini(560, area.size.x), area.size.x), strip_height)
	var offset := (area.size.x - window.size.x) * alignment / 2
	window.position = Vector2i(area.position.x + offset, area.end.y - window.size.y)

func restore(data: Dictionary) -> void:
	var saved_mode: Variant = data.get("mode", 0)
	if saved_mode is int and saved_mode in [0, 1, 2]:
		mode = saved_mode
	var saved_position: Variant = data.get("position")
	var saved_size: Variant = data.get("size")
	if saved_position is Vector2i and saved_size is Vector2i:
		floating_position = saved_position
		floating_size = saved_size
	alignment = clampi(int(data.get("alignment", 1)), 0, 2)
	strip_height = clampi(int(data.get("strip_height", 160)), 160, 240)
	fps = clampi(int(data.get("fps", 60)), 15, 60)
	pinned = data.get("pinned", false) == true

func snapshot() -> Dictionary:
	remember()
	return {"mode": mode, "size": floating_size, "position": floating_position,
		"alignment": alignment, "strip_height": strip_height, "fps": fps, "pinned": pinned}
