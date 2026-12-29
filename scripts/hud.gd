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
var credit_label: Label
var overlay: Control
var overlay_body: VBoxContainer
var overlay_title: Label
var overlay_card: PanelContainer
var hotbar_buttons: Array = []
var loadout_label: Label
var body_buttons: Dictionary = {}
var injury_doll: TextureRect
var status_row: HBoxContainer
var treat_row: HBoxContainer
var tooltip: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	_build()
	GameState.changed.connect(refresh)
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_inventory"):
		show_inventory()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("open_skills"):
		show_skills()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("open_menu"):
		if overlay.visible:
			hide_overlay()
		else:
			show_system_menu()
		get_viewport().set_input_as_handled()


func _build() -> void:
	var vitals := UIKit.panel()
	vitals.mouse_filter = Control.MOUSE_FILTER_STOP
	vitals.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	vitals.offset_left = 6
	vitals.offset_top = -196
	vitals.offset_right = 268
	vitals.offset_bottom = -6
	add_child(vitals)
	var vitals_h := UIKit.hbox(6)
	vitals.add_child(vitals_h)
	var body_col := UIKit.vbox(2)
	vitals_h.add_child(body_col)
	var doll_wrap := Control.new()
	doll_wrap.custom_minimum_size = Vector2(72, 108)
	body_col.add_child(doll_wrap)
	var frame := TextureRect.new()
	frame.texture = load("res://assets/ui/body_injury_frame.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doll_wrap.add_child(frame)
	injury_doll = TextureRect.new()
	injury_doll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	injury_doll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	injury_doll.position = Vector2(10, 12)
	injury_doll.size = Vector2(52, 84)
	injury_doll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doll_wrap.add_child(injury_doll)
	_doll_hit(doll_wrap, "head", Rect2(22, 12, 28, 18))
	_doll_hit(doll_wrap, "torso", Rect2(20, 32, 32, 24))
	_doll_hit(doll_wrap, "left_arm", Rect2(6, 32, 16, 28))
	_doll_hit(doll_wrap, "right_arm", Rect2(50, 32, 16, 28))
	_doll_hit(doll_wrap, "left_leg", Rect2(16, 58, 18, 36))
	_doll_hit(doll_wrap, "right_leg", Rect2(38, 58, 18, 36))
	var vitals_v := UIKit.vbox(2)
	vitals_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vitals_h.add_child(vitals_v)
	credit_label = UIKit.label("Spacer", 11, UIKit.AMBER, HORIZONTAL_ALIGNMENT_LEFT, false)
	vitals_v.add_child(credit_label)
	hp_label = UIKit.label("HP", 11, UIKit.HP, HORIZONTAL_ALIGNMENT_LEFT, false)
	mana_label = UIKit.label("EN", 11, UIKit.MANA, HORIZONTAL_ALIGNMENT_LEFT, false)
	hp_bar = UIKit.bar(UIKit.HP, 8)
	mana_bar = UIKit.bar(UIKit.MANA, 8)
	vitals_v.add_child(hp_label)
	vitals_v.add_child(hp_bar)
	vitals_v.add_child(mana_label)
	vitals_v.add_child(mana_bar)
	status_row = UIKit.hbox(2)
	vitals_v.add_child(status_row)
	treat_row = UIKit.hbox(2)
	vitals_v.add_child(treat_row)
	_treat_btn("Bandage", "bandage")
	_treat_btn("Splint", "splint")
	_treat_btn("Stim", "med_stim")
	_treat_btn("Pain", "painkillers")

	var hot := UIKit.panel()
	hot.mouse_filter = Control.MOUSE_FILTER_STOP
	hot.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hot.offset_left = -248
	hot.offset_right = 208
	hot.offset_top = -58
	hot.offset_bottom = -6
	add_child(hot)
	var hot_h := UIKit.hbox(3)
	hot.add_child(hot_h)
	var swap := UIKit.button("I/II", 44)
	swap.custom_minimum_size = Vector2(40, 44)
	swap.pressed.connect(func() -> void: request_swap.emit())
	hot_h.add_child(swap)
	loadout_label = UIKit.label("I", 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER, false)
	loadout_label.custom_minimum_size = Vector2(16, 0)
	hot_h.add_child(loadout_label)
	for i in 9:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(40, 40)
		btn.focus_mode = Control.FOCUS_ALL
		btn.pressed.connect(_hotbar_pressed.bind(i))
		btn.mouse_entered.connect(_hotbar_hover.bind(i))
		hot_h.add_child(btn)
		hotbar_buttons.append(btn)

	var dock := UIKit.hbox(3)
	dock.mouse_filter = Control.MOUSE_FILTER_STOP
	dock.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dock.offset_left = -392
	dock.offset_top = -42
	dock.offset_right = -12
	dock.offset_bottom = -8
	add_child(dock)
	_dock_btn(dock, "Inv", show_inventory)
	_dock_btn(dock, "Skills", show_skills)
	_dock_btn(dock, "Quests", show_quests)
	_dock_btn(dock, "Map", show_map)
	_dock_btn(dock, "Rest", func() -> void: request_rest.emit())
	_dock_btn(dock, "Wait", func() -> void: request_wait.emit())
	_dock_btn(dock, "Menu", show_system_menu)

	tooltip = UIKit.label("", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	tooltip.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	tooltip.offset_left = -220
	tooltip.offset_right = 220
	tooltip.offset_top = -84
	tooltip.offset_bottom = -64
	tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tooltip)

	overlay = Control.new()
	UIKit.full_rect(overlay)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.55)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	overlay.add_child(center)
	overlay_card = UIKit.panel()
	overlay_card.custom_minimum_size = Vector2(620, 0)
	center.add_child(overlay_card)
	var card_v := UIKit.vbox(4)
	card_v.custom_minimum_size = Vector2(600, 0)
	overlay_card.add_child(card_v)
	overlay_title = UIKit.label("Panel", 16, UIKit.AMBER)
	card_v.add_child(overlay_title)
	overlay_body = UIKit.vbox(4)
	card_v.add_child(overlay_body)
	var close_btn := UIKit.wide_button("Close", 28)
	close_btn.pressed.connect(hide_overlay)
	card_v.add_child(close_btn)


func _doll_hit(parent: Control, part: String, rect: Rect2) -> void:
	var btn := Button.new()
	btn.flat = true
	btn.position = rect.position
	btn.size = rect.size
	btn.custom_minimum_size = rect.size
	btn.pressed.connect(_select_part.bind(part))
	parent.add_child(btn)
	body_buttons[part] = btn


func _treat_btn(label: String, item_id: String) -> void:
	var btn := UIKit.button(label, 20)
	btn.custom_minimum_size = Vector2(40, 20)
	btn.pressed.connect(_treat.bind(item_id))
	treat_row.add_child(btn)


func _refresh_status_icons() -> void:
	if status_row == null:
		return
	for child in status_row.get_children():
		child.queue_free()
	var frames: SpriteFrames = load("res://assets/spriteframes/status_effect_icons.tres")
	var active: Array[String] = []
	if GameState.is_bleeding():
		active.append("bleeding")
	if GameState.daze > 0:
		active.append("dazed")
	if GameState.shock > 0:
		active.append("shocked")
	if GameState.pain > 0.0:
		active.append("pain")
	if GameState.cloak_turns > 0:
		active.append("shadow_cloak")
	if GameState.shield_turns > 0:
		active.append("shield_ward")
	for buff in GameState.buffs:
		var buff_id := str(buff.get("id", ""))
		if buff_id == "lounge_rest":
			active.append("cantina_calm")
		elif buff_id == "apartment_rest":
			active.append("rested_quarters")
	for effect in active:
		if frames == null or not frames.has_animation(effect):
			continue
		var icon := TextureRect.new()
		icon.texture = frames.get_frame_texture(effect, 0)
		icon.custom_minimum_size = Vector2(18, 18)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		status_row.add_child(icon)


func _refresh_injury_doll() -> void:
	if injury_doll == null:
		return
	var worst := 100.0
	var bleeding := false
	for part in GameData.BODY_PARTS:
		worst = minf(worst, GameState.part_integrity(part))
		if int(GameState.bleeding.get(part, 0)) > 0:
			bleeding = true
	var state := 0
	if worst <= 70.0:
		state = 1
	if worst <= 40.0 or bleeding:
		state = 2
	if worst <= 20.0:
		state = 3
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/ui/body_injury_doll_states.png")
	atlas.region = Rect2(state * 256, 0, 256, 384)
	injury_doll.texture = atlas


func _select_part(part: String) -> void:
	GameState.selected_part = part
	refresh()
	status_text.emit("Selected %s  %.0f%%" % [part.replace("_", " "), GameState.part_integrity(part)])


func _treat(item_id: String) -> void:
	status_text.emit(GameState.treat_part(item_id, GameState.selected_part))
	refresh()


func _hotbar_pressed(index: int) -> void:
	request_hotbar.emit(index)


func _hotbar_hover(index: int) -> void:
	if index >= GameState.hotbar.size():
		return
	var ability_id := str(GameState.hotbar[index])
	if ability_id.is_empty():
		tooltip.text = ""
		return
	var data: Dictionary = GameData.ABILITIES.get(ability_id, {})
	tooltip.text = "%s  ·  %d EN  ·  CD %d  ·  %s" % [
		str(data.get("name", ability_id)),
		GameState.energy_cost(int(data.get("cost", 0))),
		GameState.cooldown_of(ability_id),
		str(data.get("desc", "")),
	]


func _dock_btn(dock: HBoxContainer, text: String, cb: Callable) -> void:
	var btn := UIKit.button(text, 28)
	btn.custom_minimum_size = Vector2(50, 28)
	btn.pressed.connect(cb)
	dock.add_child(btn)


func refresh() -> void:
	GameState.recalc_vitals(false)
	hp_bar.max_value = GameState.max_hp()
	mana_bar.max_value = GameState.max_mana()
	hp_bar.value = GameState.hp
	mana_bar.value = GameState.mana
	hp_label.text = "HP %.0f/%.0f" % [GameState.hp, GameState.max_hp()]
	mana_label.text = "EN %.0f/%.0f" % [GameState.mana, GameState.max_mana()]
	credit_label.text = "%s  %d CR" % [GameState.spacer_name, GameState.credits]
	loadout_label.text = "II" if GameState.active_loadout == 1 else "I"
	_refresh_injury_doll()
	_refresh_status_icons()
	for part in body_buttons.keys():
		var btn: Button = body_buttons[part]
		btn.modulate = Color(1, 1, 1, 0.18) if GameState.selected_part == part else Color(1, 1, 1, 0.02)
	for i in hotbar_buttons.size():
		var btn: Button = hotbar_buttons[i]
		var ability_id := ""
		if i < GameState.hotbar.size():
			ability_id = str(GameState.hotbar[i])
		btn.icon = null
		btn.text = str(i + 1)
		if ability_id.is_empty():
			continue
		var tex: Texture2D = load(GameData.ability_icon_path(ability_id))
		if tex:
			btn.icon = tex
			btn.expand_icon = true
			btn.text = str(i + 1)
		var cd := GameState.cooldown_of(ability_id)
		btn.modulate = Color(0.55, 0.55, 0.55) if cd > 0 else Color.WHITE
		if cd > 0:
			btn.text = str(cd)


func hide_overlay() -> void:
	overlay.visible = false


func _clear_body() -> void:
	for child in overlay_body.get_children():
		child.queue_free()


func show_inventory() -> void:
	overlay.visible = true
	overlay_title.text = "Character  ·  Loadout %s" % ("II" if GameState.active_loadout == 1 else "I")
	_clear_body()
	overlay_body.add_child(UIKit.label("Paperdoll  ·  click a slot to unequip. Pack icons equip, use, or sell.", 12, UIKit.MUTED))
	var doll := GridContainer.new()
	doll.columns = 7
	doll.add_theme_constant_override("h_separation", 4)
	doll.add_theme_constant_override("v_separation", 4)
	overlay_body.add_child(doll)
	for slot in ["head", "chest", "hands", "boots", "main_hand", "off_hand", "backpack"]:
		doll.add_child(_slot_card(slot))
	overlay_body.add_child(UIKit.label("Mana regen / turn: %.1f%s" % [GameState.mana_regen(), "  ·  heavy armor penalty" if GameState.armor_weight() == "heavy" else ""], 12, UIKit.MUTED))
	overlay_body.add_child(UIKit.label("Pack", 13, UIKit.COBALT))
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	overlay_body.add_child(grid)
	for entry in GameState.inventory:
		grid.add_child(_item_card(str(entry.get("id", "")), int(entry.get("qty", 1))))
	UIKit.focus_first(overlay)


func _slot_card(slot: String) -> Control:
	var item_id := str(GameState.equipment.get(slot, ""))
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(80, 56)
	btn.text = slot.replace("_", " ").capitalize()
	if not item_id.is_empty():
		btn.text = "%s\n%s" % [slot.replace("_", " "), GameData.item_name(item_id)]
		var tex: Texture2D = load(GameData.item_icon_path(item_id))
		if tex:
			btn.icon = tex
			btn.expand_icon = true
		btn.pressed.connect(_unequip.bind(slot))
	return btn


func _item_card(item_id: String, qty: int) -> Control:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(68, 68)
	btn.tooltip_text = "%s x%d\n%s" % [GameData.item_name(item_id), qty, str(GameData.item(item_id).get("desc", ""))]
	var tex: Texture2D = load(GameData.item_icon_path(item_id))
	if tex:
		btn.icon = tex
		btn.expand_icon = true
	btn.text = "x%d" % qty
	var slot := str(GameData.item(item_id).get("slot", ""))
	if slot == "weapon" or slot == "armor":
		btn.pressed.connect(_equip.bind(item_id))
	elif slot == "consumable":
		btn.pressed.connect(_use.bind(item_id))
	return btn


func show_skills() -> void:
	overlay.visible = true
	overlay_title.text = "Skills  %.1f / 700.0" % GameState.total_skills()
	_clear_body()
	overlay_body.add_child(UIKit.label("Gains slow after 50.0. The last 10 points to 100.0 are a long grind.", 12, UIKit.MUTED))
	for skill in GameData.SKILLS:
		var value := GameState.skill_value(skill)
		var row := UIKit.vbox(1)
		row.add_child(UIKit.label("%s   %.1f / 100.0" % [skill, value], 13, UIKit.TEXT))
		var bar := UIKit.bar(UIKit.COBALT, 7)
		bar.max_value = 100
		bar.value = value
		row.add_child(bar)
		overlay_body.add_child(row)
	UIKit.focus_first(overlay)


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
	UIKit.focus_first(overlay)


func show_map() -> void:
	overlay.visible = true
	overlay_title.text = "Zone Map"
	_clear_body()
	overlay_body.add_child(UIKit.label(str(GameData.ZONE_TITLES.get(GameState.world_zone, GameState.world_zone)), 14, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Station wings: Plaza, Trade, Hangar, Housing, Medbay / Cantina / Arena. Shuttle ramps reach the Arid Frontier and, once unlocked, Zuno.", 12, UIKit.MUTED))
	overlay_body.add_child(UIKit.label("Zuno: %s" % ("open" if GameState.zuno_unlocked() else "locked"), 13, UIKit.AMBER))
	UIKit.focus_first(overlay)


func show_system_menu() -> void:
	overlay.visible = true
	overlay_title.text = "Menu"
	_clear_body()
	overlay_body.add_child(UIKit.label(GameState.buff_summary(), 12, UIKit.MUTED))
	var save_btn := UIKit.wide_button("Manual Save", 30)
	save_btn.pressed.connect(_manual_save)
	overlay_body.add_child(save_btn)
	var title_btn := UIKit.wide_button("Save & Title", 30)
	title_btn.pressed.connect(_to_title)
	overlay_body.add_child(title_btn)
	UIKit.focus_first(overlay)


func _equip(item_id: String) -> void:
	status_text.emit(GameState.equip_item(item_id))
	show_inventory()


func _unequip(slot: String) -> void:
	status_text.emit(GameState.unequip_slot(slot))
	show_inventory()


func _use(item_id: String) -> void:
	status_text.emit(GameState.use_consumable(item_id))
	show_inventory()


func _manual_save() -> void:
	if SaveManager.save_game():
		status_text.emit("Campaign saved.")
	else:
		status_text.emit("Save failed.")


func _to_title() -> void:
	SaveManager.autosave()
	request_title.emit()
