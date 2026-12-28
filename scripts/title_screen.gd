extends Control

func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.backdrop(self, "night_spaceport", 0.55)
	var margin := UIKit.margin(UIKit.vbox(16), 48)
	add_child(margin)
	var col: VBoxContainer = margin.get_child(0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER

	var kicker := UIKit.label("IMPERIAL SPACE COMMAND  ·  SINGLE-PLAYER SLICE", 14, UIKit.COBALT, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(kicker)
	var title := UIKit.label("IMPERIA ULTIMA", 52, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(title)
	var subtitle := UIKit.label("RISE OF GRELOK", 32, UIKit.COBALT, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(subtitle)
	var blurb := UIKit.label("Turn-based sci-fi RPG  ·  Cobalt holo-steel  ·  Ultima-style skills", 16, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(blurb)

	var card := UIKit.panel()
	card.custom_minimum_size = Vector2(420, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(card)
	var menu := UIKit.vbox(10)
	card.add_child(menu)

	var new_btn := UIKit.button("New Campaign", 52)
	new_btn.pressed.connect(_on_new)
	menu.add_child(new_btn)

	var cont := UIKit.button("Continue", 52)
	cont.disabled = not SaveManager.has_save()
	cont.pressed.connect(_on_continue)
	menu.add_child(cont)

	var quit_btn := UIKit.button("Quit", 52)
	quit_btn.pressed.connect(_on_quit)
	menu.add_child(quit_btn)

	var hint := UIKit.label("Mouse / touch click  ·  Keyboard & gamepad focus  ·  Enter to confirm", 13, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(hint)
	UIKit.focus_first(self)


func _on_new() -> void:
	get_tree().get_first_node_in_group("main").show_character_creation()


func _on_continue() -> void:
	if SaveManager.load_game():
		get_tree().get_first_node_in_group("main").continue_campaign()


func _on_quit() -> void:
	SaveManager.autosave()
	get_tree().quit()
