extends Control

var current_screen: Control


func _ready() -> void:
	add_to_group("main")
	UIKit.full_rect(self)
	UIKit.apply_theme(self)
	show_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.autosave()


func _swap(screen: Control) -> void:
	if current_screen:
		current_screen.queue_free()
	current_screen = screen
	UIKit.full_rect(screen)
	add_child(screen)
	UIKit.apply_theme(screen)


func show_title() -> void:
	_swap(preload("res://scripts/title_screen.gd").new())


func show_character_creation() -> void:
	_swap(preload("res://scripts/character_creation.gd").new())


func show_station() -> void:
	GameState.location = "station"
	SaveManager.autosave()
	_swap(preload("res://scripts/station_hub.gd").new())


func show_frontier() -> void:
	GameState.location = "frontier"
	SaveManager.autosave()
	_swap(preload("res://scripts/frontier.gd").new())


func show_combat() -> void:
	_swap(preload("res://scripts/combat.gd").new())


func continue_campaign() -> void:
	if GameState.location == "frontier":
		show_frontier()
	else:
		show_station()
