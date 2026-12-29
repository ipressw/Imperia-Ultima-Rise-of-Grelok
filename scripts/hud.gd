class_name GameHUD
extends Control

signal request_save
signal request_title
signal status_text(text: String)
signal request_wait
signal request_rest
signal request_hotbar(index: int)
signal request_swap

const CELL := 36
const WIN_TOP := 4.0
const WIN_H := 576.0

var world: Node
var hp_bar: ProgressBar
var mana_bar: ProgressBar
var hp_label: Label
var mana_label: Label
var overlay: Control
var overlay_body: VBoxContainer
var overlay_title: Label
var overlay_card: PanelContainer
var hotbar_buttons: Array = []
var belt_buttons: Array = []
var status_row: HBoxContainer
var log_label: RichTextLabel
var log_scroll: ScrollContainer
var log_panel: PanelContainer
var belt_row: HBoxContainer
var tooltip: PanelContainer
var tooltip_label: RichTextLabel
var drag_item: String = ""
var ability_tab: String = "weapon"
var selected_tree: String = "arc_blades"
var selected_ability: String = ""
var ability_detail_right: VBoxContainer
var tip_anchor: Control
var tip_pin := Vector2.INF

var left_win: PanelContainer
var right_win: PanelContainer
var mid_win: PanelContainer
var left_title: Label
var right_title: Label
var mid_title: Label
var left_body: VBoxContainer
var right_body: VBoxContainer
var mid_body: VBoxContainer
var context_menu: PanelContainer
var bag_grid: Control
var vendor_grid: Control
var drag_kind: String = ""
var drag_index: int = -1
var drag_ghost: TextureRect
var vendor_places: Array = []
var open_mode: String = ""
var _trade_vendor: String = "weapons"


class TreeCanvas extends Control:
	var links: Array = []

	func _draw() -> void:
		for link in links:
			var a: Vector2 = link[0]
			var b: Vector2 = link[1]
			var mid := Vector2(a.x, (a.y + b.y) * 0.5)
			draw_line(a, mid, Color("7eb7c9"), 2.0)
			draw_line(mid, Vector2(b.x, mid.y), Color("7eb7c9"), 2.0)
			draw_line(Vector2(b.x, mid.y), b, Color("7eb7c9"), 2.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	_build()
	GameState.changed.connect(refresh)
	GameState.message.connect(_on_message)
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_inventory"):
		show_inventory()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("open_skills"):
		show_abilities()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("open_menu"):
		if overlay.visible:
			hide_overlay()
		else:
			show_system_menu()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if drag_ghost and event is InputEventMouseMotion:
		drag_ghost.global_position = get_global_mouse_position() - drag_ghost.size * 0.5
	if drag_ghost and event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish_drag()


func _frame(path: String, margin: int, content: int) -> StyleBoxTexture:
	return UIKit.frame_box(path, margin, content)


func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _frame("res://assets/ui/ui_panel_9.png", 40, 18))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.clip_contents = true
	return panel


func _build() -> void:
	_build_bars()
	_build_hotbar()
	_build_dock()
	_build_log()
	_build_belt()
	_build_tooltip()
	_build_overlay()
	_build_context()
	drag_ghost = TextureRect.new()
	drag_ghost.visible = false
	drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	drag_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	drag_ghost.size = Vector2(40, 40)
	drag_ghost.z_index = 40
	add_child(drag_ghost)


func _build_bars() -> void:
	var row := UIKit.hbox(10)
	row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	row.offset_left = -250
	row.offset_right = 250
	row.offset_top = -128
	row.offset_bottom = -96
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	row.add_child(_bar_block("Health", UIKit.HP, true))
	row.add_child(_bar_block("Energy", UIKit.MANA, false))
	status_row = UIKit.hbox(3)
	status_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	status_row.offset_left = -140
	status_row.offset_right = 140
	status_row.offset_top = -154
	status_row.offset_bottom = -128
	status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status_row)


func _bar_block(caption: String, fill: Color, health: bool) -> Control:
	var wrap := UIKit.vbox(1)
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(UIKit.label(caption, 11, fill, HORIZONTAL_ALIGNMENT_CENTER, false))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(180, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := UIKit.panel_box(Color("0e0d0b"), Color("3a3228"), 1, 1)
	bg.content_margin_left = 1
	bg.content_margin_right = 1
	bg.content_margin_top = 1
	bg.content_margin_bottom = 1
	var fill_box := UIKit.panel_box(fill, fill, 0, 1)
	fill_box.content_margin_left = 0
	fill_box.content_margin_right = 0
	fill_box.content_margin_top = 0
	fill_box.content_margin_bottom = 0
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill_box)
	wrap.add_child(bar)
	var value := UIKit.label("", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false)
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(value)
	if health:
		hp_bar = bar
		hp_label = value
	else:
		mana_bar = bar
		mana_label = value
	return wrap


func _build_hotbar() -> void:
	var hot_art := TextureRect.new()
	hot_art.texture = load("res://assets/ui/tactical_hotbar_9slot.png")
	hot_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hot_art.stretch_mode = TextureRect.STRETCH_SCALE
	hot_art.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hot_art.offset_left = -248
	hot_art.offset_right = 248
	hot_art.offset_top = -78
	hot_art.offset_bottom = -8
	hot_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hot_art)
	var hot := UIKit.hbox(4)
	hot.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hot.offset_left = -230
	hot.offset_right = 230
	hot.offset_top = -68
	hot.offset_bottom = -16
	hot.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hot)
	var swap_i := UIKit.button("I", 36)
	swap_i.custom_minimum_size = Vector2(28, 40)
	swap_i.pressed.connect(func() -> void: request_swap.emit())
	hot.add_child(swap_i)
	for i in 9:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(42, 42)
		btn.focus_mode = Control.FOCUS_ALL
		btn.pressed.connect(_hotbar_pressed.bind(i))
		btn.mouse_entered.connect(_hotbar_hover.bind(i))
		btn.gui_input.connect(_hotbar_drop.bind(i))
		hot.add_child(btn)
		hotbar_buttons.append(btn)
	var swap_ii := UIKit.button("II", 36)
	swap_ii.custom_minimum_size = Vector2(28, 40)
	swap_ii.pressed.connect(func() -> void: request_swap.emit())
	hot.add_child(swap_ii)


func _build_dock() -> void:
	var left := UIKit.hbox(4)
	left.mouse_filter = Control.MOUSE_FILTER_STOP
	left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left.offset_left = 8
	left.offset_top = -52
	left.offset_right = 220
	left.offset_bottom = -6
	add_child(left)
	_dock_icon(left, "hud_char", "Character", show_character)
	_dock_icon(left, "hud_inv", "Inventory", show_inventory)
	_dock_icon(left, "hud_abil", "Abilities", show_abilities)
	_dock_icon(left, "hud_body", "Health", show_injury)
	var right := UIKit.hbox(4)
	right.mouse_filter = Control.MOUSE_FILTER_STOP
	right.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right.offset_left = -220
	right.offset_top = -52
	right.offset_right = -8
	right.offset_bottom = -6
	add_child(right)
	_dock_icon(right, "hud_quest", "Quests", show_quests)
	_dock_icon(right, "hud_map", "Map", show_map)
	_dock_icon(right, "hud_rest", "Rest", func() -> void: request_rest.emit())
	_dock_icon(right, "hud_menu", "Menu", show_system_menu)


func _dock_icon(dock: HBoxContainer, icon: String, tip: String, cb: Callable) -> void:
	var btn := TextureButton.new()
	btn.texture_normal = load("res://assets/ui/%s.png" % icon)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.custom_minimum_size = Vector2(44, 44)
	btn.tooltip_text = tip
	btn.pressed.connect(cb)
	btn.mouse_entered.connect(func() -> void: _show_tip(tip))
	dock.add_child(btn)


func _build_log() -> void:
	log_panel = PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", UIKit.frame_box_xy("res://assets/ui/ui_log_9.png", 28, 22, 12))
	log_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	log_panel.offset_left = 8
	log_panel.offset_top = -214
	log_panel.offset_right = 292
	log_panel.offset_bottom = -58
	log_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	log_panel.clip_contents = true
	add_child(log_panel)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 6)
	pad.add_theme_constant_override("margin_right", 6)
	pad.add_theme_constant_override("margin_top", 4)
	pad.add_theme_constant_override("margin_bottom", 8)
	log_panel.add_child(pad)
	log_scroll = ScrollContainer.new()
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	log_scroll.custom_minimum_size = Vector2(236, 108)
	pad.add_child(log_scroll)
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.fit_content = true
	log_label.scroll_active = false
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size = Vector2(228, 0)
	log_label.add_theme_font_size_override("normal_font_size", 10)
	log_label.add_theme_color_override("default_color", UIKit.TEXT)
	log_scroll.add_child(log_label)


func _build_belt() -> void:
	belt_row = UIKit.hbox(3)
	var belt := belt_row
	belt.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	belt.offset_left = 8
	belt.offset_top = -258
	belt.offset_right = 180
	belt.offset_bottom = -218
	belt.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(belt)
	for i in 4:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(36, 36)
		btn.pressed.connect(_belt_pressed.bind(i))
		belt.add_child(btn)
		belt_buttons.append(btn)


func _build_tooltip() -> void:
	tooltip = PanelContainer.new()
	tooltip.add_theme_stylebox_override("panel", _frame("res://assets/ui/ui_tooltip_9.png", 20, 12))
	tooltip.visible = false
	tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip.z_index = 30
	add_child(tooltip)
	tooltip_label = RichTextLabel.new()
	tooltip_label.bbcode_enabled = true
	tooltip_label.fit_content = true
	tooltip_label.scroll_active = false
	tooltip_label.custom_minimum_size = Vector2(248, 0)
	tooltip_label.add_theme_font_size_override("normal_font_size", 12)
	tooltip_label.add_theme_color_override("default_color", UIKit.TEXT)
	tooltip.add_child(tooltip_label)


func _build_overlay() -> void:
	overlay = Control.new()
	UIKit.full_rect(overlay)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.28)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_overlay_click)
	overlay.add_child(dim)
	left_win = _make_window(true)
	right_win = _make_window(false)
	mid_win = _panel()
	mid_win.visible = false
	mid_win.set_anchors_preset(Control.PRESET_CENTER)
	mid_win.offset_left = -220
	mid_win.offset_right = 220
	mid_win.offset_top = -180
	mid_win.offset_bottom = 180
	overlay.add_child(mid_win)
	var mid_v := UIKit.vbox(6)
	mid_win.add_child(mid_v)
	var mid_head := _header_row("Panel", hide_overlay)
	mid_title = mid_head.get_meta("title_label")
	mid_v.add_child(mid_head)
	mid_body = UIKit.vbox(4)
	mid_v.add_child(mid_body)
	overlay_card = left_win
	overlay_title = left_title
	overlay_body = left_body


func _make_window(left: bool) -> PanelContainer:
	var win := _panel()
	win.visible = false
	if left:
		win.set_anchors_preset(Control.PRESET_TOP_LEFT)
		win.offset_left = 6
		win.offset_top = WIN_TOP
		win.offset_right = 520
		win.offset_bottom = WIN_TOP + WIN_H
	else:
		win.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		win.offset_left = -436
		win.offset_top = WIN_TOP
		win.offset_right = -6
		win.offset_bottom = WIN_TOP + WIN_H
	overlay.add_child(win)
	var col := UIKit.vbox(4)
	win.add_child(col)
	var head := _header_row("Panel", hide_overlay)
	col.add_child(head)
	var body := UIKit.vbox(4)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	if left:
		left_title = head.get_meta("title_label")
		left_body = body
	else:
		right_title = head.get_meta("title_label")
		right_body = body
	return win


func _header_row(title: String, close_cb: Callable) -> HBoxContainer:
	var row := UIKit.hbox(6)
	var plate := PanelContainer.new()
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.add_theme_stylebox_override("panel", UIKit.frame_box_xy("res://assets/ui/ui_header_9.png", 36, 12, 10))
	var lab := UIKit.label(title, 14, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER, false)
	plate.add_child(lab)
	row.add_child(plate)
	var close := TextureButton.new()
	close.texture_normal = load("res://assets/ui/ui_close.png")
	close.ignore_texture_size = true
	close.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	close.custom_minimum_size = Vector2(28, 28)
	close.pressed.connect(close_cb)
	row.add_child(close)
	row.set_meta("title_label", lab)
	return row


func _build_context() -> void:
	context_menu = PanelContainer.new()
	context_menu.add_theme_stylebox_override("panel", _frame("res://assets/ui/ui_tooltip_9.png", 18, 8))
	context_menu.visible = false
	context_menu.z_index = 35
	context_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(context_menu)


func _overlay_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		context_menu.visible = false
		tooltip.visible = false


func _chrome_visible(show_chrome: bool) -> void:
	if log_panel:
		log_panel.visible = show_chrome
	if belt_row:
		belt_row.visible = show_chrome


func hide_overlay() -> void:
	overlay.visible = false
	_chrome_visible(true)
	left_win.visible = false
	right_win.visible = false
	mid_win.visible = false
	tooltip.visible = false
	context_menu.visible = false
	open_mode = ""
	_clear_drag()


func _open_side(which: String, title: String) -> VBoxContainer:
	overlay.visible = true
	_chrome_visible(false)
	tooltip.visible = false
	context_menu.visible = false
	mid_win.visible = false
	if which == "left":
		left_win.visible = true
		left_win.offset_bottom = WIN_TOP + WIN_H
		left_title.text = title
		_clear(left_body)
		overlay_body = left_body
		overlay_title = left_title
		overlay_card = left_win
		return left_body
	right_win.visible = true
	right_title.text = title
	_clear(right_body)
	overlay_body = right_body
	overlay_title = right_title
	overlay_card = right_win
	return right_body


func _open_mid(title: String) -> void:
	overlay.visible = true
	_chrome_visible(false)
	left_win.visible = false
	right_win.visible = false
	mid_win.visible = true
	mid_title.text = title
	tooltip.visible = false
	context_menu.visible = false
	_clear(mid_body)
	overlay_body = mid_body
	overlay_title = mid_title
	overlay_card = mid_win
	open_mode = "mid"


func _clear(box: VBoxContainer) -> void:
	for child in box.get_children():
		child.queue_free()


func _on_message(_text: String) -> void:
	_refresh_log()


func _refresh_log() -> void:
	var lines: Array = GameState.log_lines
	var start := maxi(0, lines.size() - 40)
	var shown: PackedStringArray = []
	for i in range(start, lines.size()):
		shown.append(str(lines[i]))
	var bb := ""
	var count := shown.size()
	for i in count:
		var age := count - 1 - i
		var alpha := 1.0 if age == 0 else clampf(1.0 - float(age) * 0.12, 0.38, 0.92)
		var col := Color(UIKit.TEXT, alpha)
		bb += "[color=#%s]%s[/color]" % [col.to_html(true), str(shown[i]).replace("[", "(")]
		if i < count - 1:
			bb += "\n"
	log_label.text = bb
	if log_scroll:
		call_deferred("_scroll_log_end")


func _scroll_log_end() -> void:
	if log_scroll:
		log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)


func refresh() -> void:
	if hp_bar == null:
		return
	GameState.recalc_vitals(false)
	hp_bar.max_value = GameState.max_hp()
	mana_bar.max_value = GameState.max_mana()
	hp_bar.value = GameState.hp
	mana_bar.value = GameState.mana
	hp_label.text = "%.0f / %.0f" % [GameState.hp, GameState.max_hp()]
	mana_label.text = "%.0f / %.0f" % [GameState.mana, GameState.max_mana()]
	_refresh_hotbar()
	_refresh_belt()
	_refresh_status()
	_refresh_log()


func _refresh_hotbar() -> void:
	for i in hotbar_buttons.size():
		var btn: Button = hotbar_buttons[i]
		var ability_id := str(GameState.hotbar[i]) if i < GameState.hotbar.size() else ""
		btn.icon = null
		btn.text = str(i + 1)
		if ability_id.is_empty():
			continue
		var tex: Texture2D = load(GameData.ability_icon_path(ability_id))
		if tex:
			btn.icon = tex
			btn.expand_icon = true
			btn.text = ""
		var cd: int = GameState.cooldown_of(ability_id)
		btn.modulate = Color(0.55, 0.55, 0.55) if cd > 0 else Color.WHITE
		var tint: Color = Stoneshard.ability(ability_id).get("tint", Color.WHITE)
		if cd <= 0:
			btn.modulate = tint


func _refresh_belt() -> void:
	for i in belt_buttons.size():
		var btn: Button = belt_buttons[i]
		var item_id := str(GameState.belt[i]) if i < GameState.belt.size() else ""
		btn.icon = null
		btn.text = ""
		if item_id.is_empty():
			continue
		var tex: Texture2D = load(GameData.item_icon_path(item_id))
		if tex:
			btn.icon = tex
			btn.expand_icon = true


func _status_icon(index: int) -> Texture2D:
	var sheet: Texture2D = load("res://assets/ui/status_effect_icons_sheet.png")
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	var col := index % 4
	var row := int(index / 4)
	atlas.region = Rect2(col * 160, row * 160, 160, 160)
	return atlas


func _refresh_status() -> void:
	for child in status_row.get_children():
		child.queue_free()
	var icons: Array = []
	if GameState.is_bleeding():
		icons.append(0)
	if GameState.pain >= 20.0:
		icons.append(3)
	if GameState.shock > 0:
		icons.append(2)
	if GameState.cloak_turns > 0:
		icons.append(6)
	if GameState.shield_turns > 0:
		icons.append(7)
	if GameState.daze > 0:
		icons.append(4)
	for index in icons:
		var rect := TextureRect.new()
		rect.texture = _status_icon(int(index))
		rect.custom_minimum_size = Vector2(22, 22)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		status_row.add_child(rect)


func _hotbar_pressed(index: int) -> void:
	request_hotbar.emit(index)


func _hotbar_hover(index: int) -> void:
	if index >= GameState.hotbar.size():
		return
	var ability_id := str(GameState.hotbar[index])
	if ability_id.is_empty():
		tooltip.visible = false
		return
	_show_ability_tip(ability_id)


func _hotbar_drop(index: int, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not drag_item.is_empty():
		if Stoneshard.ABILITIES.has(drag_item):
			GameState.assign_hotbar(index, drag_item)
			_clear_drag()
			refresh()


func _belt_pressed(index: int) -> void:
	var item_id := str(GameState.belt[index]) if index < GameState.belt.size() else ""
	if item_id.is_empty():
		return
	status_text.emit(GameState.use_consumable(item_id))
	refresh()


func _place_tip() -> void:
	tooltip.visible = true
	_resize_tip()
	call_deferred("_resize_tip")


func _resize_tip() -> void:
	if tooltip == null or not tooltip.visible:
		return
	tooltip.reset_size()
	var tip_size := tooltip.get_combined_minimum_size()
	tip_size.x = maxf(tip_size.x, 268.0)
	tip_size.y = maxf(tip_size.y, 48.0)
	tooltip.size = tip_size
	var pos := get_local_mouse_position() + Vector2(16, 16)
	if tip_pin != Vector2.INF:
		pos = tip_pin
	elif tip_anchor != null and is_instance_valid(tip_anchor) and tip_anchor.is_inside_tree():
		var rect := tip_anchor.get_global_rect()
		var local := rect.position - global_position
		pos = local + Vector2(rect.size.x + 8.0, 0.0)
		if pos.x + tip_size.x > 1272.0:
			pos.x = local.x - tip_size.x - 8.0
		pos.y = local.y
	pos.x = clampf(pos.x, 8.0, 1280.0 - tip_size.x - 8.0)
	pos.y = clampf(pos.y, 8.0, 720.0 - tip_size.y - 8.0)
	tooltip.position = pos


func _wrap_label(text: String, color: Color) -> Label:
	var lab := UIKit.label(text, 11, color, HORIZONTAL_ALIGNMENT_LEFT, true)
	var lines := maxi(1, int(ceil(float(text.length()) / 32.0)))
	lab.custom_minimum_size = Vector2(236, lines * 16 + 4)
	lab.size = Vector2(236, lines * 16 + 4)
	return lab


func _show_tip(text: String) -> void:
	for child in tooltip.get_children():
		if child != tooltip_label:
			child.queue_free()
	tooltip_label.visible = true
	tooltip_label.custom_minimum_size = Vector2(248, 0)
	tooltip_label.text = text
	tip_anchor = null
	tip_pin = Vector2.INF
	_place_tip()


func _rarity_of(item_id: String) -> String:
	var price := int(GameData.item(item_id).get("price", 0))
	if price >= 200:
		return "Rare"
	if price >= 80:
		return "Uncommon"
	return "Common"


func _rarity_color(rarity: String) -> Color:
	if rarity == "Rare":
		return UIKit.AMBER
	if rarity == "Uncommon":
		return UIKit.COBALT
	return UIKit.TEXT


func _item_type(item_id: String) -> String:
	var data: Dictionary = GameData.item(item_id)
	var weapon := str(data.get("weapon_class", ""))
	if not weapon.is_empty():
		return weapon.capitalize()
	var equip := str(data.get("equip", ""))
	if not equip.is_empty():
		return equip.replace("_", " ").capitalize()
	return str(data.get("slot", "item")).capitalize()


func _tip_icon(path: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(path)
	icon.custom_minimum_size = Vector2(14, 14)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _tip_stat(icon_path: String, caption: String, value: String) -> Control:
	var row := UIKit.hbox(6)
	row.add_child(_tip_icon(icon_path))
	var lab := UIKit.label(caption, 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lab)
	row.add_child(UIKit.label(value, 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT, false))
	return row


func _show_item_tip(item_id: String, extra: String = "") -> void:
	for child in tooltip.get_children():
		if child != tooltip_label:
			child.queue_free()
	tooltip_label.visible = false
	tooltip_label.custom_minimum_size = Vector2.ZERO
	tooltip_label.text = ""
	var data: Dictionary = GameData.item(item_id)
	var rarity := _rarity_of(item_id)
	var box := UIKit.vbox(3)
	box.custom_minimum_size = Vector2(248, 0)
	box.size = Vector2(248, 0)
	tooltip.add_child(box)
	box.add_child(UIKit.label(GameData.item_name(item_id), 14, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_LEFT, false))
	box.add_child(UIKit.label("%s  ·  %s" % [rarity, _item_type(item_id)], 11, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_LEFT, false))
	var div := TextureRect.new()
	div.texture = load("res://assets/ui/ui_divider.png")
	div.custom_minimum_size = Vector2(220, 8)
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_SCALE
	box.add_child(div)
	if int(data.get("damage", 0)) > 0:
		box.add_child(_tip_stat("res://assets/ui/attr_str.png", "Damage", str(data.get("damage", 0))))
	if int(data.get("defense", 0)) > 0:
		box.add_child(_tip_stat("res://assets/ui/sil_chest.png", "Protection", str(data.get("defense", 0))))
	if int(data.get("range", 0)) > 0:
		box.add_child(_tip_stat("res://assets/ui/attr_per.png", "Range", str(data.get("range", 0))))
	box.add_child(_tip_stat("res://assets/ui/treat_bandage.png", "Durability", "100/100"))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 100
	bar.value = 100
	bar.custom_minimum_size = Vector2(220, 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dura_bg := UIKit.panel_box(Color("0e0d0b"), Color("3a3228"), 1, 1)
	var dura_fill := UIKit.panel_box(Color("6fbf73"), Color("6fbf73"), 0, 1)
	bar.add_theme_stylebox_override("background", dura_bg)
	bar.add_theme_stylebox_override("fill", dura_fill)
	box.add_child(bar)
	box.add_child(_tip_stat("res://assets/ui/status_fatigue.png", "Weight", str(data.get("weight", "light")).capitalize()))
	var size: Vector2i = Stoneshard.footprint(item_id)
	box.add_child(_tip_stat("res://assets/ui/ui_slot.png", "Size", "%dx%d" % [size.x, size.y]))
	var desc := str(data.get("desc", ""))
	if not desc.is_empty():
		var desc_lab := RichTextLabel.new()
		desc_lab.bbcode_enabled = false
		desc_lab.fit_content = true
		desc_lab.scroll_active = false
		desc_lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lab.custom_minimum_size = Vector2(236, 34)
		desc_lab.add_theme_font_size_override("normal_font_size", 11)
		desc_lab.add_theme_color_override("default_color", UIKit.TEXT)
		desc_lab.text = desc
		box.add_child(desc_lab)
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 6)
		box.add_child(gap)
	if not extra.is_empty():
		box.add_child(UIKit.label(extra, 11, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var value_row := UIKit.hbox(4)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_row.add_child(spacer)
	value_row.add_child(_tip_icon("res://assets/ui/ui_coin.png"))
	value_row.add_child(UIKit.label("%d" % int(data.get("price", 0)), 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_RIGHT, false))
	box.add_child(value_row)
	tip_anchor = null
	tip_pin = Vector2.INF
	_place_tip()


func _item_tip(item_id: String) -> String:
	return GameData.item_name(item_id)


func _ability_state(ability_id: String) -> String:
	if GameState.learned_abilities.has(ability_id):
		return "Learned"
	if GameState.can_learn(ability_id).is_empty():
		return "Learnable"
	return "Locked"


func _ability_scaling(data: Dictionary) -> String:
	if bool(data.get("magic", false)):
		var tree_id := str(data.get("tree", ""))
		if tree_id == "electromancy":
			return "Scales with Willpower, Magic Power, and Electromantic Power."
		return "Scales with Willpower and Magic Power."
	if str(data.get("kind", "")) == "passive":
		return "Passive bonus. No energy cost."
	var weapon := str(data.get("weapon", ""))
	if weapon.is_empty():
		return "Scales with the matching attribute and Weapon Damage."
	return "Scales with Strength and Weapon Damage. Needs a %s." % weapon


func _show_ability_tip(ability_id: String, anchor: Control = null) -> void:
	selected_ability = ability_id
	_fill_ability_details()
	if anchor != null:
		tip_anchor = anchor
	elif open_mode == "abilities" and right_win != null and right_win.visible:
		tip_anchor = _ability_anchor(ability_id)
	else:
		tip_anchor = null
	tip_pin = Vector2.INF
	var data: Dictionary = Stoneshard.ability(ability_id)
	var cost: int = GameState.energy_cost(int(data.get("energy", 0)))
	var backfire: float = float(GameState.derived_stats().get("backfire", 0.0)) if bool(data.get("magic", false)) else 0.0
	for child in tooltip.get_children():
		if child != tooltip_label:
			child.queue_free()
	tooltip_label.visible = false
	tooltip_label.custom_minimum_size = Vector2.ZERO
	tooltip_label.text = ""
	var box := UIKit.vbox(3)
	box.custom_minimum_size = Vector2(248, 0)
	box.size = Vector2(248, 0)
	tooltip.add_child(box)
	box.add_child(UIKit.label(str(data.get("name", ability_id)), 14, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	box.add_child(UIKit.label("%s  ·  %s" % [str(data.get("kind", "")).capitalize(), _ability_state(ability_id)], 11, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var div := TextureRect.new()
	div.texture = load("res://assets/ui/ui_divider.png")
	div.custom_minimum_size = Vector2(220, 8)
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_SCALE
	box.add_child(div)
	box.add_child(_tip_stat("res://assets/ui/attr_wil.png", "Energy", str(cost)))
	box.add_child(_tip_stat("res://assets/ui/status_fatigue.png", "Cooldown", str(GameState.cooldown_turns(int(data.get("cooldown", 0))))))
	box.add_child(_tip_stat("res://assets/ui/attr_per.png", "Range", str(int(data.get("range", 0)))))
	box.add_child(_tip_stat("res://assets/ui/status_pain.png", "Backfire", "%.1f%%" % backfire))
	if int(data.get("damage", 0)) > 0:
		box.add_child(_tip_stat("res://assets/ui/attr_str.png", "Power", str(int(data.get("damage", 0)))))
	box.add_child(_wrap_label(str(data.get("desc", "")), UIKit.TEXT))
	box.add_child(_wrap_label(_ability_scaling(data), UIKit.COBALT))
	_place_tip()


func _ability_anchor(ability_id: String) -> Control:
	if right_win == null:
		return null
	return _find_ability_node(right_win, ability_id)


func _find_ability_node(node: Node, ability_id: String) -> Control:
	if node is Control and str(node.get_meta("ability_id", "")) == ability_id:
		return node
	for child in node.get_children():
		var found := _find_ability_node(child, ability_id)
		if found != null:
			return found
	return null


func _fill_ability_panel(box: VBoxContainer) -> void:
	if box == null:
		return
	for child in box.get_children():
		child.queue_free()
	if selected_ability.is_empty() or not Stoneshard.ABILITIES.has(selected_ability):
		box.add_child(UIKit.label("Select an ability", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false))
		return
	var data: Dictionary = Stoneshard.ability(selected_ability)
	var cost: int = GameState.energy_cost(int(data.get("energy", 0)))
	var backfire: float = float(GameState.derived_stats().get("backfire", 0.0)) if bool(data.get("magic", false)) else 0.0
	box.add_child(UIKit.label(str(data.get("name", selected_ability)), 13, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	box.add_child(UIKit.label("%s  ·  %s" % [str(data.get("kind", "")).capitalize(), _ability_state(selected_ability)], 11, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	box.add_child(UIKit.label("Energy %d    Cooldown %d" % [cost, GameState.cooldown_turns(int(data.get("cooldown", 0)))], 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
	box.add_child(UIKit.label("Range %d    Backfire %.1f%%" % [int(data.get("range", 0)), backfire], 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var desc := UIKit.label(str(data.get("desc", "")), 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	desc.custom_minimum_size = Vector2(190, 32)
	box.add_child(desc)
	var scale := UIKit.label(_ability_scaling(data), 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true)
	scale.custom_minimum_size = Vector2(190, 32)
	box.add_child(scale)


func _fill_ability_details() -> void:
	_fill_ability_panel(ability_detail_right)


func _tree_points_spent(tree_id: String) -> int:
	var spent := 0
	for ability_id in Stoneshard.tree_abilities(tree_id):
		if GameState.learned_abilities.has(ability_id):
			spent += 1
	return spent


func show_character() -> void:
	open_mode = "character"
	right_win.visible = false
	var body := _open_side("left", "CHARACTER")
	left_win.offset_right = 540
	left_win.offset_bottom = 586
	var top := UIKit.hbox(8)
	body.add_child(top)
	top.add_child(_paperdoll(false))
	var stats := UIKit.vbox(3)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(stats)
	stats.add_child(UIKit.label(GameState.spacer_name, 15, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	stats.add_child(UIKit.label(str(Stoneshard.origin(GameState.origin_id).get("name", GameState.origin_id)), 12, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	stats.add_child(UIKit.label("Level %d    SP %d    AP %d" % [GameState.level, GameState.stat_points, GameState.ability_points], 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var xp := ProgressBar.new()
	xp.show_percentage = false
	xp.max_value = GameState.xp_needed()
	xp.value = GameState.xp
	xp.custom_minimum_size = Vector2(160, 10)
	stats.add_child(xp)
	stats.add_child(UIKit.label("XP %d / %d" % [GameState.xp, GameState.xp_needed()], 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false))
	for attr in Stoneshard.ATTRIBUTES:
		stats.add_child(_attr_row(str(attr)))
	var derived: Dictionary = GameState.derived_stats()
	var cols := UIKit.hbox(6)
	cols.add_child(_stat_column("COMBAT", [
		["Weapon Damage", "%.0f%%" % derived.weapon_damage, "Scales melee and ranged weapon hits."],
		["Accuracy", "%.0f%%" % derived.accuracy, "Chance to land a strike."],
		["Crit Chance", "%.0f%%" % derived.crit_chance, "Chance for a critical hit."],
		["Crit Efficiency", "%.0f%%" % derived.crit_efficiency, "Bonus damage on a critical hit."],
		["Fumble", "%.0f%%" % derived.fumble, "Chance to fumble an attack."],
		["Armor Pen", "%.0f%%" % derived.armor_pen, "Ignores part of enemy protection."],
		["Bodypart Damage", "%.0f%%" % derived.bodypart_damage, "Injury dealt to body parts."],
		["Armor Damage", "%.0f%%" % derived.armor_damage, "Wear dealt to enemy armor."],
	]))
	cols.add_child(_stat_column("SURVIVAL", [
		["Max Health", "%.0f" % GameState.max_hp(), "Hit points before collapse."],
		["Max Energy", "%.0f" % GameState.max_mana(), "Energy for abilities and casts."],
		["Energy Rest.", "%.0f%%" % derived.energy_restoration, "Energy recovered each turn. Heavy armor cuts this."],
		["Protection", "%.0f" % derived.protection, "Flat damage reduction from armor."],
		["Dodge", "%.0f%%" % derived.dodge, "Chance to avoid a hit."],
		["Block", "%.0f%%" % derived.block_chance, "Chance to block with a shield."],
		["Block Power", "%.0f" % derived.block_power, "Damage stopped by a block."],
		["Vision", "%d" % int(derived.vision), "Sight radius in tiles."],
	]))
	var stat_scroll := ScrollContainer.new()
	stat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stat_scroll.custom_minimum_size = Vector2(480, 168)
	stat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(stat_scroll)
	var stat_wrap := UIKit.vbox(2)
	stat_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_scroll.add_child(stat_wrap)
	stat_wrap.add_child(cols)
	var cols2 := UIKit.hbox(8)
	stat_wrap.add_child(cols2)
	cols2.add_child(_stat_column("MAGIC", [
		["Magic Power", "%.0f%%" % derived.magic_power, "Scales spell damage."],
		["Electromantic", "%.0f%%" % derived.electromantic_power, "Bonus power for Electromancy."],
		["Backfire", "%.1f%%" % derived.backfire, "Chance a spell turns on the caster."],
		["Miracle", "%.0f%%" % derived.miracle, "Chance a treatment exceeds its normal effect."],
		["Cooldown", "%.0f%%" % derived.cooldown_duration, "Ability cooldown duration."],
		["Energy Cost", "%.0f%%" % derived.energy_cost, "Ability energy cost."],
	]))
	cols2.add_child(_stat_column("RESIST", [
		["Move Resist", "%.0f%%" % derived.move_resistance, "Resistance to forced movement."],
		["Control Resist", "%.0f%%" % derived.control_resistance, "Resistance to control effects."],
		["Counter", "%.0f%%" % derived.counter, "Chance to counter after a block or dodge."],
		["Block Recovery", "%.0f" % derived.block_recovery, "How quickly block recovers."],
		["Healing", "%.0f%%" % derived.healing_efficiency, "Effectiveness of healing."],
		["Health Rest.", "%.0f%%" % derived.health_restoration, "Health recovered while resting."],
	]))


func _attr_row(attr: String) -> Control:
	var line := UIKit.hbox(4)
	var icon := TextureRect.new()
	icon.texture = load("res://assets/ui/attr_%s.png" % attr.substr(0, 3))
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(icon)
	var lab := UIKit.label(str(Stoneshard.ATTR_LABELS[attr]), 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(lab)
	line.add_child(UIKit.label("%d" % int(GameState.attributes.get(attr, 10)), 13, UIKit.AMBER, HORIZONTAL_ALIGNMENT_RIGHT, false))
	var plus := TextureButton.new()
	plus.texture_normal = load("res://assets/ui/ui_plus.png")
	plus.ignore_texture_size = true
	plus.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	plus.custom_minimum_size = Vector2(24, 24)
	plus.disabled = GameState.stat_points <= 0 or int(GameState.attributes.get(attr, 10)) >= 30
	plus.pressed.connect(_spend.bind(attr))
	line.add_child(plus)
	return line


func _stat_column(title: String, rows: Array) -> Control:
	var col := UIKit.vbox(1)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(UIKit.label(title, 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	var div := TextureRect.new()
	div.texture = load("res://assets/ui/ui_divider.png")
	div.custom_minimum_size = Vector2(120, 8)
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_SCALE
	col.add_child(div)
	for row in rows:
		var line := UIKit.hbox(4)
		var lab := UIKit.label(str(row[0]), 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false)
		lab.custom_minimum_size = Vector2(118, 0)
		lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lab.mouse_filter = Control.MOUSE_FILTER_STOP
		lab.mouse_entered.connect(_show_tip.bind(str(row[2])))
		line.add_child(lab)
		var val := UIKit.label(str(row[1]), 10, UIKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT, false)
		val.mouse_filter = Control.MOUSE_FILTER_STOP
		val.mouse_entered.connect(_show_tip.bind("%s: %s\n%s" % [str(row[0]), str(row[1]), str(row[2])]))
		line.add_child(val)
		col.add_child(line)
	return col


func _paperdoll(compact: bool) -> Control:
	var wrap := UIKit.vbox(3)
	var slot_px := 36 if compact else 38
	var head := UIKit.hbox(3)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(head)
	head.add_child(_equip_slot("head", slot_px))
	var mid := UIKit.hbox(3)
	wrap.add_child(mid)
	var left_col := UIKit.vbox(3)
	mid.add_child(left_col)
	left_col.add_child(_equip_slot("amulet", slot_px))
	left_col.add_child(_equip_slot("main_hand", slot_px))
	left_col.add_child(_equip_slot("ring1", slot_px))
	var portrait := UIKit.vbox(2)
	mid.add_child(portrait)
	portrait.add_child(UIKit.sprite_rect(GameState.player_sprite, Vector2(72 if compact else 84, 96 if compact else 112)))
	var plinth := TextureRect.new()
	plinth.texture = load("res://assets/ui/ui_plinth.png")
	plinth.custom_minimum_size = Vector2(78 if compact else 92, 16)
	plinth.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plinth.stretch_mode = TextureRect.STRETCH_SCALE
	portrait.add_child(plinth)
	var right_col := UIKit.vbox(3)
	mid.add_child(right_col)
	right_col.add_child(_equip_slot("backpack", slot_px))
	right_col.add_child(_equip_slot("off_hand", slot_px))
	right_col.add_child(_equip_slot("ring2", slot_px))
	var low := UIKit.hbox(3)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(low)
	low.add_child(_equip_slot("hands", slot_px))
	low.add_child(_equip_slot("chest", slot_px))
	low.add_child(_equip_slot("belt", slot_px))
	low.add_child(_equip_slot("boots", slot_px))
	return wrap


func _sil_for(slot: String) -> String:
	match slot:
		"head":
			return "sil_head"
		"amulet":
			return "sil_amulet"
		"ring1", "ring2":
			return "sil_ring"
		"hands":
			return "sil_hands"
		"boots":
			return "sil_boots"
		"belt":
			return "sil_belt"
		"backpack":
			return "sil_back"
		"main_hand":
			return "sil_main"
		"off_hand":
			return "sil_off"
		"chest":
			return "sil_chest"
		_:
			return "sil_chest"


func _equip_slot(slot: String, px: int) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var frame := TextureRect.new()
	frame.texture = load("res://assets/ui/ui_slot.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	UIKit.full_rect(frame)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(frame)
	var item_id := str(GameState.equipment.get(slot, ""))
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 6
	art.offset_top = 6
	art.offset_right = -6
	art.offset_bottom = -6
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if item_id.is_empty():
		art.texture = load("res://assets/ui/%s.png" % _sil_for(slot))
		art.modulate = Color(1.15, 1.08, 0.95, 1.0)
	else:
		art.texture = load(GameData.item_icon_path(item_id))
	holder.add_child(art)
	var hit := Button.new()
	hit.flat = true
	UIKit.full_rect(hit)
	hit.mouse_entered.connect(_equip_hover.bind(slot))
	hit.pressed.connect(_unequip.bind(slot))
	holder.add_child(hit)
	return holder


func _equip_hover(slot: String) -> void:
	var item_id := str(GameState.equipment.get(slot, ""))
	if item_id.is_empty():
		_show_tip(slot.replace("_", " ").capitalize())
	else:
		_show_item_tip(item_id)


func _spend(attr: String) -> void:
	status_text.emit(GameState.spend_stat(attr))
	show_character()


func show_inventory() -> void:
	open_mode = "inventory"
	left_win.visible = false
	right_win.offset_left = -456
	var body := _open_side("right", "INVENTORY")
	body.add_child(_paperdoll(true))
	GameState.ensure_placements()
	bag_grid = _make_bag_grid(GameState.placements, false)
	body.add_child(bag_grid)
	body.add_child(_inv_footer())


func _inv_footer() -> Control:
	var foot := UIKit.vbox(2)
	var weight := ProgressBar.new()
	weight.show_percentage = false
	weight.max_value = maxf(1.0, GameState.carry_capacity())
	weight.value = GameState.carry_weight()
	weight.custom_minimum_size = Vector2(200, 10)
	foot.add_child(weight)
	var row := UIKit.hbox(8)
	foot.add_child(row)
	row.add_child(UIKit.label("Weight %.1f / %.1f" % [GameState.carry_weight(), GameState.carry_capacity()], 11, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var gold := UIKit.label("%d CR" % GameState.credits, 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_RIGHT, false)
	gold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gold)
	return foot


func _make_bag_grid(places: Array, vendor: bool) -> Control:
	var grid := Control.new()
	var cols := 10 if not vendor else 8
	var rows := 6
	grid.custom_minimum_size = Vector2(cols * CELL, rows * CELL)
	grid.mouse_filter = Control.MOUSE_FILTER_STOP
	for y in rows:
		for x in cols:
			var cell := TextureRect.new()
			cell.texture = load("res://assets/ui/ui_slot.png")
			cell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cell.stretch_mode = TextureRect.STRETCH_SCALE
			cell.position = Vector2(x * CELL, y * CELL)
			cell.size = Vector2(CELL, CELL)
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.add_child(cell)
	for i in places.size():
		var place: Dictionary = places[i]
		var item_id := str(place.get("id", ""))
		var size: Vector2i = Stoneshard.footprint(item_id)
		grid.add_child(_bag_item(i, item_id, int(place.get("x", 0)), int(place.get("y", 0)), size, vendor))
	if vendor:
		vendor_grid = grid
	else:
		bag_grid = grid
	return grid


func _bag_item(index: int, item_id: String, gx: int, gy: int, size: Vector2i, vendor: bool) -> Control:
	var holder := Control.new()
	holder.position = Vector2(gx * CELL, gy * CELL)
	holder.size = Vector2(size.x * CELL, size.y * CELL)
	holder.custom_minimum_size = holder.size
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	var wash := ColorRect.new()
	wash.color = Color(0.45, 0.72, 0.78, 0.16)
	wash.position = Vector2(2, 2)
	wash.size = holder.size - Vector2(4, 4)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(wash)
	var icon := TextureRect.new()
	icon.texture = load(GameData.item_icon_path(item_id))
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tall := size.y > size.x
	if tall:
		var side := float(size.y * CELL - 4)
		icon.size = Vector2(side, side)
		icon.pivot_offset = icon.size * 0.5
		icon.rotation = deg_to_rad(-45.0)
		icon.position = (holder.size - icon.size) * 0.5
	else:
		icon.position = Vector2(3, 3)
		icon.size = holder.size - Vector2(6, 6)
	holder.add_child(icon)
	holder.gui_input.connect(_bag_item_input.bind(index, item_id, vendor))
	holder.mouse_entered.connect(_show_item_hover.bind(item_id, vendor))
	return holder


func _show_item_hover(item_id: String, vendor: bool) -> void:
	var extra := ""
	if open_mode == "trade":
		var price := GameData.vendor_price(item_id, 0.0, vendor)
		extra = "%s  %d CR" % ["Buy" if vendor else "Sell", price]
	_show_item_tip(item_id, extra)


func _bag_item_input(index: int, item_id: String, vendor: bool, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT and not vendor:
			_show_context(item_id)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_begin_drag(item_id, "vendor" if vendor else "bag", index)


func _begin_drag(item_id: String, kind: String, index: int) -> void:
	drag_item = item_id
	drag_kind = kind
	drag_index = index
	drag_ghost.texture = load(GameData.item_icon_path(item_id))
	var size: Vector2i = Stoneshard.footprint(item_id)
	drag_ghost.size = Vector2(size.x * CELL, size.y * CELL)
	drag_ghost.rotation = deg_to_rad(-45.0) if size.y > size.x else 0.0
	drag_ghost.pivot_offset = drag_ghost.size * 0.5
	drag_ghost.visible = true
	drag_ghost.global_position = get_global_mouse_position() - drag_ghost.size * 0.5
	_show_item_tip(item_id)


func _finish_drag() -> void:
	if drag_item.is_empty():
		return
	var mouse := get_global_mouse_position()
	if open_mode == "trade" and drag_kind == "bag" and vendor_grid and _contains(vendor_grid, mouse):
		status_text.emit(GameState.sell_item(drag_item))
		_clear_drag()
		show_trade(_trade_vendor)
		return
	if open_mode == "trade" and drag_kind == "vendor" and bag_grid and _contains(bag_grid, mouse):
		status_text.emit(GameState.buy_item(drag_item))
		_clear_drag()
		show_trade(_trade_vendor)
		return
	if drag_kind == "bag" and bag_grid and _contains(bag_grid, mouse):
		var local: Vector2 = bag_grid.get_global_transform().affine_inverse() * mouse
		var cx := int(local.x / CELL)
		var cy := int(local.y / CELL)
		GameState.move_placement(drag_index, cx, cy)
		_clear_drag()
		if open_mode == "trade":
			show_trade(_trade_vendor)
		else:
			show_inventory()
		return
	_clear_drag()


func _contains(node: Control, mouse: Vector2) -> bool:
	return node.get_global_rect().has_point(mouse)


func _clear_drag() -> void:
	drag_item = ""
	drag_kind = ""
	drag_index = -1
	if drag_ghost:
		drag_ghost.visible = false
		drag_ghost.rotation = 0.0
		drag_ghost.size = Vector2(40, 40)


func _show_context(item_id: String) -> void:
	for child in context_menu.get_children():
		child.queue_free()
	var col := UIKit.vbox(2)
	context_menu.add_child(col)
	var data: Dictionary = GameData.item(item_id)
	var slot := str(data.get("slot", ""))
	if slot == "consumable":
		col.add_child(_menu_btn("Use", _item_action.bind(item_id)))
	if slot == "slate":
		col.add_child(_menu_btn("Read", _item_action.bind(item_id)))
	if not str(data.get("equip", "")).is_empty():
		col.add_child(_menu_btn("Equip", _item_action.bind(item_id)))
	col.add_child(_menu_btn("Drop", _drop_item.bind(item_id)))
	context_menu.visible = true
	context_menu.position = get_local_mouse_position() + Vector2(8, 8)
	context_menu.reset_size()


func _menu_btn(text: String, cb: Callable) -> Button:
	var btn := UIKit.wide_button(text, 24)
	btn.pressed.connect(cb)
	return btn


func _item_action(item_id: String) -> void:
	context_menu.visible = false
	var data: Dictionary = GameData.item(item_id)
	var slot := str(data.get("slot", ""))
	if slot == "slate":
		status_text.emit(GameState.read_slate(item_id))
	elif slot == "consumable":
		status_text.emit(GameState.use_consumable(item_id))
		_assign_belt(item_id)
	elif not str(data.get("equip", "")).is_empty():
		status_text.emit(GameState.equip_item(item_id))
	if open_mode == "trade":
		show_trade(_trade_vendor)
	else:
		show_inventory()


func _drop_item(item_id: String) -> void:
	context_menu.visible = false
	status_text.emit(GameState.drop_item(item_id))
	if open_mode == "trade":
		show_trade(_trade_vendor)
	else:
		show_inventory()


func _assign_belt(item_id: String) -> void:
	if GameState.belt.has(item_id):
		return
	for i in GameState.belt.size():
		if str(GameState.belt[i]).is_empty():
			GameState.belt[i] = item_id
			return


func show_abilities() -> void:
	open_mode = "abilities"
	left_win.visible = false
	right_win.offset_left = -800
	right_win.offset_bottom = WIN_TOP + WIN_H
	var body := _open_side("right", "ABILITIES")
	if not GameState.unlocked_trees.has(selected_tree):
		for tree_id in GameState.unlocked_trees:
			selected_tree = str(tree_id)
			ability_tab = str(Stoneshard.tree(selected_tree).get("category", "weapon"))
			break
	if selected_ability.is_empty() or str(Stoneshard.ability(selected_ability).get("tree", "")) != selected_tree:
		var ids: Array = Stoneshard.tree_abilities(selected_tree)
		selected_ability = str(ids[0]) if ids.size() > 0 else ""
	var tabs := UIKit.hbox(4)
	body.add_child(tabs)
	for category in ["weapon", "utility", "magic"]:
		tabs.add_child(_tab_btn(category.capitalize(), ability_tab == category, _ability_category.bind(category)))
	var split := UIKit.hbox(8)
	body.add_child(split)
	var left_col := UIKit.vbox(4)
	left_col.custom_minimum_size = Vector2(214, 0)
	split.add_child(left_col)
	var list_scroll := ScrollContainer.new()
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_scroll.custom_minimum_size = Vector2(214, 220)
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(list_scroll)
	var list := UIKit.vbox(2)
	list_scroll.add_child(list)
	for tree_id in Stoneshard.TREE_ORDER.get(ability_tab, []):
		list.add_child(_tree_row(str(tree_id)))
	var left_panel := PanelContainer.new()
	left_panel.add_theme_stylebox_override("panel", _frame("res://assets/ui/ui_tooltip_9.png", 16, 8))
	left_panel.custom_minimum_size = Vector2(0, 108)
	left_col.add_child(left_panel)
	var tree_info := UIKit.vbox(2)
	left_panel.add_child(tree_info)
	var tree_data: Dictionary = Stoneshard.tree(selected_tree)
	tree_info.add_child(UIKit.label(str(tree_data.get("name", selected_tree)), 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	var blurb := UIKit.label(str(tree_data.get("blurb", "")), 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	blurb.custom_minimum_size = Vector2(190, 48)
	tree_info.add_child(blurb)
	tree_info.add_child(UIKit.label("Points spent  %d / 9" % _tree_points_spent(selected_tree), 11, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var tree_col := UIKit.vbox(4)
	tree_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(tree_col)
	var head := UIKit.hbox(6)
	tree_col.add_child(head)
	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/ui/emblem_%s.png" % selected_tree)
	emblem.custom_minimum_size = Vector2(36, 36)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(emblem)
	var unlocked: bool = GameState.unlocked_trees.has(selected_tree)
	var tree_title := UIKit.vbox(0)
	tree_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tree_title)
	tree_title.add_child(UIKit.label(str(Stoneshard.tree(selected_tree).get("name", selected_tree)), 13, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	tree_title.add_child(UIKit.label("Unlocked" if unlocked else "Locked — read its data slate", 11, UIKit.COBALT if unlocked else UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false))
	tree_col.add_child(_ability_tree())
	var right_panel := PanelContainer.new()
	right_panel.add_theme_stylebox_override("panel", _frame("res://assets/ui/ui_tooltip_9.png", 16, 8))
	right_panel.custom_minimum_size = Vector2(0, 108)
	tree_col.add_child(right_panel)
	ability_detail_right = UIKit.vbox(2)
	right_panel.add_child(ability_detail_right)
	_fill_ability_details()
	body.add_child(UIKit.label("Ability Points  %d" % GameState.ability_points, 13, UIKit.AMBER, HORIZONTAL_ALIGNMENT_RIGHT, false))


func _tab_btn(text: String, on: bool, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(108, 32)
	var path := "res://assets/ui/ui_tab_on.png" if on else "res://assets/ui/ui_tab.png"
	btn.add_theme_stylebox_override("normal", UIKit.frame_box_xy(path, 18, 10, 8))
	btn.add_theme_stylebox_override("hover", UIKit.frame_box_xy("res://assets/ui/ui_tab_on.png", 18, 10, 8))
	btn.add_theme_stylebox_override("pressed", UIKit.frame_box_xy("res://assets/ui/ui_tab_on.png", 18, 10, 8))
	btn.pressed.connect(cb)
	return btn


func _tree_row(tree_id: String) -> Control:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(160, 28)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var unlocked: bool = GameState.unlocked_trees.has(tree_id)
	btn.text = "  " + str(Stoneshard.tree(tree_id).get("name", tree_id))
	btn.icon = load("res://assets/ui/emblem_%s.png" % tree_id)
	btn.expand_icon = true
	btn.modulate = Color.WHITE if unlocked else Color(0.45, 0.45, 0.45)
	if tree_id == selected_tree:
		btn.add_theme_stylebox_override("normal", UIKit.frame_box_xy("res://assets/ui/ui_tab_on.png", 16, 8, 6))
	btn.pressed.connect(_select_tree.bind(tree_id))
	return btn


func _ability_tree() -> Control:
	var canvas := TreeCanvas.new()
	canvas.custom_minimum_size = Vector2(400, 250)
	canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	var spots := {
		1: Vector2(172, 0),
		2: Vector2(72, 62),
		3: Vector2(272, 62),
		4: Vector2(8, 124),
		5: Vector2(172, 124),
		6: Vector2(336, 124),
		7: Vector2(8, 186),
		8: Vector2(172, 186),
		9: Vector2(336, 186),
	}
	var ids: Array = Stoneshard.tree_abilities(selected_tree)
	var centers: Dictionary = {}
	for ability_id in ids:
		var n := int(str(ability_id).get_slice("_", str(ability_id).get_slice_count("_") - 1))
		# ids are tree_1 .. tree_9; tree names can contain underscores
		n = int(str(ability_id).substr(str(ability_id).rfind("_") + 1))
		var pos: Vector2 = spots.get(n, Vector2(156, 8))
		centers[str(ability_id)] = pos + Vector2(22, 22)
	for ability_id in ids:
		var data: Dictionary = Stoneshard.ability(str(ability_id))
		for req in data.get("requires", []):
			if centers.has(str(req)) and centers.has(str(ability_id)):
				canvas.links.append([centers[str(req)], centers[str(ability_id)]])
	canvas.queue_redraw()
	for ability_id in ids:
		var n := int(str(ability_id).substr(str(ability_id).rfind("_") + 1))
		var pos: Vector2 = spots.get(n, Vector2(156, 8))
		canvas.add_child(_ability_node(str(ability_id), pos))
	return canvas


func _ability_node(ability_id: String, pos: Vector2) -> Control:
	var holder := Control.new()
	holder.position = pos
	holder.set_meta("ability_id", ability_id)
	holder.size = Vector2(44, 44)
	holder.custom_minimum_size = Vector2(44, 44)
	var learned: bool = GameState.learned_abilities.has(ability_id)
	var learnable: bool = GameState.can_learn(ability_id).is_empty()
	var frame := TextureRect.new()
	frame.texture = load("res://assets/ui/ui_slot_hot.png" if learned or learnable else "res://assets/ui/ui_slot.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.size = Vector2(44, 44)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if learned:
		frame.modulate = Color("d7b56d")
	holder.add_child(frame)
	var icon := TextureRect.new()
	icon.texture = load(GameData.ability_icon_path(ability_id))
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(5, 5)
	icon.size = Vector2(34, 34)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not learned:
		icon.modulate = Color(0.55, 0.55, 0.55) if learnable else Color(0.28, 0.28, 0.28)
	holder.add_child(icon)
	if not learned and not learnable:
		var lock := TextureRect.new()
		lock.texture = load("res://assets/ui/ui_lock.png")
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.position = Vector2(26, 26)
		lock.size = Vector2(16, 16)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(lock)
	var hit := Button.new()
	hit.flat = true
	hit.size = Vector2(44, 44)
	hit.mouse_entered.connect(_show_ability_tip.bind(ability_id, holder))
	hit.pressed.connect(_learn_or_drag.bind(ability_id))
	holder.add_child(hit)
	return holder


func _ability_category(category: String) -> void:
	ability_tab = category
	var order: Array = Stoneshard.TREE_ORDER.get(category, [])
	if order.size() > 0:
		selected_tree = str(order[0])
	show_abilities()


func _select_tree(tree_id: String) -> void:
	selected_tree = tree_id
	show_abilities()


func _learn_or_drag(ability_id: String) -> void:
	selected_ability = ability_id
	_fill_ability_details()
	if GameState.learned_abilities.has(ability_id):
		drag_item = ability_id
		status_text.emit("Drag %s onto the hotbar." % str(Stoneshard.ability(ability_id).get("name", ability_id)))
		return
	status_text.emit(GameState.learn_ability(ability_id))
	show_abilities()


func show_injury() -> void:
	open_mode = "injury"
	right_win.visible = false
	left_win.offset_right = 560
	var body := _open_side("left", "HEALTH")
	var row := UIKit.hbox(8)
	body.add_child(row)
	row.add_child(_body_doll())
	var parts := UIKit.vbox(2)
	parts.custom_minimum_size = Vector2(170, 0)
	row.add_child(parts)
	parts.add_child(UIKit.label("HEALTH", 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	for part in GameData.BODY_PARTS:
		parts.add_child(_part_row(str(part)))
	var meters := UIKit.vbox(2)
	meters.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(meters)
	meters.add_child(UIKit.label("CONDITIONS", 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	meters.add_child(_meter("pain", "Pain", GameState.pain, true))
	meters.add_child(_meter("intox", "Intoxication", GameState.intoxication, true))
	meters.add_child(_meter("morale", "Morale", GameState.morale, false))
	meters.add_child(_meter("sanity", "Sanity", GameState.sanity, false))
	meters.add_child(_meter("hunger", "Hunger", GameState.hunger, true))
	meters.add_child(_meter("thirst", "Thirst", GameState.thirst, true))
	meters.add_child(_meter("fatigue", "Fatigue", GameState.fatigue, true))
	var treats := UIKit.hbox(6)
	body.add_child(treats)
	for pair in [["treat_bandage", "bandage", "Bandage"], ["treat_splint", "splint", "Splint"], ["treat_stim", "med_stim", "Stim"], ["treat_pain", "painkillers", "Painkillers"]]:
		treats.add_child(_treat_btn(str(pair[0]), str(pair[1]), str(pair[2])))
	body.add_child(UIKit.label("Selected  %s" % GameState.selected_part.replace("_", " "), 12, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))


func _health_color(value: float) -> Color:
	if value >= 75.0:
		return Color("7dae78")
	if value >= 50.0:
		return Color("d4b04a")
	if value >= 25.0:
		return Color("d4843a")
	return Color("c45a4a")


func _body_doll() -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(140, 300)
	holder.size = Vector2(140, 300)
	holder.clip_contents = true
	var doll := TextureRect.new()
	doll.texture = load("res://assets/ui/ui_body_doll.png")
	doll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	UIKit.full_rect(doll)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/ui/body_doll_tint.gdshader")
	mat.set_shader_parameter("head_tint", _health_color(GameState.part_integrity("head")))
	mat.set_shader_parameter("torso_tint", _health_color(GameState.part_integrity("torso")))
	mat.set_shader_parameter("larm_tint", _health_color(GameState.part_integrity("left_arm")))
	mat.set_shader_parameter("rarm_tint", _health_color(GameState.part_integrity("right_arm")))
	mat.set_shader_parameter("lleg_tint", _health_color(GameState.part_integrity("left_leg")))
	mat.set_shader_parameter("rleg_tint", _health_color(GameState.part_integrity("right_leg")))
	doll.material = mat
	doll.mouse_filter = Control.MOUSE_FILTER_STOP
	doll.gui_input.connect(_doll_input.bind(doll))
	holder.add_child(doll)
	return holder


func _doll_input(doll: TextureRect, event: InputEvent) -> void:
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed):
		var local: Vector2 = doll.get_local_mouse_position()
		var uv := Vector2(local.x / maxf(1.0, doll.size.x), local.y / maxf(1.0, doll.size.y))
		var part := _part_at(uv)
		_show_tip("%s  %.0f%%" % [part.replace("_", " "), GameState.part_integrity(part)])
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_select_part(part)


func _part_at(uv: Vector2) -> String:
	if uv.y < 0.20:
		return "head"
	if uv.y < 0.54:
		if uv.x < 0.34:
			return "left_arm"
		if uv.x > 0.66:
			return "right_arm"
		return "torso"
	if uv.x < 0.50:
		return "left_leg"
	return "right_leg"


func _part_row(part: String) -> Control:
	var line := UIKit.hbox(4)
	var btn := UIKit.button(part.replace("_", " "), 22)
	btn.custom_minimum_size = Vector2(86, 22)
	btn.pressed.connect(_select_part.bind(part))
	btn.mouse_entered.connect(_show_tip.bind("%s  %.0f%%%s" % [
		part.replace("_", " "),
		GameState.part_integrity(part),
		"  bleeding" if int(GameState.bleeding.get(part, 0)) > 0 else "",
	]))
	line.add_child(btn)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 100
	bar.value = GameState.part_integrity(part)
	bar.custom_minimum_size = Vector2(70, 10)
	var fill := UIKit.panel_box(_health_color(GameState.part_integrity(part)), _health_color(GameState.part_integrity(part)), 0, 1)
	bar.add_theme_stylebox_override("fill", fill)
	line.add_child(bar)
	line.add_child(UIKit.label("%.0f" % GameState.part_integrity(part), 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT, false))
	return line


func _meter(icon: String, caption: String, value: float, bad_high: bool) -> Control:
	var line := UIKit.hbox(4)
	var art := TextureRect.new()
	art.texture = load("res://assets/ui/status_%s.png" % icon)
	art.custom_minimum_size = Vector2(42, 42)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(art)
	var col := UIKit.vbox(1)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(col)
	col.add_child(UIKit.label("%s  %.0f" % [caption, value], 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 100
	bar.value = value
	bar.custom_minimum_size = Vector2(90, 8)
	var tone := _health_color(100.0 - value) if bad_high else _health_color(value)
	bar.add_theme_stylebox_override("fill", UIKit.panel_box(tone, tone, 0, 1))
	col.add_child(bar)
	line.mouse_entered.connect(_show_tip.bind("%s %.0f" % [caption, value]))
	return line


func _treat_btn(icon: String, item_id: String, caption: String) -> Control:
	var btn := TextureButton.new()
	btn.texture_normal = load("res://assets/ui/%s.png" % icon)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.custom_minimum_size = Vector2(48, 48)
	btn.tooltip_text = caption
	btn.pressed.connect(_treat.bind(item_id))
	btn.mouse_entered.connect(_show_tip.bind("%s\nTreat the selected body part." % caption))
	return btn


func _select_part(part: String) -> void:
	GameState.selected_part = part
	show_injury()


func _treat(item_id: String) -> void:
	status_text.emit(GameState.treat_part(item_id, GameState.selected_part))
	show_injury()


func show_skills() -> void:
	show_abilities()


func show_quests() -> void:
	_open_mid("QUESTS")
	var step: Dictionary = GameData.QUEST_STEPS[clampi(GameState.quest_step, 0, GameData.QUEST_STEPS.size() - 1)]
	mid_body.add_child(UIKit.label(str(step.get("title", "")), 14, UIKit.COBALT))
	mid_body.add_child(UIKit.label(str(step.get("detail", "")), 13, UIKit.TEXT))
	mid_body.add_child(UIKit.label("Raiders %d/2   Cores %d/3   Relay %s   Grelok %s" % [
		GameState.raider_packs_cleared, GameState.cores_salvaged,
		"cleared" if GameState.sentinels_cleared else "held",
		"defeated" if GameState.grelok_defeated else "at large",
	], 12, UIKit.MUTED))


func show_map() -> void:
	_open_mid("ZONE MAP")
	mid_body.add_child(UIKit.label(str(GameData.ZONE_TITLES.get(GameState.world_zone, GameState.world_zone)), 14, UIKit.COBALT))
	mid_body.add_child(UIKit.label("Station wings: Plaza, Trade, Hangar, Housing, Medbay / Cantina. Shuttle ramps reach the Arid Frontier and, once unlocked, Zuno.", 12, UIKit.MUTED))
	mid_body.add_child(UIKit.label("Zuno: %s" % ("open" if GameState.zuno_unlocked() else "locked"), 13, UIKit.AMBER))


func show_system_menu() -> void:
	_open_mid("MENU")
	mid_body.add_child(UIKit.label("Level %d   XP %d / %d" % [GameState.level, GameState.xp, GameState.xp_needed()], 12, UIKit.MUTED))
	var save_btn := UIKit.wide_button("Manual Save", 30)
	save_btn.pressed.connect(_manual_save)
	mid_body.add_child(save_btn)
	var title_btn := UIKit.wide_button("Save & Title", 30)
	title_btn.pressed.connect(_to_title)
	mid_body.add_child(title_btn)


func show_trade(vendor_id: String) -> void:
	open_mode = "trade"
	_trade_vendor = vendor_id
	var vendor: Dictionary = GameData.VENDORS.get(vendor_id, {})
	overlay.visible = true
	_chrome_visible(false)
	mid_win.visible = false
	left_win.visible = true
	right_win.visible = true
	left_win.offset_right = 470
	right_win.offset_left = -456
	left_title.text = "TRADING"
	right_title.text = "INVENTORY"
	_clear(left_body)
	_clear(right_body)
	overlay_body = right_body
	overlay_title = right_title
	var ident := UIKit.hbox(8)
	left_body.add_child(ident)
	var npc: Dictionary = GameData.NPCS.get(vendor_id if vendor_id != "medtech" else "supplies", {})
	ident.add_child(UIKit.sprite_rect(str(npc.get("sprite", "scrap_tinkerer")), Vector2(64, 84)))
	var ident_text := UIKit.vbox(2)
	ident.add_child(ident_text)
	ident_text.add_child(UIKit.label(str(vendor.get("name", "Vendor")), 14, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false))
	ident_text.add_child(UIKit.label("Merchant", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false))
	ident_text.add_child(UIKit.label("%d CR" % _vendor_gold(vendor_id), 13, UIKit.COBALT, HORIZONTAL_ALIGNMENT_LEFT, false))
	vendor_places = _pack_stock(vendor.get("stock", []))
	left_body.add_child(_make_bag_grid(vendor_places, true))
	left_body.add_child(UIKit.label("Drag stock onto your pack to buy.", 11, UIKit.MUTED))
	GameState.ensure_placements()
	right_body.add_child(_paperdoll(true))
	right_body.add_child(_make_bag_grid(GameState.placements, false))
	right_body.add_child(_inv_footer())
	right_body.add_child(UIKit.label("Drag your items onto the vendor to sell.", 11, UIKit.MUTED))


func _vendor_gold(vendor_id: String) -> int:
	var vendor: Dictionary = GameData.VENDORS.get(vendor_id, {})
	var total := 240
	for item_id in vendor.get("stock", []):
		total += GameData.vendor_price(str(item_id), 0.0, false)
	return total


func _pack_stock(stock: Array) -> Array:
	var places: Array = []
	var occupied: Dictionary = {}
	for item_id in stock:
		var size: Vector2i = Stoneshard.footprint(str(item_id))
		var spot := Vector2i(-1, -1)
		for y in range(0, 7 - size.y):
			for x in range(0, 9 - size.x):
				var free := true
				for yy in size.y:
					for xx in size.x:
						if occupied.has(Vector2i(x + xx, y + yy)):
							free = false
				if free:
					spot = Vector2i(x, y)
					break
			if spot.x >= 0:
				break
		if spot.x < 0:
			continue
		for yy in size.y:
			for xx in size.x:
				occupied[Vector2i(spot.x + xx, spot.y + yy)] = true
		places.append({"id": str(item_id), "x": spot.x, "y": spot.y, "w": size.x, "h": size.y})
	return places


func open_trade(vendor_id: String) -> void:
	_trade_vendor = vendor_id
	show_trade(vendor_id)


func _unequip(slot: String) -> void:
	if str(GameState.equipment.get(slot, "")).is_empty():
		return
	status_text.emit(GameState.unequip_slot(slot))
	if open_mode == "inventory" or open_mode == "trade":
		if open_mode == "trade":
			show_trade(_trade_vendor)
		else:
			show_inventory()
	else:
		show_character()


func _manual_save() -> void:
	if SaveManager.save_game():
		status_text.emit("Campaign saved.")
	else:
		status_text.emit("Save failed.")


func _to_title() -> void:
	SaveManager.autosave()
	request_title.emit()
