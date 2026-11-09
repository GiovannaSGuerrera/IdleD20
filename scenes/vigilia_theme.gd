extends RefCounted

const GOLD := Color("#e2bd80")
const INK := Color("#121923")
const RARITY := [Color("#d4c7b0"), Color("#9fcea2"), Color("#9ec7f6"), Color("#d2a6f4"), Color("#ffd281")]
const SLOT_MARKS := ["✦", "◆", "▣", "▰", "◇", "✧"]

static func make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 15
	var normal := plate("#222934", "#63513b")
	var hover := plate("#303647", "#aa8050")
	var selected := plate("#342a40", "#ba9361")
	var disabled := plate("#191f28", "#39343a")
	for kind in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", kind, normal)
		theme.set_stylebox("hover", kind, hover)
		theme.set_stylebox("pressed", kind, selected)
		theme.set_stylebox("disabled", kind, disabled)
		theme.set_color("font_color", kind, Color("#eadcc5"))
	theme.set_stylebox("panel", "TabContainer", plate("#141c28", "#685039", 12))
	theme.set_stylebox("tab_selected", "TabContainer", selected)
	theme.set_stylebox("tab_hovered", "TabContainer", hover)
	theme.set_stylebox("tab_unselected", "TabContainer", normal)
	theme.set_color("font_selected_color", "TabContainer", GOLD)
	theme.set_stylebox("panel", "ItemList", plate("#101722", "#534838", 6))
	theme.set_stylebox("selected", "ItemList", selected)
	theme.set_stylebox("selected_focus", "ItemList", selected)
	theme.set_constant("h_separation", "ItemList", 8)
	theme.set_constant("v_separation", "ItemList", 6)
	return theme

static func plate(fill: String, edge: String, padding := 7) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(edge)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

static func heading(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_color_override("font_color", GOLD)
	label.add_theme_font_size_override("font_size", 18)
	return label

static func item_icon(slot: int, rarity: int) -> ImageTexture:
	var paths := ["M6 25l18-18m-5 1l6-2-2 6M7 18l7 7m-9 2l4-4", "M7 22v-7a9 9 0 0118 0v7H7m4-5h10", "M8 7l8 4 8-4 4 7-5 3v10H9V17l-5-3z", "M9 6h11v14l7 3v4H7V18z", "M16 5l8 9-8 12-8-12z", "M16 4l3 8 8 4-8 3-3 9-3-9-8-3 8-4z"]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><path d="%s" fill="none" stroke="#%s" stroke-width="2" stroke-linejoin="round"/></svg>' % [paths[slot], RARITY[rarity].to_html(false)]
	var image := Image.new()
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)
