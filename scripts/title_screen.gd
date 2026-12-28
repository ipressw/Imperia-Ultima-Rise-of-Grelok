extends Control

func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.backdrop(self, "night_spaceport", 0.55)
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	add_child(center)
	var card := UIKit.panel()
	card.custom_minimum_size = Vector2(460, 0)
	center.add_child(card)
	var col := UIKit.vbox(6)
	col.custom_minimum_size = Vector2(440, 0)
	card.add_child(col)
	col.add_child(UIKit.label("IMPERIAL SPACE COMMAND", 12, UIKit.COBALT, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("IMPERIA ULTIMA", 32, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("RISE OF GRELOK", 20, UIKit.COBALT, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("Free-roam outer rim  ·  FFT tactical combat  ·  Ultima skills", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label(GameData.CANON_INTRO, 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))

	var new_btn := UIKit.wide_button("New Campaign", 36)
	new_btn.pressed.connect(_on_new)
	col.add_child(new_btn)
	var cont := UIKit.wide_button("Continue", 36)
	cont.disabled = not SaveManager.has_save()
	cont.pressed.connect(_on_continue)
	col.add_child(cont)
	var quit_btn := UIKit.wide_button("Quit", 36)
	quit_btn.pressed.connect(_on_quit)
	col.add_child(quit_btn)
	col.add_child(UIKit.label("Click / tap  ·  WASD  ·  Gamepad stick + A", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	UIKit.focus_first(self)


func _on_new() -> void:
	get_tree().get_first_node_in_group("main").show_character_creation()


func _on_continue() -> void:
	if SaveManager.load_game():
		get_tree().get_first_node_in_group("main").continue_campaign()


func _on_quit() -> void:
	SaveManager.autosave()
	get_tree().quit()


func debug_new() -> void:
	_on_new()
