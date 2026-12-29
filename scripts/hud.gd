class_name GameHUD
extends Control

signal request_save
signal request_title
signal status_text(text: String)
signal request_wait
signal request_rest
signal request_hotbar(index: int)
signal request_swap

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
var log_label: Label
var tooltip: PanelContainer
var tooltip_label: Label
var drag_item: String = ""
var ability_tab: String = "weapon"
var selected_tree: String = "arc_blades"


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


func _frame_box() -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load("res://assets/ui/panel_frame_9slice.png")
	box.texture_margin_left = 8
	box.texture_margin_right = 8
	box.texture_margin_top = 8
	box.texture_margin_bottom = 8
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box


func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _frame_box())
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	return panel


func _build() -> void:
	var bars := TextureRect.new()
	bars.texture = load("res://assets/ui/hud_bars_cluster.png")
	bars.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bars.stretch_mode = TextureRect.STRETCH_SCALE
	bars.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bars.offset_left = -210
	bars.offset_right = 210
	bars.offset_top = -118
	bars.offset_bottom = -78
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bars)

	hp_bar = ProgressBar.new()
	hp_bar.show_percentage = false
	hp_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hp_bar.offset_left = -196
	hp_bar.offset_right = -8
	hp_bar.offset_top = -108
	hp_bar.offset_bottom = -96
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp_bar)
	mana_bar = ProgressBar.new()
	mana_bar.show_percentage = false
	mana_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	mana_bar.offset_left = 8
	mana_bar.offset_right = 196
	mana_bar.offset_top = -108
	mana_bar.offset_bottom = -96
	mana_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mana_bar)
	hp_label = UIKit.label("HP", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false)
	hp_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hp_label.offset_left = -196
	hp_label.offset_right = -8
	hp_label.offset_top = -96
	hp_label.offset_bottom = -80
	hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp_label)
	mana_label = UIKit.label("EN", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, false)
	mana_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	mana_label.offset_left = 8
	mana_label.offset_right = 196
	mana_label.offset_top = -96
	mana_label.offset_bottom = -80
	mana_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mana_label)

	status_row = UIKit.hbox(3)
	status_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	status_row.offset_left = -120
	status_row.offset_right = 120
	status_row.offset_top = -142
	status_row.offset_bottom = -118
	status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status_row)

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

	var belt := UIKit.hbox(3)
	belt.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	belt.offset_left = 8
	belt.offset_top = -196
	belt.offset_right = 180
	belt.offset_bottom = -156
	belt.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(belt)
	for i in 4:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(36, 36)
		btn.pressed.connect(_belt_pressed.bind(i))
		belt.add_child(btn)
		belt_buttons.append(btn)

	var dock := UIKit.hbox(3)
	dock.mouse_filter = Control.MOUSE_FILTER_STOP
	dock.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dock.offset_left = -430
	dock.offset_top = -168
	dock.offset_right = -8
	dock.offset_bottom = -140
	add_child(dock)
	_dock_btn(dock, "Char", show_character)
	_dock_btn(dock, "Inv", show_inventory)
	_dock_btn(dock, "Abil", show_abilities)
	_dock_btn(dock, "Body", show_injury)
	_dock_btn(dock, "Quest", show_quests)
	_dock_btn(dock, "Map", show_map)
	_dock_btn(dock, "Rest", func() -> void: request_rest.emit())
	_dock_btn(dock, "Menu", show_system_menu)

	var log_panel := _panel()
	log_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	log_panel.offset_left = 8
	log_panel.offset_top = -168
	log_panel.offset_right = 280
	log_panel.offset_bottom = -58
	log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(log_panel)
	log_label = UIKit.label("", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_panel.add_child(log_label)

	tooltip = _panel()
	tooltip.visible = false
	tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip.z_index = 30
	add_child(tooltip)
	tooltip_label = UIKit.label("", 12, UIKit.TEXT)
	tooltip_label.custom_minimum_size = Vector2(220, 0)
	tooltip.add_child(tooltip_label)

	overlay = Control.new()
	UIKit.full_rect(overlay)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.45)
	overlay.add_child(dim)
	overlay_card = _panel()
	overlay_card.set_anchors_preset(Control.PRESET_CENTER)
	overlay_card.offset_left = -430
	overlay_card.offset_right = 430
	overlay_card.offset_top = -280
	overlay_card.offset_bottom = 230
	overlay.add_child(overlay_card)
	var card_v := UIKit.vbox(4)
	overlay_card.add_child(card_v)
	overlay_title = UIKit.label("Panel", 15, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	card_v.add_child(overlay_title)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 430)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_v.add_child(scroll)
	overlay_body = UIKit.vbox(4)
	overlay_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(overlay_body)
	var close_btn := UIKit.wide_button("Close", 26)
	close_btn.pressed.connect(hide_overlay)
	card_v.add_child(close_btn)


func _dock_btn(dock: HBoxContainer, text: String, cb: Callable) -> void:
	var btn := UIKit.button(text, 26)
	btn.custom_minimum_size = Vector2(46, 26)
	btn.pressed.connect(cb)
	dock.add_child(btn)


func hide_overlay() -> void:
	overlay.visible = false
	tooltip.visible = false


func _open_window(title: String) -> void:
	overlay.visible = true
	overlay_title.text = title
	tooltip.visible = false
	_clear_body()


func _clear_body() -> void:
	for child in overlay_body.get_children():
		child.queue_free()


func _on_message(_text: String) -> void:
	_refresh_log()


func _refresh_log() -> void:
	var lines: Array = GameState.log_lines
	var start := maxi(0, lines.size() - 6)
	var shown: PackedStringArray = []
	for i in range(start, lines.size()):
		shown.append(str(lines[i]))
	log_label.text = "\n".join(shown)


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
			drag_item = ""
			refresh()


func _belt_pressed(index: int) -> void:
	var item_id := str(GameState.belt[index]) if index < GameState.belt.size() else ""
	if item_id.is_empty():
		return
	status_text.emit(GameState.use_consumable(item_id))
	refresh()


func _show_tip(text: String) -> void:
	tooltip_label.text = text
	tooltip.visible = true
	tooltip.position = get_local_mouse_position() + Vector2(16, 16)


func _show_ability_tip(ability_id: String) -> void:
	var data: Dictionary = Stoneshard.ability(ability_id)
	var cost: int = GameState.energy_cost(int(data.get("energy", 0)))
	var backfire: float = float(GameState.derived_stats().get("backfire", 0.0)) if bool(data.get("magic", false)) else 0.0
	_show_tip("%s\n%s\nEnergy %d   Cooldown %d   Range %d\nBackfire %.1f%%\n%s" % [
		str(data.get("name", ability_id)),
		str(data.get("kind", "")).capitalize(),
		cost,
		GameState.cooldown_turns(int(data.get("cooldown", 0))),
		int(data.get("range", 0)),
		float(backfire),
		str(data.get("desc", "")),
	])


func _item_tip(item_id: String) -> String:
	var data: Dictionary = GameData.item(item_id)
	var rarity := "Common"
	var price := int(data.get("price", 0))
	if price >= 200:
		rarity = "Rare"
	elif price >= 80:
		rarity = "Uncommon"
	var size: Vector2i = Stoneshard.footprint(item_id)
	return "%s\n%s\nDMG %s   DEF %s\nDurability 100/100\nWeight %s   Size %dx%d\nValue %d CR\n%s" % [
		GameData.item_name(item_id), rarity,
		str(data.get("damage", 0)), str(data.get("defense", 0)),
		str(data.get("weight", "light")), size.x, size.y, price,
		str(data.get("desc", "")),
	]


func show_character() -> void:
	_open_window("CHARACTER")
	var row := UIKit.hbox(10)
	overlay_body.add_child(row)
	var doll := UIKit.vbox(3)
	row.add_child(doll)
	doll.add_child(_slot_button("head"))
	var mid := UIKit.hbox(4)
	doll.add_child(mid)
	mid.add_child(_slot_button("amulet"))
	mid.add_child(UIKit.sprite_rect(GameState.player_sprite, Vector2(90, 130)))
	mid.add_child(_slot_button("backpack"))
	var hands := UIKit.hbox(4)
	doll.add_child(hands)
	hands.add_child(_slot_button("main_hand"))
	hands.add_child(_slot_button("chest"))
	hands.add_child(_slot_button("off_hand"))
	var low := UIKit.hbox(4)
	doll.add_child(low)
	low.add_child(_slot_button("hands"))
	low.add_child(_slot_button("belt"))
	low.add_child(_slot_button("boots"))
	var rings := UIKit.hbox(4)
	doll.add_child(rings)
	rings.add_child(_slot_button("ring1"))
	rings.add_child(_slot_button("ring2"))

	var stats := UIKit.vbox(2)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(stats)
	stats.add_child(UIKit.label("%s   Level %d   XP %d / %d" % [GameState.spacer_name, GameState.level, GameState.xp, GameState.xp_needed()], 13, UIKit.AMBER))
	stats.add_child(UIKit.label("Stat Points %d    Ability Points %d" % [GameState.stat_points, GameState.ability_points], 12, UIKit.COBALT))
	for attr in Stoneshard.ATTRIBUTES:
		var line := UIKit.hbox(4)
		var lab := UIKit.label("%s  %d" % [Stoneshard.ATTR_LABELS[attr], int(GameState.attributes.get(attr, 10))], 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false)
		lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(lab)
		var plus := UIKit.button("+", 22)
		plus.custom_minimum_size = Vector2(24, 22)
		plus.disabled = GameState.stat_points <= 0 or int(GameState.attributes.get(attr, 10)) >= 30
		plus.pressed.connect(_spend.bind(str(attr)))
		line.add_child(plus)
		stats.add_child(line)
	var derived: Dictionary = GameState.derived_stats()
	stats.add_child(UIKit.label("COMBAT", 12, UIKit.AMBER))
	stats.add_child(UIKit.label("Weapon Damage %.0f%%   Accuracy %.0f%%   Crit %.0f%%   Fumble %.0f%%" % [
		derived.weapon_damage, derived.accuracy, derived.crit_chance, derived.fumble
	], 11, UIKit.TEXT))
	stats.add_child(UIKit.label("Armor Pen %.0f%%   Cooldown %.0f%%   Energy Cost %.0f%%" % [
		derived.armor_pen, derived.cooldown_duration, derived.energy_cost
	], 11, UIKit.TEXT))
	stats.add_child(UIKit.label("SURVIVAL", 12, UIKit.AMBER))
	stats.add_child(UIKit.label("Health %.0f   Energy %.0f   Protection %.0f   Dodge %.0f%%" % [
		GameState.max_hp(), GameState.max_mana(), derived.protection, derived.dodge
	], 11, UIKit.TEXT))
	stats.add_child(UIKit.label("Block %.0f%%   Block Power %.0f   Energy Rest. %.0f%%   Vision %d" % [
		derived.block_chance, derived.block_power, derived.energy_restoration, int(derived.vision)
	], 11, UIKit.TEXT))
	stats.add_child(UIKit.label("MAGIC", 12, UIKit.AMBER))
	stats.add_child(UIKit.label("Magic Power %.0f%%   Electromantic %.0f%%   Backfire %.1f%%   Miracle %.0f%%" % [
		derived.magic_power, derived.electromantic_power, derived.backfire, derived.miracle
	], 11, UIKit.TEXT))
	stats.add_child(UIKit.label("RESIST", 12, UIKit.AMBER))
	stats.add_child(UIKit.label("Move %.0f%%   Control %.0f%%   Bodypart %.0f%%   Armor Dmg %.0f%%" % [
		derived.move_resistance, derived.control_resistance, derived.bodypart_damage, derived.armor_damage
	], 11, UIKit.TEXT))


func _slot_button(slot: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(64, 48)
	var item_id := str(GameState.equipment.get(slot, ""))
	btn.text = slot.replace("_", " ")
	if not item_id.is_empty():
		var tex: Texture2D = load(GameData.item_icon_path(item_id))
		if tex:
			btn.icon = tex
			btn.expand_icon = true
			btn.text = ""
		btn.tooltip_text = _item_tip(item_id)
		btn.pressed.connect(_unequip.bind(slot))
	return btn


func _spend(attr: String) -> void:
	status_text.emit(GameState.spend_stat(attr))
	show_character()


func show_inventory() -> void:
	_open_window("INVENTORY")
	GameState.rebuild_placements()
	var row := UIKit.hbox(8)
	overlay_body.add_child(row)
	var grid := GridContainer.new()
	grid.columns = Stoneshard.GRID_W
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	row.add_child(grid)
	var occupied: Dictionary = {}
	for place in GameState.placements:
		var item_id := str(place.get("id", ""))
		var px := int(place.get("x", 0))
		var py := int(place.get("y", 0))
		for yy in int(place.get("h", 1)):
			for xx in int(place.get("w", 1)):
				occupied[Vector2i(px + xx, py + yy)] = item_id
	for y in Stoneshard.GRID_H:
		for x in Stoneshard.GRID_W:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(40, 40)
			var item_id := str(occupied.get(Vector2i(x, y), ""))
			if not item_id.is_empty():
				var tex: Texture2D = load(GameData.item_icon_path(item_id))
				if tex:
					btn.icon = tex
					btn.expand_icon = true
				btn.mouse_entered.connect(func() -> void: _show_tip(_item_tip(item_id)))
				btn.gui_input.connect(_item_input.bind(item_id))
			grid.add_child(btn)
	var side := UIKit.vbox(3)
	row.add_child(side)
	side.add_child(UIKit.sprite_rect(GameState.player_sprite, Vector2(80, 110)))
	side.add_child(UIKit.label("%d CR" % GameState.credits, 13, UIKit.AMBER))
	side.add_child(UIKit.label("Weight %.1f / %.1f" % [GameState.carry_weight(), GameState.carry_capacity()], 12, UIKit.COBALT))
	side.add_child(UIKit.label("Right-click an item to equip, use, or read a slate. Hover for the tooltip.", 11, UIKit.MUTED))


func _item_input(item_id: String, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_item_action(item_id)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			drag_item = item_id
			_show_tip(_item_tip(item_id))


func _item_action(item_id: String) -> void:
	var data: Dictionary = GameData.item(item_id)
	var slot := str(data.get("slot", ""))
	if slot == "slate":
		status_text.emit(GameState.read_slate(item_id))
	elif slot == "consumable":
		status_text.emit(GameState.use_consumable(item_id))
		_assign_belt(item_id)
	elif not str(data.get("equip", "")).is_empty():
		status_text.emit(GameState.equip_item(item_id))
	show_inventory()


func _assign_belt(item_id: String) -> void:
	if GameState.belt.has(item_id):
		return
	for i in GameState.belt.size():
		if str(GameState.belt[i]).is_empty():
			GameState.belt[i] = item_id
			return


func show_abilities() -> void:
	_open_window("ABILITIES    %d points" % GameState.ability_points)
	if not GameState.unlocked_trees.has(selected_tree):
		for tree_id in GameState.unlocked_trees:
			selected_tree = str(tree_id)
			ability_tab = str(Stoneshard.tree(selected_tree).get("category", "weapon"))
			break
	var tabs := UIKit.hbox(4)
	overlay_body.add_child(tabs)
	for category in ["weapon", "utility", "magic"]:
		var btn := UIKit.button(category.capitalize(), 24)
		btn.pressed.connect(_ability_category.bind(category))
		tabs.add_child(btn)
	var trees := GridContainer.new()
	trees.columns = 4
	overlay_body.add_child(trees)
	for tree_id in Stoneshard.TREE_ORDER.get(ability_tab, []):
		var tree: Dictionary = Stoneshard.tree(str(tree_id))
		var btn := UIKit.button(str(tree.get("name", tree_id)), 22)
		btn.pressed.connect(_select_tree.bind(str(tree_id)))
		trees.add_child(btn)
	var unlocked: bool = GameState.unlocked_trees.has(selected_tree)
	overlay_body.add_child(UIKit.label("%s  ·  %s" % [
		str(Stoneshard.tree(selected_tree).get("name", selected_tree)),
		"unlocked" if unlocked else "locked — read its data slate",
	], 12, UIKit.COBALT if unlocked else UIKit.MUTED))
	var ids: Array = Stoneshard.tree_abilities(selected_tree)
	for tier in [1, 2, 3]:
		var line := UIKit.hbox(8)
		overlay_body.add_child(line)
		for ability_id in ids:
			var data: Dictionary = Stoneshard.ability(str(ability_id))
			if int(data.get("tier", 1)) != tier:
				continue
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(54, 54)
			var tex: Texture2D = load(GameData.ability_icon_path(str(ability_id)))
			if tex:
				btn.icon = tex
				btn.expand_icon = true
			var learned: bool = GameState.learned_abilities.has(str(ability_id))
			btn.modulate = data.get("tint", Color.WHITE) if learned else Color(0.35, 0.35, 0.35)
			btn.mouse_entered.connect(_show_ability_tip.bind(str(ability_id)))
			btn.pressed.connect(_learn_or_drag.bind(str(ability_id)))
			line.add_child(btn)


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
	if GameState.learned_abilities.has(ability_id):
		drag_item = ability_id
		status_text.emit("Drag %s onto the hotbar." % str(Stoneshard.ability(ability_id).get("name", ability_id)))
		return
	status_text.emit(GameState.learn_ability(ability_id))
	show_abilities()


func show_injury() -> void:
	_open_window("HEALTH")
	var row := UIKit.hbox(10)
	overlay_body.add_child(row)
	var worst := 100.0
	for part in GameData.BODY_PARTS:
		worst = minf(worst, GameState.part_integrity(part))
	var state := 0
	if worst < 75.0:
		state = 1
	if worst < 50.0:
		state = 2
	if worst < 25.0:
		state = 3
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/ui/body_injury_doll_states.png")
	atlas.region = Rect2(state * 256, 0, 256, 384)
	var doll := TextureRect.new()
	doll.texture = atlas
	doll.custom_minimum_size = Vector2(140, 210)
	doll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(doll)
	var col := UIKit.vbox(2)
	row.add_child(col)
	for part in GameData.BODY_PARTS:
		var btn := UIKit.wide_button("%s  %.0f%%%s" % [
			part.replace("_", " "),
			GameState.part_integrity(part),
			"  bleed" if int(GameState.bleeding.get(part, 0)) > 0 else "",
		], 22)
		btn.pressed.connect(_select_part.bind(part))
		col.add_child(btn)
	col.add_child(UIKit.label("Pain %.0f   Intoxication %.0f" % [GameState.pain, GameState.intoxication], 12, UIKit.TEXT))
	col.add_child(UIKit.label("Morale %.0f   Sanity %.0f" % [GameState.morale, GameState.sanity], 12, UIKit.TEXT))
	col.add_child(UIKit.label("Hunger %.0f   Thirst %.0f   Fatigue %.0f" % [GameState.hunger, GameState.thirst, GameState.fatigue], 12, UIKit.TEXT))
	var treats := UIKit.hbox(4)
	col.add_child(treats)
	for pair in [["Bandage", "bandage"], ["Splint", "splint"], ["Stim", "med_stim"], ["Pain", "painkillers"]]:
		var btn := UIKit.button(str(pair[0]), 22)
		btn.pressed.connect(_treat.bind(str(pair[1])))
		treats.add_child(btn)


func _select_part(part: String) -> void:
	GameState.selected_part = part
	show_injury()


func _treat(item_id: String) -> void:
	status_text.emit(GameState.treat_part(item_id, GameState.selected_part))
	show_injury()


func show_skills() -> void:
	show_abilities()


func show_quests() -> void:
	overlay.visible = true
	overlay_title.text = "Rise of Grelok"
	_clear_body()
	var step: Dictionary = GameData.QUEST_STEPS[clampi(GameState.quest_step, 0, GameData.QUEST_STEPS.size() - 1)]
	overlay_body.add_child(UIKit.label(str(step.get("title", "")), 14, UIKit.COBALT))
	overlay_body.add_child(UIKit.label(str(step.get("detail", "")), 13, UIKit.TEXT))
	overlay_body.add_child(UIKit.label("Raiders %d/2   Cores %d/3   Relay %s   Grelok %s" % [
		GameState.raider_packs_cleared, GameState.cores_salvaged,
		"cleared" if GameState.sentinels_cleared else "held",
		"defeated" if GameState.grelok_defeated else "at large",
	], 12, UIKit.MUTED))


func show_map() -> void:
	overlay.visible = true
	overlay_title.text = "Zone Map"
	_clear_body()
	overlay_body.add_child(UIKit.label(str(GameData.ZONE_TITLES.get(GameState.world_zone, GameState.world_zone)), 14, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Station wings: Plaza, Trade, Hangar, Housing, Medbay / Cantina. Shuttle ramps reach the Arid Frontier and, once unlocked, Zuno.", 12, UIKit.MUTED))
	overlay_body.add_child(UIKit.label("Zuno: %s" % ("open" if GameState.zuno_unlocked() else "locked"), 13, UIKit.AMBER))


func show_system_menu() -> void:
	overlay.visible = true
	overlay_title.text = "Menu"
	_clear_body()
	overlay_body.add_child(UIKit.label("Level %d   XP %d / %d" % [GameState.level, GameState.xp, GameState.xp_needed()], 12, UIKit.MUTED))
	var save_btn := UIKit.wide_button("Manual Save", 30)
	save_btn.pressed.connect(_manual_save)
	overlay_body.add_child(save_btn)
	var title_btn := UIKit.wide_button("Save & Title", 30)
	title_btn.pressed.connect(_to_title)
	overlay_body.add_child(title_btn)


func show_trade(vendor_id: String) -> void:
	var vendor: Dictionary = GameData.VENDORS.get(vendor_id, {})
	_open_window(str(vendor.get("name", "Trade")))
	var row := UIKit.hbox(10)
	overlay_body.add_child(row)
	var left := UIKit.vbox(3)
	row.add_child(left)
	left.add_child(UIKit.label("VENDOR", 12, UIKit.AMBER))
	for item_id in vendor.get("stock", []):
		left.add_child(_trade_row(str(item_id), true))
	var right := UIKit.vbox(3)
	row.add_child(right)
	right.add_child(UIKit.label("YOUR PACK    %d CR" % GameState.credits, 12, UIKit.AMBER))
	for entry in GameState.inventory:
		right.add_child(_trade_row(str(entry.get("id", "")), false))


func _trade_row(item_id: String, buying: bool) -> Control:
	var row := UIKit.hbox(4)
	row.add_child(UIKit.icon_rect(GameData.item_icon_path(item_id), Vector2(28, 28)))
	var price := GameData.vendor_price(item_id, 0.0, buying)
	var lab := UIKit.label("%s   %d CR" % [GameData.item_name(item_id), price], 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lab.mouse_entered.connect(func() -> void: _show_tip("%s\nPrice %d CR" % [_item_tip(item_id), price]))
	row.add_child(lab)
	var btn := UIKit.button("Buy" if buying else "Sell", 22)
	btn.pressed.connect(_trade_act.bind(item_id, buying))
	row.add_child(btn)
	return row


func _trade_act(item_id: String, buying: bool) -> void:
	if buying:
		status_text.emit(GameState.buy_item(item_id))
	else:
		status_text.emit(GameState.sell_item(item_id))
	show_trade(_vendor_for_open())


var _trade_vendor: String = "weapons"


func _vendor_for_open() -> String:
	return _trade_vendor


func open_trade(vendor_id: String) -> void:
	_trade_vendor = vendor_id
	show_trade(vendor_id)


func _unequip(slot: String) -> void:
	status_text.emit(GameState.unequip_slot(slot))
	show_character()


func _manual_save() -> void:
	if SaveManager.save_game():
		status_text.emit("Campaign saved.")
	else:
		status_text.emit("Save failed.")


func _to_title() -> void:
	SaveManager.autosave()
	request_title.emit()
