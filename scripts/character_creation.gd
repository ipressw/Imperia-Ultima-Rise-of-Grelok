extends Control

var name_edit: LineEdit
var selected: Array[String] = []
var skill_buttons: Dictionary = {}
var preview_box: HBoxContainer
var status_label: Label
var enter_btn: Button


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.backdrop(self, "night_spaceport", 0.62)
	var root := UIKit.hbox(12)
	add_child(UIKit.margin(root, 16))

	var left := UIKit.panel()
	left.custom_minimum_size = Vector2(340, 0)
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(left)
	var left_v := UIKit.vbox(8)
	left.add_child(left_v)
	left_v.add_child(UIKit.label("CHARACTER CREATION", 22, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	var portrait := UIKit.art_rect("char_creation_spacer", Vector2(300, 360))
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.add_child(portrait)
	left_v.add_child(UIKit.label("Starter Spacer", 14, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Spacer name"
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(0, 42)
	left_v.add_child(name_edit)

	var right := UIKit.vbox(10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(UIKit.label("CHOOSE EXACTLY 2 STARTING SKILLS  (50.0 EACH)", 20, UIKit.AMBER))
	right.add_child(UIKit.label("100.0 max per skill  ·  700.0 total cap across 11 skills", 14, UIKit.MUTED))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(grid)
	for skill in GameData.SKILLS:
		var btn := UIKit.button("%s  (0)" % skill, 48)
		btn.toggle_mode = true
		btn.pressed.connect(_toggle_skill.bind(skill))
		skill_buttons[skill] = btn
		grid.add_child(btn)

	var preview_panel := UIKit.panel()
	right.add_child(preview_panel)
	var preview_v := UIKit.vbox(6)
	preview_panel.add_child(preview_v)
	preview_v.add_child(UIKit.label("STARTER KIT PREVIEW", 16, UIKit.COBALT))
	preview_box = UIKit.hbox(8)
	preview_v.add_child(preview_box)

	status_label = UIKit.label("Select two skills to assemble your kit.", 14, UIKit.MUTED)
	right.add_child(status_label)

	var actions := UIKit.hbox(8)
	right.add_child(actions)
	var back := UIKit.button("Back")
	back.pressed.connect(_back)
	actions.add_child(back)
	enter_btn = UIKit.button("ENTER SPACE STATION", 52)
	enter_btn.disabled = true
	enter_btn.pressed.connect(_enter)
	actions.add_child(enter_btn)
	_refresh_preview()
	name_edit.grab_focus()


func _toggle_skill(skill: String) -> void:
	var btn: Button = skill_buttons[skill]
	if selected.has(skill):
		selected.erase(skill)
		btn.button_pressed = false
	else:
		if selected.size() >= 2:
			btn.button_pressed = false
			status_label.text = "Exactly two starting skills. Deselect one first."
			return
		selected.append(skill)
		btn.button_pressed = true
	_refresh_preview()


func _refresh_preview() -> void:
	for child in preview_box.get_children():
		child.queue_free()
	for skill in GameData.SKILLS:
		var btn: Button = skill_buttons[skill]
		var on := selected.has(skill)
		btn.text = "%s  (%s)" % [skill, "50 — SELECTED" if on else "0"]
	var kit: Array = ["Worn Spacer Tunic", "3 Med-Stims", "50 Imperial Credits"]
	if selected.size() == 2:
		var ids: Array = GameData.starter_kit_for(selected)
		kit.clear()
		var counts: Dictionary = {}
		for item_id in ids:
			counts[item_id] = int(counts.get(item_id, 0)) + 1
		for item_id in counts.keys():
			var qty := int(counts[item_id])
			var label := GameData.item_name(str(item_id))
			kit.append("%s%s" % [label, " x%d" % qty if qty > 1 else ""])
		kit.append("50 Imperial Credits")
		enter_btn.disabled = false
		status_label.text = "Kit locked to %s and %s." % [selected[0], selected[1]]
	else:
		enter_btn.disabled = true
		status_label.text = "Select exactly 2 starting skills."
	for entry in kit:
		var chip := UIKit.panel()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lab := UIKit.label(str(entry), 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		chip.add_child(lab)
		preview_box.add_child(chip)


func _enter() -> void:
	if selected.size() != 2:
		return
	GameState.new_campaign(name_edit.text, selected)
	SaveManager.save_game()
	get_tree().get_first_node_in_group("main").show_station()


func _back() -> void:
	get_tree().get_first_node_in_group("main").show_title()
