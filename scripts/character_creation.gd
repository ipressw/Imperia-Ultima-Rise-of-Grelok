extends Control

var name_edit: LineEdit
var selected: Array[String] = []
var skill_buttons: Dictionary = {}
var preview_box: HBoxContainer
var status_label: Label
var enter_btn: Button
var portrait_wrap: Control


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.tiled_backdrop(self, "interior_floor")
	var root := UIKit.hbox(8)
	add_child(UIKit.margin(root, 10))

	var left := UIKit.panel()
	left.custom_minimum_size = Vector2(220, 0)
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(left)
	var left_v := UIKit.vbox(6)
	left.add_child(left_v)
	left_v.add_child(UIKit.label("CHARACTER CREATION", 16, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	portrait_wrap = UIKit.sprite_rect("imperial_knight", Vector2(180, 240))
	left_v.add_child(portrait_wrap)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Spacer name"
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(200, 32)
	left_v.add_child(name_edit)

	var right := UIKit.vbox(6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(UIKit.label("CHOOSE EXACTLY 2 STARTING SKILLS  (50.0 EACH)", 16, UIKit.AMBER))
	right.add_child(UIKit.label("100.0 max per skill  ·  700.0 total  ·  gains slow toward Grandmaster", 12, UIKit.MUTED))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	right.add_child(grid)
	for skill in GameData.SKILLS:
		var btn := UIKit.wide_button("%s  (0.0)" % skill, 32)
		btn.toggle_mode = true
		btn.pressed.connect(_toggle_skill.bind(skill))
		skill_buttons[skill] = btn
		grid.add_child(btn)

	var preview_panel := UIKit.panel()
	preview_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	preview_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	right.add_child(preview_panel)
	var preview_v := UIKit.vbox(4)
	preview_panel.add_child(preview_v)
	preview_v.add_child(UIKit.label("STARTER KIT", 13, UIKit.COBALT))
	preview_box = UIKit.hbox(6)
	preview_v.add_child(preview_box)

	status_label = UIKit.label("Select two skills to assemble your kit.", 12, UIKit.MUTED)
	right.add_child(status_label)

	var actions := UIKit.hbox(6)
	right.add_child(actions)
	var back := UIKit.button("Back", 34)
	back.pressed.connect(_back)
	actions.add_child(back)
	enter_btn = UIKit.button("ENTER SPACE STATION", 34)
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
	_refresh_portrait()
	for child in preview_box.get_children():
		child.queue_free()
	for skill in GameData.SKILLS:
		var btn: Button = skill_buttons[skill]
		var on := selected.has(skill)
		btn.text = "%s  (%s)" % [skill, "50.0" if on else "0.0"]
	var kit: Array = ["Tattered Tunic", "Med-Stims", "Bandages", "50 CR"]
	if selected.size() == 2:
		var ids: Array = GameData.starter_kit_for(selected)
		kit.clear()
		var counts: Dictionary = {}
		for item_id in ids:
			counts[item_id] = int(counts.get(item_id, 0)) + 1
		for item_id in counts.keys():
			var chip := UIKit.hbox(4)
			chip.add_child(UIKit.icon_rect(GameData.item_icon_path(str(item_id)), Vector2(28, 28)))
			var qty := int(counts[item_id])
			chip.add_child(UIKit.label("%s%s" % [GameData.item_name(str(item_id)), " x%d" % qty if qty > 1 else ""], 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
			preview_box.add_child(chip)
		enter_btn.disabled = false
		status_label.text = "Kit locked to %s and %s." % [selected[0], selected[1]]
		return
	enter_btn.disabled = true
	status_label.text = "Select exactly 2 starting skills."
	for entry in kit:
		var chip := UIKit.panel()
		var lab := UIKit.label(str(entry), 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		lab.autowrap_mode = TextServer.AUTOWRAP_OFF
		chip.add_child(lab)
		preview_box.add_child(chip)


func _refresh_portrait() -> void:
	if portrait_wrap == null or portrait_wrap.get_child_count() == 0:
		return
	var tex: TextureRect = portrait_wrap.get_child(0)
	tex.texture = load(GameData.sprite_path(GameData.player_sprite_for(selected)))


func _enter() -> void:
	if selected.size() != 2:
		return
	GameState.new_campaign(name_edit.text, selected)
	SaveManager.save_game()
	get_tree().get_first_node_in_group("main").show_free_roam()


func _back() -> void:
	get_tree().get_first_node_in_group("main").show_title()


func debug_create(p_name: String, skills: Array) -> void:
	name_edit.text = p_name
	selected.clear()
	for skill in skills:
		_toggle_skill(str(skill))
	_enter()
