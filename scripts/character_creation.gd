extends Control

var name_edit: LineEdit
var origin_id: String = "electromancer"
var origin_cards: Dictionary = {}
var status_label: Label
var enter_btn: Button


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.tiled_backdrop(self, "interior_floor")
	var root := UIKit.vbox(8)
	add_child(UIKit.margin(root, 12))
	root.add_child(UIKit.label("CHOOSE AN ORIGIN", 20, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(UIKit.label("Each origin sets attributes, opens ability trees, and issues a starting kit.", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

	var name_row := UIKit.hbox(8)
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(name_row)
	var name_lab := UIKit.label("Spacer name", 13, UIKit.COBALT, HORIZONTAL_ALIGNMENT_RIGHT, false)
	name_lab.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_lab.custom_minimum_size = Vector2(110, 0)
	name_row.add_child(name_lab)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Spacer name"
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(240, 32)
	name_edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_row.add_child(name_edit)

	var cards := UIKit.hbox(8)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(cards)
	for oid in Stoneshard.ORIGIN_ORDER:
		var card := _origin_card(str(oid))
		origin_cards[str(oid)] = card
		cards.add_child(card)

	status_label = UIKit.label("", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	root.add_child(status_label)

	var actions := UIKit.hbox(8)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(actions)
	var back := UIKit.button("Back", 34)
	back.pressed.connect(_back)
	actions.add_child(back)
	enter_btn = UIKit.button("ENTER SPACE STATION", 34)
	enter_btn.pressed.connect(_enter)
	actions.add_child(enter_btn)
	_pick("electromancer")
	name_edit.grab_focus()


func _origin_card(oid: String) -> PanelContainer:
	var data: Dictionary = Stoneshard.origin(oid)
	var card := UIKit.panel()
	card.custom_minimum_size = Vector2(228, 470)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var col := UIKit.vbox(4)
	card.add_child(col)
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/ui/origin_%s.png" % oid)
	portrait.custom_minimum_size = Vector2(150, 168)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(portrait)
	col.add_child(UIKit.label(str(data.get("name", oid)), 15, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER, false))
	var blurb := UIKit.label(str(data.get("blurb", "")), 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	blurb.custom_minimum_size = Vector2(190, 52)
	col.add_child(blurb)
	var attrs: Dictionary = data.get("attributes", {})
	for attr in Stoneshard.ATTRIBUTES:
		col.add_child(_attr_bar(str(attr), int(attrs.get(attr, 10))))
	var trees := UIKit.hbox(4)
	trees.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(trees)
	for tree_id in data.get("trees", []):
		var emblem := TextureRect.new()
		emblem.texture = load("res://assets/ui/emblem_%s.png" % str(tree_id))
		emblem.custom_minimum_size = Vector2(32, 32)
		emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emblem.tooltip_text = str(Stoneshard.tree(str(tree_id)).get("name", tree_id))
		trees.add_child(emblem)
	var kit := UIKit.hbox(3)
	kit.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(kit)
	var seen: Dictionary = {}
	for item_id in data.get("kit", []):
		if seen.has(str(item_id)):
			continue
		seen[str(item_id)] = true
		var icon := TextureRect.new()
		icon.texture = load(GameData.item_icon_path(str(item_id)))
		icon.custom_minimum_size = Vector2(26, 26)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.tooltip_text = GameData.item_name(str(item_id))
		kit.add_child(icon)
	var pick := UIKit.wide_button("Select", 28)
	pick.pressed.connect(_pick.bind(oid))
	col.add_child(pick)
	card.set_meta("pick", pick)
	return card


func _attr_bar(attr: String, value: int) -> Control:
	var line := UIKit.hbox(4)
	var icon := TextureRect.new()
	icon.texture = load("res://assets/ui/attr_%s.png" % attr.substr(0, 3))
	icon.custom_minimum_size = Vector2(18, 18)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(icon)
	line.add_child(UIKit.label(str(Stoneshard.ATTR_LABELS[attr]).substr(0, 3), 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT, false))
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 15
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(90, 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(bar)
	line.add_child(UIKit.label("%d" % value, 10, UIKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT, false))
	return line


func _pick(oid: String) -> void:
	origin_id = oid
	for key in origin_cards.keys():
		var card: PanelContainer = origin_cards[key]
		var selected := str(key) == origin_id
		card.modulate = Color.WHITE if selected else Color(0.72, 0.70, 0.66)
		var pick: Button = card.get_meta("pick")
		pick.text = "Selected" if selected else "Select"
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
