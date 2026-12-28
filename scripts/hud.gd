class_name GameHUD
extends Control

signal request_save
signal request_title
signal status_text(text: String)

var hp_bar: ProgressBar
var mana_bar: ProgressBar
var stamina_bar: ProgressBar
var hp_label: Label
var mana_label: Label
var stamina_label: Label
var credit_label: Label
var overlay: Control
var overlay_body: VBoxContainer
var overlay_title: Label
var overlay_card: PanelContainer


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
	var pill := UIKit.panel()
	pill.mouse_filter = Control.MOUSE_FILTER_STOP
	pill.position = Vector2(8, 8)
	pill.custom_minimum_size = Vector2(168, 0)
	add_child(pill)
	var vitals := UIKit.vbox(2)
	vitals.custom_minimum_size = Vector2(152, 0)
	pill.add_child(vitals)
	credit_label = UIKit.label("Spacer  0 CR", 12, UIKit.AMBER)
	credit_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	vitals.add_child(credit_label)
	hp_label = UIKit.label("HP", 11, UIKit.HP)
	mana_label = UIKit.label("MP", 11, UIKit.MANA)
	stamina_label = UIKit.label("ST", 11, UIKit.STAMINA)
	hp_bar = UIKit.bar(UIKit.HP, 8)
	mana_bar = UIKit.bar(UIKit.MANA, 8)
	stamina_bar = UIKit.bar(UIKit.STAMINA, 8)
	vitals.add_child(_vital_row(hp_label, hp_bar))
	vitals.add_child(_vital_row(mana_label, mana_bar))
	vitals.add_child(_vital_row(stamina_label, stamina_bar))

	var dock := UIKit.hbox(4)
	dock.mouse_filter = Control.MOUSE_FILTER_STOP
	dock.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dock.offset_left = -292
	dock.offset_top = -40
	dock.offset_right = -8
	dock.offset_bottom = -8
	add_child(dock)
	_dock_btn(dock, "Gear", show_inventory)
	_dock_btn(dock, "Skills", show_skills)
	_dock_btn(dock, "Quests", show_quests)
	_dock_btn(dock, "Map", show_map)
	_dock_btn(dock, "Menu", show_system_menu)

	overlay = Control.new()
	UIKit.full_rect(overlay)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.5)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	overlay.add_child(center)
	overlay_card = UIKit.panel()
	overlay_card.custom_minimum_size = Vector2(440, 0)
	center.add_child(overlay_card)
	var card_v := UIKit.vbox(6)
	card_v.custom_minimum_size = Vector2(420, 0)
	overlay_card.add_child(card_v)
	overlay_title = UIKit.label("Panel", 16, UIKit.AMBER)
	card_v.add_child(overlay_title)
	overlay_body = UIKit.vbox(5)
	card_v.add_child(overlay_body)
	var close_btn := UIKit.wide_button("Close", 32)
	close_btn.pressed.connect(hide_overlay)
	card_v.add_child(close_btn)


func _vital_row(lab: Label, bar: ProgressBar) -> HBoxContainer:
	var row := UIKit.hbox(4)
	lab.custom_minimum_size = Vector2(52, 0)
	lab.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(lab)
	bar.custom_minimum_size = Vector2(88, 8)
	row.add_child(bar)
	return row


func _dock_btn(dock: HBoxContainer, text: String, cb: Callable) -> void:
	var btn := UIKit.button(text, 30)
	btn.custom_minimum_size = Vector2(54, 30)
	btn.pressed.connect(cb)
	dock.add_child(btn)


func refresh() -> void:
	GameState.recalc_vitals(false)
	hp_bar.max_value = GameState.max_hp()
	mana_bar.max_value = GameState.max_mana()
	stamina_bar.max_value = GameState.max_stamina()
	hp_bar.value = GameState.hp
	mana_bar.value = GameState.mana
	stamina_bar.value = GameState.stamina
	hp_label.text = "HP %.0f" % GameState.hp
	mana_label.text = "MP %.0f" % GameState.mana
	stamina_label.text = "ST %.0f" % GameState.stamina
	credit_label.text = "%s   %d CR" % [GameState.spacer_name, GameState.credits]


func hide_overlay() -> void:
	overlay.visible = false


func _clear_body() -> void:
	for child in overlay_body.get_children():
		child.queue_free()


func show_inventory() -> void:
	overlay.visible = true
	overlay_title.text = "Gear"
	_clear_body()
	overlay_body.add_child(UIKit.label("Weapon: %s" % (GameData.item_name(GameState.equipped_weapon) if GameState.equipped_weapon else "None"), 13, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Armor: %s  (%s)" % [(GameData.item_name(GameState.equipped_armor) if GameState.equipped_armor else "None"), GameState.armor_weight()], 13, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Mana regen / turn: %.1f%s" % [GameState.mana_regen(), "  ·  heavy armor penalty" if GameState.armor_weight() == "heavy" else ""], 12, UIKit.MUTED))
	if GameState.inventory.is_empty():
		overlay_body.add_child(UIKit.label("Pack is empty.", 13, UIKit.MUTED))
	for entry in GameState.inventory:
		var item_id := str(entry.get("id", ""))
		var qty := int(entry.get("qty", 1))
		var data: Dictionary = GameData.item(item_id)
		var row := UIKit.hbox(6)
		var info := UIKit.label("%s  x%d" % [GameData.item_name(item_id), qty], 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var slot := str(data.get("slot", ""))
		if slot == "weapon" or slot == "armor":
			var eq := UIKit.button("Equip", 28)
			eq.pressed.connect(_equip.bind(item_id))
			row.add_child(eq)
		elif slot == "consumable":
			var use := UIKit.button("Use", 28)
			use.pressed.connect(_use.bind(item_id))
			row.add_child(use)
		overlay_body.add_child(row)
	UIKit.focus_first(overlay)


func show_skills() -> void:
	overlay.visible = true
	overlay_title.text = "Skills  %.1f / 700.0" % GameState.total_skills()
	_clear_body()
	overlay_body.add_child(UIKit.label("Gains slow after 50.0. The last 10 points to 100.0 are a long grind.", 12, UIKit.MUTED))
	for skill in GameData.SKILLS:
		var value := GameState.skill_value(skill)
		var row := UIKit.vbox(2)
		row.add_child(UIKit.label("%s   %.1f / 100.0" % [skill, value], 13, UIKit.TEXT))
		var bar := UIKit.bar(UIKit.COBALT, 8)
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
	overlay_body.add_child(UIKit.label("Station wings: Plaza, Trade, Hangar, Housing, Entertainment. Shuttle ramps reach the Arid Frontier and, once unlocked, Zuno.", 12, UIKit.MUTED))
	overlay_body.add_child(UIKit.label("Zuno: %s" % ("open" if GameState.zuno_unlocked() else "locked"), 13, UIKit.AMBER))
	UIKit.focus_first(overlay)


func show_system_menu() -> void:
	overlay.visible = true
	overlay_title.text = "Menu"
	_clear_body()
	overlay_body.add_child(UIKit.label(GameState.buff_summary(), 12, UIKit.MUTED))
	var save_btn := UIKit.wide_button("Manual Save", 32)
	save_btn.pressed.connect(_manual_save)
	overlay_body.add_child(save_btn)
	var title_btn := UIKit.wide_button("Save & Title", 32)
	title_btn.pressed.connect(_to_title)
	overlay_body.add_child(title_btn)
	UIKit.focus_first(overlay)


func _equip(item_id: String) -> void:
	status_text.emit(GameState.equip_item(item_id))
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
