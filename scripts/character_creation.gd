extends Control

var name_edit: LineEdit
var origin_id: String = "electromancer"
var origin_buttons: Dictionary = {}
var preview_box: HBoxContainer
var status_label: Label
var blurb_label: Label
var attr_label: Label
var enter_btn: Button
var portrait_wrap: Control


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.tiled_backdrop(self, "interior_floor")
	var root := UIKit.hbox(8)
	add_child(UIKit.margin(root, 10))

	var left := UIKit.panel()
	left.custom_minimum_size = Vector2(230, 0)
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(left)
	var left_v := UIKit.vbox(6)
	left.add_child(left_v)
	left_v.add_child(UIKit.label("CHARACTER", 16, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	portrait_wrap = UIKit.sprite_rect("player_electromancer", Vector2(180, 240))
	left_v.add_child(portrait_wrap)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Spacer name"
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(200, 32)
	left_v.add_child(name_edit)
	attr_label = UIKit.label("", 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	left_v.add_child(attr_label)

	var right := UIKit.vbox(6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(UIKit.label("CHOOSE AN ORIGIN", 16, UIKit.AMBER))
	right.add_child(UIKit.label("Each origin sets attributes, opens one or two ability trees, and issues a starting kit.", 12, UIKit.MUTED))

	var grid := GridContainer.new()
	grid.columns = 1
	grid.add_theme_constant_override("v_separation", 4)
	right.add_child(grid)
	for oid in Stoneshard.ORIGIN_ORDER:
		var data: Dictionary = Stoneshard.origin(str(oid))
		var btn := UIKit.wide_button(str(data.get("name", oid)), 30)
		btn.toggle_mode = true
		btn.pressed.connect(_pick.bind(str(oid)))
		origin_buttons[str(oid)] = btn
		grid.add_child(btn)

	blurb_label = UIKit.label("", 12, UIKit.TEXT)
	right.add_child(blurb_label)

	var preview_panel := UIKit.panel()
	right.add_child(preview_panel)
	var preview_v := UIKit.vbox(4)
	preview_panel.add_child(preview_v)
	preview_v.add_child(UIKit.label("STARTING KIT", 13, UIKit.COBALT))
	preview_box = UIKit.hbox(6)
	preview_v.add_child(preview_box)

	status_label = UIKit.label("", 12, UIKit.MUTED)
	right.add_child(status_label)

	var actions := UIKit.hbox(6)
	right.add_child(actions)
	var back := UIKit.button("Back", 34)
	back.pressed.connect(_back)
	actions.add_child(back)
	enter_btn = UIKit.button("ENTER SPACE STATION", 34)
	enter_btn.pressed.connect(_enter)
	actions.add_child(enter_btn)
	_pick("electromancer")
	name_edit.grab_focus()


func _pick(oid: String) -> void:
	origin_id = oid
	for key in origin_buttons.keys():
		var btn: Button = origin_buttons[key]
		btn.button_pressed = str(key) == origin_id
	_refresh_preview()


func _refresh_preview() -> void:
	var data: Dictionary = Stoneshard.origin(origin_id)
	if portrait_wrap and portrait_wrap.get_child_count() > 0:
		var tex: TextureRect = portrait_wrap.get_child(0)
		tex.texture = load(GameData.sprite_path(str(data.get("sprite", "imperial_knight"))))
	var attrs: Dictionary = data.get("attributes", {})
	attr_label.text = "STR %d   AGI %d   PER %d\nVIT %d   WIL %d" % [
		int(attrs.get("strength", 10)), int(attrs.get("agility", 10)), int(attrs.get("perception", 10)),
		int(attrs.get("vitality", 10)), int(attrs.get("willpower", 10)),
	]
	var trees: PackedStringArray = []
	for tree_id in data.get("trees", []):
		trees.append(str(Stoneshard.tree(str(tree_id)).get("name", tree_id)))
	blurb_label.text = "%s\nTrees: %s" % [str(data.get("blurb", "")), ", ".join(trees)]
	for child in preview_box.get_children():
		child.queue_free()
	var counts: Dictionary = {}
	for item_id in data.get("kit", []):
		counts[str(item_id)] = int(counts.get(str(item_id), 0)) + 1
	for item_id in counts.keys():
		var chip := UIKit.hbox(4)
		chip.add_child(UIKit.icon_rect(GameData.item_icon_path(str(item_id)), Vector2(28, 28)))
		var qty := int(counts[item_id])
		chip.add_child(UIKit.label("%s%s" % [GameData.item_name(str(item_id)), " x%d" % qty if qty > 1 else ""], 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_LEFT, false))
		preview_box.add_child(chip)
	status_label.text = "Level 1  ·  2 Ability Points  ·  0 Stat Points"
	enter_btn.disabled = false


func _enter() -> void:
	GameState.new_campaign(name_edit.text, origin_id)
	SaveManager.save_game()
	get_tree().get_first_node_in_group("main").show_free_roam()


func _back() -> void:
	get_tree().get_first_node_in_group("main").show_title()


func debug_create(p_name: String, origin: Variant = "electromancer") -> void:
	name_edit.text = p_name
	if typeof(origin) == TYPE_STRING:
		_pick(str(origin))
	elif typeof(origin) == TYPE_ARRAY:
		_pick("electromancer")
	_enter()
