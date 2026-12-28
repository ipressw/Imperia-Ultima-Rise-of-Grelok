extends Node

var current_screen: Node


func _ready() -> void:
	add_to_group("main")
	show_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.autosave()


func _swap(screen: Node) -> void:
	if current_screen:
		current_screen.queue_free()
	current_screen = screen
	add_child(screen)
	if screen is Control:
		UIKit.full_rect(screen)
		UIKit.apply_theme(screen)


func show_title() -> void:
	_swap(preload("res://scripts/title_screen.gd").new())


func show_character_creation() -> void:
	_swap(preload("res://scripts/character_creation.gd").new())


func show_station() -> void:
	GameState.world_zone = "station"
	GameState.location = "station"
	show_free_roam()


func show_frontier() -> void:
	GameState.world_zone = "frontier"
	GameState.location = "frontier"
	show_free_roam()


func show_free_roam() -> void:
	if GameState.world_zone.is_empty():
		GameState.world_zone = "station"
	GameState.location = "station" if GameState.world_zone == "station" or GameState.world_zone == "apartment" else GameState.world_zone
	SaveManager.autosave()
	_swap(preload("res://scripts/free_roam.gd").new())


func show_combat() -> void:
	_swap(preload("res://scripts/combat.gd").new())


func continue_campaign() -> void:
	show_free_roam()
