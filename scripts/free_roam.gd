extends Node2D

const SPEED := 150.0
const INTERACT_RANGE := 42.0
const AGGRO_RANGE := 78.0

var zone: ZoneMap
var player: Node2D
var player_rig: SpriteRig
var camera: Camera2D
var tiles: Node2D
var actors: Node2D
var fx_layer: Node2D
var hud: GameHUD
var dialogue: DialogueOverlay
var backdrop: Sprite2D
var status_label: Label
var prompt_label: Label
var path: Array[Vector2] = []
var frozen: bool = false
var engage_lock: float = 0.0
var npc_nodes: Array = []
var enemy_nodes: Array = []
var hover_tile: Vector2i = Vector2i(-1, -1)


func _ready() -> void:
	add_to_group("free_roam")
	zone = ZoneMap.new()
	var start_zone := GameState.world_zone if not GameState.world_zone.is_empty() else "station"
	zone.build(start_zone)
	_build_world()
	_build_ui()
	_spawn_player()
	_spawn_contents()
	if not GameState.intro_seen and zone.zone_id == "station":
		GameState.intro_seen = true
		_set_status(GameData.CANON_INTRO)
	else:
		_set_status("%s. Walk, click, or use WASD / stick. Talk to NPCs. Engage visible hostiles." % GameData.ZONE_TITLES.get(zone.zone_id, zone.zone_id))
	SaveManager.autosave()


func _build_world() -> void:
	backdrop = Sprite2D.new()
	backdrop.texture = load(GameData.art_path(zone.backdrop))
	backdrop.centered = true
	backdrop.z_index = -20
	backdrop.modulate = Color(0.55, 0.6, 0.7, 1)
	var tex_size := backdrop.texture.get_size()
	var scale_x := 1400.0 / maxf(tex_size.x, 1.0)
	backdrop.scale = Vector2(scale_x, scale_x)
	add_child(backdrop)
	var shimmer := create_tween().set_loops()
	shimmer.tween_property(backdrop, "modulate", Color(0.62, 0.7, 0.82, 1), 1.8)
	shimmer.tween_property(backdrop, "modulate", Color(0.5, 0.55, 0.64, 1), 1.8)

	tiles = Node2D.new()
	tiles.z_index = -10
	tiles.set_script(preload("res://scripts/tile_canvas.gd"))
	add_child(tiles)
	tiles.call("setup", zone)

	fx_layer = Node2D.new()
	fx_layer.y_sort_enabled = true
	add_child(fx_layer)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.zoom = Vector2(1.15, 1.15)
	add_child(camera)
	camera.make_current()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = GameHUD.new()
	layer.add_child(hud)
	hud.request_title.connect(_to_title)
	hud.status_text.connect(_set_status)
	GameState.message.connect(_set_status)

	var chip := UIKit.panel()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.set_anchors_preset(Control.PRESET_CENTER_TOP)
	chip.offset_left = -250
	chip.offset_right = 250
	chip.offset_top = 8
	chip.offset_bottom = 58
	layer.add_child(chip)
	var chip_v := UIKit.vbox(2)
	chip.add_child(chip_v)
	status_label = UIKit.label("", 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip_v.add_child(status_label)
	prompt_label = UIKit.label("E / A talk   ·   Click or tap to walk", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	prompt_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip_v.add_child(prompt_label)

	dialogue = DialogueOverlay.new()
	layer.add_child(dialogue)
	dialogue.closed.connect(_on_dialogue_closed)
	dialogue.request_combat.connect(_begin_combat)
	dialogue.request_zone.connect(change_zone)
	dialogue.status_text.connect(_set_status)


func _spawn_player() -> void:
	player = Node2D.new()
	actors.add_child(player)
	player_rig = SpriteRig.new()
	player.add_child(player_rig)
	player_rig.setup("player")
	var start := zone.spawn
	if GameState.player_x != 0.0 or GameState.player_y != 0.0:
		player.position = Vector2(GameState.player_x, GameState.player_y)
		if not zone.is_walkable(Iso.world_to_tile(player.position)):
			player.position = Iso.tile_to_world(start)
	else:
		player.position = Iso.tile_to_world(start)
	camera.position = player.position
	backdrop.position = player.position


func _spawn_contents() -> void:
	npc_nodes.clear()
	enemy_nodes.clear()
	for npc in zone.npcs:
		if str(npc.get("id", "")) == "apartment_door" and zone.zone_id == "station":
			pass
		var node := Node2D.new()
		node.position = Iso.tile_to_world(npc["tile"])
		actors.add_child(node)
		var kind := str(npc.get("rig", "imperial"))
		var rig := SpriteRig.new()
		if kind == "prop":
			var fx := WorldFx.new()
			node.add_child(fx)
			fx.setup("portal")
		else:
			node.add_child(rig)
			rig.setup(kind)
		var tag := Label.new()
		tag.text = str(npc.get("name", ""))
		tag.position = Vector2(-40, -52)
		tag.add_theme_font_size_override("font_size", 11)
		tag.add_theme_color_override("font_color", UIKit.COBALT)
		node.add_child(tag)
		npc_nodes.append({"data": npc, "node": node, "rig": rig})
	for enemy in zone.enemies:
		var key := str(enemy.get("key", ""))
		if GameState.enemy_is_defeated(key):
			continue
		if str(enemy.get("id", "")) == "grelok" and GameState.grelok_defeated:
			continue
		var node := Node2D.new()
		node.position = Iso.tile_to_world(enemy["tile"])
		actors.add_child(node)
		var rig := SpriteRig.new()
		node.add_child(rig)
		var edata: Dictionary = GameData.ENEMIES.get(str(enemy.get("id", "")), {})
		rig.setup(str(edata.get("rig", "brute")))
		var tag := Label.new()
		tag.text = str(edata.get("name", "Hostile"))
		tag.position = Vector2(-36, -54)
		tag.add_theme_font_size_override("font_size", 11)
		tag.add_theme_color_override("font_color", UIKit.DANGER)
		node.add_child(tag)
		enemy_nodes.append({"data": enemy, "node": node, "rig": rig, "home": node.position, "t": randf() * 4.0})
	for prop in zone.props:
		var fx := WorldFx.new()
		fx.position = Iso.tile_to_world(prop["tile"])
		fx_layer.add_child(fx)
		fx.setup(str(prop.get("kind", "banner")))
	for salvage in zone.nodes:
		var marker := WorldFx.new()
		marker.position = Iso.tile_to_world(salvage["tile"])
		fx_layer.add_child(marker)
		marker.setup("salvage")


func _process(delta: float) -> void:
	engage_lock = maxf(0.0, engage_lock - delta)
	_update_enemies(delta)
	if frozen or dialogue.visible or (hud and hud.overlay and hud.overlay.visible):
		player_rig.moving = false
		player_rig.play("idle")
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var moved := false
	if input_dir.length() > 0.15:
		path.clear()
		moved = _try_move(input_dir.normalized() * SPEED * delta)
	elif not path.is_empty():
		var target: Vector2 = path[0]
		var delta_pos := target - player.position
		if delta_pos.length() < 4.0:
			path.pop_front()
		else:
			moved = _try_move(delta_pos.normalized() * SPEED * delta)
	player_rig.moving = moved
	player_rig.play("walk" if moved else "idle")
	camera.position = player.position
	backdrop.position = player.position * 0.35
	GameState.remember_world(zone.zone_id, player.position)
	_check_portal()
	_check_aggro()
	_update_prompt()


func _try_move(step: Vector2) -> bool:
	var dest := player.position + step
	if _can_stand(dest):
		player.position = dest
		player_rig.set_facing_from_vector(step)
		return true
	var slide_x := player.position + Vector2(step.x, 0)
	if _can_stand(slide_x):
		player.position = slide_x
		player_rig.set_facing_from_vector(step)
		return true
	var slide_y := player.position + Vector2(0, step.y)
	if _can_stand(slide_y):
		player.position = slide_y
		player_rig.set_facing_from_vector(step)
		return true
	return false


func _can_stand(pos: Vector2) -> bool:
	var tile := Iso.world_to_tile(pos)
	return zone.is_walkable(tile)


func _unhandled_input(event: InputEvent) -> void:
	if dialogue.visible:
		if event.is_action_pressed("cancel_action"):
			dialogue.hide_dialogue()
			get_viewport().set_input_as_handled()
		return
	if hud and hud.overlay and hud.overlay.visible:
		return
	if event.is_action_pressed("interact"):
		_interact_nearest()
		get_viewport().set_input_as_handled()
		return
	var click := false
	var screen_pos := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click = true
		screen_pos = event.position
	elif event is InputEventScreenTouch and event.pressed:
		click = true
		screen_pos = event.position
	if not click:
		return
	var world := get_global_mouse_position()
	if event is InputEventScreenTouch:
		world = get_canvas_transform().affine_inverse() * screen_pos
	if _click_actor(world):
		get_viewport().set_input_as_handled()
		return
	_walk_to(world)
	get_viewport().set_input_as_handled()


func _click_actor(world: Vector2) -> bool:
	for npc in npc_nodes:
		if npc["node"].position.distance_to(world) <= 28.0:
			if player.position.distance_to(npc["node"].position) <= INTERACT_RANGE:
				_open_npc(str(npc["data"].get("id", "")))
			else:
				_walk_to(npc["node"].position)
			return true
	for enemy in enemy_nodes:
		if enemy["node"].position.distance_to(world) <= 28.0:
			if player.position.distance_to(enemy["node"].position) <= INTERACT_RANGE + 8.0:
				_engage(enemy)
			else:
				_walk_to(enemy["node"].position)
			return true
	for salvage in zone.nodes:
		var pos := Iso.tile_to_world(salvage["tile"])
		if pos.distance_to(world) <= 24.0:
			if player.position.distance_to(pos) <= INTERACT_RANGE:
				_salvage()
			else:
				_walk_to(pos)
			return true
	return false


func _walk_to(world: Vector2) -> void:
	var goal := Iso.world_to_tile(world)
	if not zone.is_walkable(goal):
		goal = _nearest_walkable(goal)
	var start := Iso.world_to_tile(player.position)
	var tiles_path := Iso.astar(start, goal, func(t: Vector2i) -> bool: return zone.is_walkable(t))
	path.clear()
	for tile in tiles_path:
		path.append(Iso.tile_to_world(tile))


func _nearest_walkable(tile: Vector2i) -> Vector2i:
	for radius in range(1, 5):
		for y in range(tile.y - radius, tile.y + radius + 1):
			for x in range(tile.x - radius, tile.x + radius + 1):
				var t := Vector2i(x, y)
				if zone.is_walkable(t):
					return t
	return zone.spawn


func _interact_nearest() -> void:
	var best_npc: Dictionary = {}
	var best_d := INTERACT_RANGE
	for npc in npc_nodes:
		var d: float = player.position.distance_to(npc["node"].position)
		if d < best_d:
			best_d = d
			best_npc = npc
	if not best_npc.is_empty():
		_open_npc(str(best_npc["data"].get("id", "")))
		return
	for salvage in zone.nodes:
		if player.position.distance_to(Iso.tile_to_world(salvage["tile"])) <= INTERACT_RANGE:
			_salvage()
			return
	for enemy in enemy_nodes:
		if player.position.distance_to(enemy["node"].position) <= INTERACT_RANGE + 6.0:
			_engage(enemy)
			return
	_set_status("Nothing in reach.")


func _open_npc(id: String) -> void:
	frozen = true
	path.clear()
	dialogue.open_npc(id)


func _on_dialogue_closed() -> void:
	frozen = false


func _check_portal() -> void:
	var tile := Iso.world_to_tile(player.position)
	if not zone.portals.has(tile):
		return
	var portal: Dictionary = zone.portals[tile]
	if bool(portal.get("shuttle", false)):
		var result := GameState.travel_to_zone(str(portal.get("zone", "station")))
		_set_status(result)
		if result.begins_with("Shuttle fare"):
			player.position = Iso.tile_to_world(zone.spawn)
			return
	change_zone(str(portal.get("zone", "station")), portal.get("spawn", Vector2i(-1, -1)))


func change_zone(next_zone: String, spawn_tile: Vector2i = Vector2i(-1, -1)) -> void:
	GameState.world_zone = next_zone
	GameState.player_x = 0.0
	GameState.player_y = 0.0
	if spawn_tile.x >= 0:
		var pos := Iso.tile_to_world(spawn_tile)
		GameState.player_x = pos.x
		GameState.player_y = pos.y
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_free_roam()


func _check_aggro() -> void:
	if engage_lock > 0.0 or zone.zone_id == "station" or zone.zone_id == "apartment":
		return
	for enemy in enemy_nodes:
		if player.position.distance_to(enemy["node"].position) <= 30.0:
			_engage(enemy)
			return


func _engage(enemy: Dictionary) -> void:
	if engage_lock > 0.0:
		return
	var data: Dictionary = enemy["data"]
	var pack: Array = [str(data.get("id", "frontier_raider"))]
	for extra in data.get("pack", []):
		pack.append(str(extra))
	var encounter_id := str(data.get("encounter", "bazaar_raiders"))
	var title := str(GameData.ENEMIES.get(str(data.get("id", "")), {}).get("name", "Hostiles"))
	_begin_combat({
		"id": encounter_id,
		"title": title,
		"enemies": pack,
		"backdrop": zone.backdrop,
		"can_retreat": encounter_id != "grelok_boss",
		"arena": false,
		"wager": 0,
		"world_key": str(data.get("key", "")),
	})


func _begin_combat(encounter: Dictionary) -> void:
	GameState.remember_world(zone.zone_id, player.position)
	GameState.start_encounter(encounter, zone.zone_id)
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_combat()


func _update_enemies(delta: float) -> void:
	for enemy in enemy_nodes:
		enemy["t"] = float(enemy.get("t", 0.0)) + delta
		var node: Node2D = enemy["node"]
		var rig: SpriteRig = enemy["rig"]
		var home: Vector2 = enemy["home"]
		var offset := Vector2(sin(float(enemy["t"]) * 0.7) * 18.0, cos(float(enemy["t"]) * 0.55) * 10.0)
		var dest := home + offset
		if zone.zone_id != "station" and player.position.distance_to(node.position) < AGGRO_RANGE:
			dest = player.position
		var step := dest - node.position
		if step.length() > 2.0:
			var next := node.position + step.normalized() * 46.0 * delta
			if zone.is_walkable(Iso.world_to_tile(next)):
				node.position = next
				rig.moving = true
				rig.set_facing_from_vector(step)
				rig.play("walk")
			else:
				rig.moving = false
				rig.play("idle")
		else:
			rig.moving = false
			rig.play("idle")


func _salvage() -> void:
	var skill := GameState.skill_value("Salvage & Mining")
	var roll := randf() * 100.0
	GameState.try_gain_skill("Salvage & Mining")
	GameState.stamina = maxf(0.0, GameState.stamina - 8.0)
	if roll < 18.0 + skill * 0.4:
		GameState.add_item("energy_core")
		GameState.note_salvage_core()
		var pay := int(round(12.0 * GameState.credit_multiplier()))
		GameState.credits += pay
		_set_status("Energy Core recovered (+%d CR)." % pay)
	elif roll < 70.0 + skill * 0.2:
		GameState.add_item("scrap_metal")
		GameState.add_item("scrap_metal")
		var pay := int(round((8.0 + skill * 0.1) * GameState.credit_multiplier()))
		GameState.credits += pay
		_set_status("Salvage haul: Scrap Metal x2 and %d CR." % pay)
	else:
		_set_status("The node is stripped slag. Salvage & Mining still ticks.")
	if GameState.skill_value("Cyber-Engineering") > 0.0:
		GameState.try_gain_skill("Cyber-Engineering")
	SaveManager.autosave()
	hud.refresh()


func _update_prompt() -> void:
	for npc in npc_nodes:
		if player.position.distance_to(npc["node"].position) <= INTERACT_RANGE:
			prompt_label.text = "E / A  talk to %s" % str(npc["data"].get("name", "NPC"))
			return
	for salvage in zone.nodes:
		if player.position.distance_to(Iso.tile_to_world(salvage["tile"])) <= INTERACT_RANGE:
			prompt_label.text = "E / A  work salvage / mining node"
			return
	for enemy in enemy_nodes:
		if player.position.distance_to(enemy["node"].position) <= INTERACT_RANGE + 10.0:
			prompt_label.text = "Engage hostile — tactical combat"
			return
	prompt_label.text = "Click / tap to walk   ·   WASD / stick   ·   E / A interact"


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text
	if hud:
		hud.refresh()
	if dialogue:
		dialogue.refresh()


func _to_title() -> void:
	get_tree().get_first_node_in_group("main").show_title()


func debug_nudge(dir: Vector2, steps: int = 8) -> void:
	for _i in steps:
		_try_move(dir.normalized() * 10.0)


func debug_interact(npc_id: String) -> bool:
	for npc in npc_nodes:
		if str(npc["data"].get("id", "")) == npc_id:
			player.position = npc["node"].position + Vector2(8, 8)
			_open_npc(npc_id)
			return dialogue.visible
	return false


func debug_player_pos() -> Vector2:
	return player.position
