extends SceneTree

const OUT := "/opt/cursor/artifacts"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main.show_character_creation()
	await _settle()
	var creation: Node = main.current_screen
	creation.debug_create("CaptureSpacer", "electromancer")
	await _settle()
	await _settle()
	var roam: Node = main.current_screen
	roam.hud.hide_overlay()
	roam.dialogue.hide_dialogue()
	roam.debug_reveal_map()
	roam.debug_warp(Vector2i(40, 61))
	roam.debug_reveal_map()
	await _settle()
	await _shot("station_start_hangar.png")

	roam.debug_warp(Vector2i(23, 27))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_market.png")

	roam.debug_warp(Vector2i(47, 14))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_chapel.png")

	roam.debug_warp(Vector2i(47, 36))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_lane.png")

	roam.debug_warp(Vector2i(90, 23))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_viewport_plaza.png")

	var hangar_spots: Array[Vector2i] = [Vector2i(5, 62), Vector2i(4, 62), Vector2i(6, 58), Vector2i(5, 64)]
	for spot in hangar_spots:
		roam.debug_warp(spot)
		if roam.player_tile == spot:
			break
	print("hangar viewport tile ", roam.player_tile)
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	if roam.hud and roam.hud.log_panel:
		roam.hud.log_panel.visible = false
	await _settle()
	roam.dialogue.hide_dialogue()
	await _shot("station_hangar_viewport.png")
	if roam.hud and roam.hud.log_panel:
		roam.hud.log_panel.visible = true

	roam.debug_warp(Vector2i(6, 23))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_shop_interior.png")

	roam.debug_warp(Vector2i(79, 13))
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	await _settle()
	await _shot("station_bank.png")

	# Close-up of wall-side deck plating, where sparse rust collects.
	var rust_spots: Array[Vector2i] = [Vector2i(23, 52), Vector2i(15, 52), Vector2i(17, 52), Vector2i(5, 52)]
	for spot in rust_spots:
		roam.debug_warp(spot)
		if roam.player_tile == spot:
			break
	print("floor close-up tile ", roam.player_tile)
	roam.debug_reveal_map()
	roam.dialogue.hide_dialogue()
	roam.hud.visible = false
	if roam.status_label:
		roam.status_label.visible = false
		var hud_layer: Node = roam.status_label.get_parent()
		if hud_layer:
			hud_layer.visible = false
	if roam.threat_label:
		roam.threat_label.visible = false
	if roam.turn_label:
		roam.turn_label.visible = false
	roam.camera.zoom = Vector2(2.8, 2.8)
	await _settle()
	await _shot("station_floor_rust.png")
	roam.camera.zoom = Vector2(1.0, 1.0)
	roam.hud.visible = true
	if roam.status_label:
		roam.status_label.visible = true
		var hud_layer: Node = roam.status_label.get_parent()
		if hud_layer:
			hud_layer.visible = true
	if roam.threat_label:
		roam.threat_label.visible = true
	if roam.turn_label:
		roam.turn_label.visible = true

	roam.debug_overview()
	await _settle()
	await _settle()
	await _shot("station_overview.png")
	print("CAPTURE_OK")
	quit(0)


func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame
	await create_timer(0.2).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png("%s/%s" % [OUT, name])
	print("saved ", name, " ", img.get_width(), "x", img.get_height())
