extends SceneTree

const OUT := "/opt/cursor/artifacts"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var GameState: Node = root.get_node("GameState")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main.show_character_creation()
	await _settle()
	await _shot("17_creation_origin.png")

	var creation: Node = main.current_screen
	creation.debug_create("CaptureSpacer", "electromancer")
	await _settle()
	await _settle()
	await _shot("18_bottom_hud.png")

	var roam: Node = main.current_screen
	roam.hud.show_character()
	await _settle()
	await _shot("19_character_stats.png")

	GameState.unequip_slot("main_hand")
	roam.hud.show_inventory()
	await _settle()
	if roam.hud.has_method("_show_item_tip"):
		roam.hud._show_item_tip("arc_wand")
	await _settle()
	roam.hud.tooltip.position = Vector2(360, 230)
	if roam.hud.has_method("_resize_tip"):
		roam.hud._resize_tip()
	await _settle()
	await _shot("20_inventory_tooltip.png")

	roam.hud.ability_tab = "magic"
	roam.hud.selected_tree = "electromancy"
	roam.hud.selected_ability = "electromancy_1"
	roam.hud.show_abilities()
	await _settle()
	if roam.hud.has_method("_show_ability_tip"):
		roam.hud._show_ability_tip("electromancy_1")
	await _settle()
	roam.hud.tooltip.position = Vector2(24, 160)
	if roam.hud.has_method("_resize_tip"):
		roam.hud._resize_tip()
	await _settle()
	await _shot("21_abilities_tree.png")

	roam.hud.show_injury()
	await _settle()
	await _shot("22_injury_panel.png")

	roam.hud.open_trade("weapons")
	await _settle()
	await _shot("23_trade_window.png")

	GameState.world_zone = "frontier"
	GameState.location = "frontier"
	GameState.player_tx = 0
	GameState.player_ty = 0
	main.show_free_roam()
	await _settle()
	await _settle()
	roam = main.current_screen
	roam.hud.hide_overlay()
	roam.debug_aggro_any()
	GameState.mana = GameState.max_mana()
	roam.debug_cast_wand()
	var foe: Dictionary = roam._nearest_enemy(roam.player_tile, 20)
	if not foe.is_empty():
		roam._spawn_fx("chain_lightning", roam.player_actor.position, foe["actor"].position)
	await process_frame
	await process_frame
	await _shot("24_combat_ability.png")
	print("CAPTURE_OK")
	quit(0)


func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame
	await create_timer(0.15).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png("%s/%s" % [OUT, name])
	print("saved ", name, " ", img.get_width(), "x", img.get_height())
