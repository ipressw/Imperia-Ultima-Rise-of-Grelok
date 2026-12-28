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
var buff_label: Label
var overlay: Control
var overlay_body: VBoxContainer
var overlay_title: Label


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
	var top := PanelContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_STOP
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 78
	top.add_theme_stylebox_override("panel", UIKit.panel_box(Color(0.05, 0.08, 0.14, 0.92), UIKit.COBALT_DIM, 0, 0))
	add_child(top)

	var row := UIKit.hbox(12)
	top.add_child(row)

	var vitals := UIKit.vbox(2)
	vitals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(vitals)
	hp_label = UIKit.label("HP", 13, UIKit.HP)
	mana_label = UIKit.label("Mana", 13, UIKit.MANA)
	stamina_label = UIKit.label("Stamina", 13, UIKit.STAMINA)
	hp_bar = UIKit.bar(UIKit.HP)
	mana_bar = UIKit.bar(UIKit.MANA)
	stamina_bar = UIKit.bar(UIKit.STAMINA)
	vitals.add_child(hp_label)
	vitals.add_child(hp_bar)
	var mana_row := UIKit.hbox(8)
	var stam_row := UIKit.hbox(8)
	mana_row.add_child(mana_label)
	mana_row.add_child(mana_bar)
	stam_row.add_child(stamina_label)
	stam_row.add_child(stamina_bar)
	vitals.add_child(mana_row)
	vitals.add_child(stam_row)

	var meta := UIKit.vbox(4)
	meta.custom_minimum_size = Vector2(280, 0)
	row.add_child(meta)
	credit_label = UIKit.label("0 CR", 18, UIKit.AMBER, HORIZONTAL_ALIGNMENT_RIGHT)
	buff_label = UIKit.label("No active buffs", 13, UIKit.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	meta.add_child(credit_label)
	meta.add_child(buff_label)

	var actions := UIKit.hbox(6)
	row.add_child(actions)
	var inv_btn := UIKit.button("Pack", 40)
	var skill_btn := UIKit.button("Skills", 40)
	var menu_btn := UIKit.button("Menu", 40)
	inv_btn.custom_minimum_size = Vector2(88, 40)
	skill_btn.custom_minimum_size = Vector2(88, 40)
	menu_btn.custom_minimum_size = Vector2(88, 40)
	inv_btn.pressed.connect(show_inventory)
	skill_btn.pressed.connect(show_skills)
	menu_btn.pressed.connect(show_system_menu)
	actions.add_child(inv_btn)
	actions.add_child(skill_btn)
	actions.add_child(menu_btn)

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
	var card := UIKit.panel()
	card.custom_minimum_size = Vector2(720, 520)
	center.add_child(card)
	var card_v := UIKit.vbox(10)
	card.add_child(card_v)
	overlay_title = UIKit.label("Panel", 24, UIKit.AMBER)
	card_v.add_child(overlay_title)
	var scroller_host := UIKit.vbox(6)
	scroller_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	overlay_body = UIKit.vbox(6)
	scroller_host.add_child(UIKit.scroll(overlay_body))
	card_v.add_child(scroller_host)
	var close_btn := UIKit.button("Close")
	close_btn.pressed.connect(hide_overlay)
	card_v.add_child(close_btn)


func refresh() -> void:
	GameState.recalc_vitals(false)
	hp_bar.max_value = GameState.max_hp()
	mana_bar.max_value = GameState.max_mana()
	stamina_bar.max_value = GameState.max_stamina()
	hp_bar.value = GameState.hp
	mana_bar.value = GameState.mana
	stamina_bar.value = GameState.stamina
	hp_label.text = "HP  %.0f / %.0f" % [GameState.hp, GameState.max_hp()]
	mana_label.text = "Mana"
	stamina_label.text = "Stam"
	credit_label.text = "%s   %d CR" % [GameState.spacer_name, GameState.credits]
	buff_label.text = GameState.buff_summary()


func hide_overlay() -> void:
	overlay.visible = false


func _clear_body() -> void:
	for child in overlay_body.get_children():
		child.queue_free()


func show_inventory() -> void:
	overlay.visible = true
	overlay_title.text = "Paperdoll & Pack"
	_clear_body()
	overlay_body.add_child(UIKit.label("Weapon: %s" % (GameData.item_name(GameState.equipped_weapon) if GameState.equipped_weapon else "None"), 16, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Armor: %s  (%s)" % [(GameData.item_name(GameState.equipped_armor) if GameState.equipped_armor else "None"), GameState.armor_weight()], 16, UIKit.COBALT))
	overlay_body.add_child(UIKit.label("Mana regen / turn: %.1f" % GameState.mana_regen(), 14, UIKit.MUTED))
	if GameState.inventory.is_empty():
		overlay_body.add_child(UIKit.label("Pack is empty.", 15, UIKit.MUTED))
	for entry in GameState.inventory:
		var item_id := str(entry.get("id", ""))
		var qty := int(entry.get("qty", 1))
		var data: Dictionary = GameData.item(item_id)
		var row := UIKit.hbox(8)
		var info := UIKit.label("%s  x%d\n%s" % [GameData.item_name(item_id), qty, str(data.get("desc", ""))], 14)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var slot := str(data.get("slot", ""))
		if slot == "weapon" or slot == "armor":
			var eq := UIKit.button("Equip", 36)
			eq.custom_minimum_size = Vector2(100, 36)
			eq.pressed.connect(_equip.bind(item_id))
			row.add_child(eq)
		elif slot == "consumable":
			var use := UIKit.button("Use", 36)
			use.custom_minimum_size = Vector2(100, 36)
			use.pressed.connect(_use.bind(item_id))
			row.add_child(use)
		overlay_body.add_child(row)
	UIKit.focus_first(overlay)


func show_skills() -> void:
	overlay.visible = true
	overlay_title.text = "Skills  %.1f / 700" % GameState.total_skills()
	_clear_body()
	for skill in GameData.SKILLS:
		var value := GameState.skill_value(skill)
		var row := UIKit.vbox(2)
		row.add_child(UIKit.label("%s   %.1f / 100" % [skill, value], 16, UIKit.TEXT))
		var bar := UIKit.bar(UIKit.COBALT)
		bar.max_value = 100
		bar.value = value
		row.add_child(bar)
		row.add_child(UIKit.label(str(GameData.SKILL_BLURBS.get(skill, "")), 13, UIKit.MUTED))
		overlay_body.add_child(row)
	UIKit.focus_first(overlay)


func show_system_menu() -> void:
	overlay.visible = true
	overlay_title.text = "Command Menu"
	_clear_body()
	overlay_body.add_child(UIKit.label("Auto-save writes to user://savegame.json.", 14, UIKit.MUTED))
	var save_btn := UIKit.button("Manual Save")
	save_btn.pressed.connect(_manual_save)
	overlay_body.add_child(save_btn)
	var title_btn := UIKit.button("Save & Return to Title")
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
