class_name UIKit
extends RefCounted

const BG := Color("12110f")
const PANEL := Color("1b1a17")
const PANEL_ALT := Color("24221d")
const COBALT := Color("7eb7c9")
const COBALT_DIM := Color("4d6d78")
const AMBER := Color("d7b56d")
const TEXT := Color("ece6d8")
const MUTED := Color("9a9284")
const DANGER := Color("c45a4a")
const OK := Color("7dae78")
const HP := Color("c45a4a")
const MANA := Color("5aa0c4")
const STAMINA := Color("d4b04a")
const IRON := Color("8a6840")
const BRONZE := Color("b08958")


static func apply_theme(root: Control) -> void:
	root.theme = build_theme()


static func build_theme() -> Theme:
	var theme := Theme.new()
	var font := ThemeDB.fallback_font
	theme.default_font = font
	theme.default_font_size = 14
	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)
	theme.set_stylebox("panel", "PanelContainer", frame_box("res://assets/ui/ui_panel_9.png", 40, 28))
	theme.set_stylebox("normal", "Button", frame_box("res://assets/ui/ui_button.png", 14, 10))
	theme.set_stylebox("hover", "Button", frame_box("res://assets/ui/ui_slot_hot.png", 12, 10))
	theme.set_stylebox("pressed", "Button", frame_box("res://assets/ui/ui_tab_on.png", 16, 8))
	theme.set_stylebox("disabled", "Button", frame_box("res://assets/ui/ui_button.png", 14, 10))
	theme.set_stylebox("focus", "Button", frame_box("res://assets/ui/ui_slot_hot.png", 12, 10))
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", AMBER)
	theme.set_color("font_disabled_color", "Button", Color("6b655c"))
	theme.set_color("font_focus_color", "Button", AMBER)
	theme.set_stylebox("normal", "LineEdit", panel_box(Color("141310"), IRON, 1, 3))
	theme.set_stylebox("focus", "LineEdit", panel_box(Color("141310"), AMBER, 1, 3))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("caret_color", "LineEdit", AMBER)
	theme.set_color("font_placeholder_color", "LineEdit", MUTED)
	theme.set_stylebox("background", "ProgressBar", panel_box(Color("0e0d0b"), Color("2a2722"), 1, 2))
	theme.set_stylebox("fill", "ProgressBar", panel_box(COBALT, COBALT, 0, 2))
	theme.set_stylebox("panel", "ScrollContainer", panel_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0))
	return theme


static func frame_box(path: String, margin: int, content: int) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load(path)
	box.texture_margin_left = margin
	box.texture_margin_right = margin
	box.texture_margin_top = margin
	box.texture_margin_bottom = margin
	box.content_margin_left = content
	box.content_margin_right = content
	box.content_margin_top = content
	box.content_margin_bottom = content
	return box


static func frame_box_xy(path: String, mx: int, my: int, content: int) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load(path)
	box.texture_margin_left = mx
	box.texture_margin_right = mx
	box.texture_margin_top = my
	box.texture_margin_bottom = my
	box.content_margin_left = content
	box.content_margin_right = content
	box.content_margin_top = maxi(6, content - 4)
	box.content_margin_bottom = maxi(6, content - 4)
	return box


static func panel_box(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 6
	box.content_margin_right = 6
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


static func button_box(bg: Color, border: Color, border_w: int = 1) -> StyleBoxFlat:
	var box := panel_box(bg, border, border_w, 3)
	box.content_margin_left = 6
	box.content_margin_right = 6
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


static func full_rect(node: Control) -> void:
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0


static func tiled_backdrop(parent: Control, tile_key: String = "station_deck") -> void:
	var tex: Texture2D = load(GameData.tile_path(tile_key))
	var holder := Control.new()
	full_rect(holder)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	var tile := 64
	var cols := 22
	var rows := 13
	for y in rows:
		for x in cols:
			var rect := TextureRect.new()
			rect.texture = tex
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_SCALE
			rect.position = Vector2(x * tile, y * tile)
			rect.size = Vector2(tile, tile)
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rect.modulate = Color(0.55, 0.52, 0.48)
			holder.add_child(rect)
	var shade := ColorRect.new()
	full_rect(shade)
	shade.color = Color(0.04, 0.035, 0.03, 0.45)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shade)


static func sprite_rect(sprite_key: String, min_size: Vector2 = Vector2(120, 180)) -> Control:
	var wrap := Control.new()
	wrap.custom_minimum_size = min_size
	wrap.size = min_size
	wrap.clip_contents = true
	wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tex := TextureRect.new()
	tex.texture = load(GameData.sprite_path(sprite_key))
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	full_rect(tex)
	wrap.add_child(tex)
	return wrap


static func icon_rect(path: String, min_size: Vector2 = Vector2(36, 36)) -> TextureRect:
	var tex := TextureRect.new()
	tex.texture = load(path)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.custom_minimum_size = min_size
	return tex


static func label(text: String, size: int = 14, color: Color = TEXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func button(text: String, min_h: float = 34.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_ALL
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


static func wide_button(text: String, min_h: float = 34.0) -> Button:
	var b := button(text, min_h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", frame_box("res://assets/ui/ui_panel_9.png", 40, 22))
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p


static func vbox(sep: int = 6) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func margin(child: Control, px: int = 10) -> MarginContainer:
	var m := MarginContainer.new()
	full_rect(m)
	m.add_theme_constant_override("margin_left", px)
	m.add_theme_constant_override("margin_right", px)
	m.add_theme_constant_override("margin_top", px)
	m.add_theme_constant_override("margin_bottom", px)
	m.add_child(child)
	return m


static func bar(fill: Color, height: float = 10.0) -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0
	p.max_value = 100
	p.show_percentage = false
	p.custom_minimum_size = Vector2(92, height)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill_box := panel_box(fill, fill, 0, 2)
	fill_box.content_margin_left = 0
	fill_box.content_margin_right = 0
	fill_box.content_margin_top = 0
	fill_box.content_margin_bottom = 0
	p.add_theme_stylebox_override("fill", fill_box)
	return p


static func focus_first(root: Node) -> void:
	var buttons := root.find_children("*", "Button", true, false)
	for node in buttons:
		var b := node as Button
		if b and b.visible and not b.disabled and b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus()
			return
	var edits := root.find_children("*", "LineEdit", true, false)
	for node in edits:
		var e := node as LineEdit
		if e and e.visible:
			e.grab_focus()
			return
