extends Node2D

var game_map: GameMap
var tiles: TileLayer
var actors_layer: Node2D
var fx_layer: Node2D
var ceiling_layer: Node2D
var ceiling_sprites: Array = []
var camera: Camera2D
var hud: GameHUD
var dialogue: DialogueOverlay
var player_actor: ActorSprite
var player_tile: Vector2i = Vector2i.ZERO
var npcs: Array = []
var enemies: Array = []
var props: Array = []
var buildings: Array = []
var loot_piles: Array = []
var path: Array[Vector2i] = []
var busy: bool = false
var pending_ability: String = ""
var status_label: Label
var threat_label: Label
var turn_label: Label
var floaters: Array = []
var turrets: Array = []
var clouds: Array = []
var instant: bool = false
var overview_mode: bool = false
var _wander_t: float = 0.0


func _ready() -> void:
	add_to_group("free_roam")
	add_to_group("world")
	instant = DisplayServer.get_name() == "headless"
	game_map = GameMap.new()
	var start_zone := GameState.world_zone if not GameState.world_zone.is_empty() else "station"
	game_map.build(start_zone)
	_build_world()
	_build_ui()
	_spawn_player()
	_spawn_contents()
	_refresh_vision()
	GameState.discover_zone(game_map.zone_id)
	if not GameState.intro_seen and game_map.zone_id == "station":
		GameState.intro_seen = true
	_set_status("%s. Click a tile to path, bump a foe to strike, talk with E / F." % GameData.ZONE_TITLES.get(game_map.zone_id, game_map.zone_id))
	SaveManager.autosave()


func _build_world() -> void:
	RenderingServer.set_default_clear_color(Color("14181e") if game_map.zone_id == "station" else Color("06070a"))
	var ambient := CanvasModulate.new()
	if game_map.zone_id == "station":
		ambient.color = Color(0.42, 0.46, 0.52)
	else:
		ambient.color = Color(0.58, 0.54, 0.50)
	add_child(ambient)
	if game_map.zone_id == "station":
		_spawn_hull_backdrop()
	tiles = TileLayer.new()
	tiles.z_index = -10
	add_child(tiles)
	tiles.setup(game_map)
	fx_layer = Node2D.new()
	fx_layer.z_index = 4
	add_child(fx_layer)
	actors_layer = Node2D.new()
	actors_layer.y_sort_enabled = true
	add_child(actors_layer)
	for front in tiles.wall_fronts:
		actors_layer.add_child(front)
	_spawn_buildings()
	_spawn_ceiling()
	_spawn_map_lights()
	camera = Camera2D.new()
	camera.zoom = Vector2(1.0, 1.0)
	camera.position_smoothing_enabled = not instant
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = game_map.width * Grid.TILE
	camera.limit_bottom = game_map.height * Grid.TILE
	camera.limit_smoothed = true
	add_child(camera)
	camera.make_current()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = GameHUD.new()
	layer.add_child(hud)
	hud.world = self
	hud.request_title.connect(_to_title)
	hud.status_text.connect(_set_status)
	hud.request_wait.connect(func() -> void: _player_wait())
	hud.request_rest.connect(func() -> void: _player_rest())
	hud.request_hotbar.connect(_use_hotbar)
	hud.request_swap.connect(_swap_loadout)
	GameState.message.connect(_set_status)
	status_label = UIKit.label("", 12, UIKit.AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	status_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	status_label.offset_left = -300
	status_label.offset_right = 300
	status_label.offset_top = 4
	status_label.offset_bottom = 36
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(status_label)
	threat_label = UIKit.label("Calm", 12, UIKit.OK, HORIZONTAL_ALIGNMENT_RIGHT)
	threat_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	threat_label.offset_left = -220
	threat_label.offset_right = -10
	threat_label.offset_top = 8
	threat_label.offset_bottom = 26
	threat_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(threat_label)
	turn_label = UIKit.label("Turn 0", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	turn_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	turn_label.offset_left = -220
	turn_label.offset_right = -10
	turn_label.offset_top = 26
	turn_label.offset_bottom = 42
	turn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(turn_label)
	dialogue = DialogueOverlay.new()
	layer.add_child(dialogue)
	dialogue.closed.connect(_on_dialogue_closed)
	dialogue.request_zone.connect(change_zone)
	dialogue.status_text.connect(_set_status)


func _spawn_player() -> void:
	player_actor = ActorSprite.new()
	actors_layer.add_child(player_actor)
	player_actor.setup(GameState.player_sprite if GameState.player_sprite != "" else "imperial_knight", GameData.HUMANOID_HEIGHT)
	player_tile = game_map.spawn
	if GameState.player_tx > 0 or GameState.player_ty > 0:
		var saved := Vector2i(GameState.player_tx, GameState.player_ty)
		if game_map.is_walkable(saved):
			player_tile = saved
	player_actor.position = Grid.tile_to_world(player_tile)
	camera.position = player_actor.position


func _spawn_contents() -> void:
	npcs.clear()
	enemies.clear()
	props.clear()
	var blocked := game_map.occupant_block_tiles()
	for npc in game_map.npcs:
		var tile: Vector2i = npc["tile"]
		if str(npc.get("id", "")) == "apartment_door":
			var door := PropNode.new()
			door.position = Grid.tile_to_world(tile)
			actors_layer.add_child(door)
			door.setup("station_bulkhead_door")
			npcs.append({"data": npc, "actor": null, "tile": tile, "prop": door})
			continue
		var actor := ActorSprite.new()
		actor.position = Grid.tile_to_world(tile)
		actors_layer.add_child(actor)
		actor.setup(str(npc.get("sprite", "imperial_knight")), GameData.HUMANOID_HEIGHT)
		npcs.append({"data": npc, "actor": actor, "tile": tile})
	for enemy in game_map.enemies:
		var key := str(enemy.get("key", ""))
		if GameState.enemy_is_defeated(key):
			continue
		if str(enemy.get("id", "")) == "grelok" and GameState.grelok_defeated:
			continue
		_spawn_enemy(enemy)
	for prop in game_map.props:
		var node := PropNode.new()
		node.position = Grid.tile_to_world(prop["tile"])
		actors_layer.add_child(node)
		node.setup(str(prop.get("kind", "iron_crate")))
		if bool(prop.get("flip", false)):
			if node.sprite:
				node.sprite.flip_h = true
			if node.anim:
				node.anim.flip_h = true
		props.append({"data": prop, "node": node, "tile": prop["tile"]})
	for ship in game_map.ships:
		var node := PropNode.new()
		node.position = Grid.tile_to_world(ship["tile"])
		actors_layer.add_child(node)
		node.setup(str(ship.get("kind", "cargo_hauler")), true)
		props.append({"data": ship, "node": node, "tile": ship["tile"], "ship": true})
	for container in game_map.containers:
		var node := PropNode.new()
		node.position = Grid.tile_to_world(container["tile"])
		actors_layer.add_child(node)
		node.setup("locked_footlocker")
		props.append({"data": container, "node": node, "tile": container["tile"], "container": true})
	for salvage in game_map.nodes:
		var node := PropNode.new()
		node.position = Grid.tile_to_world(salvage["tile"])
		actors_layer.add_child(node)
		node.setup("arid_energy_core_node" if game_map.zone_id == "frontier" else "iron_crate")
		props.append({"data": salvage, "node": node, "tile": salvage["tile"], "salvage": true})
	blocked.clear()


func _spawn_hull_backdrop() -> void:
	var hull := Sprite2D.new()
	hull.texture = load("res://assets/environments/station/walls/station_wall_top.png")
	hull.centered = false
	hull.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hull.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	hull.region_enabled = true
	var pad := float(Grid.TILE) * 6.0
	var map_w := float(game_map.width * Grid.TILE)
	var map_h := float(game_map.height * Grid.TILE)
	hull.region_rect = Rect2(0, 0, map_w + pad * 2.0, map_h + pad * 2.0)
	hull.position = Vector2(-pad, -pad)
	hull.modulate = Color(0.28, 0.31, 0.36, 1)
	hull.z_index = -40
	add_child(hull)


func _spawn_ceiling() -> void:
	ceiling_sprites.clear()
	if ceiling_layer != null and is_instance_valid(ceiling_layer):
		ceiling_layer.queue_free()
	ceiling_layer = Node2D.new()
	ceiling_layer.z_index = 8
	ceiling_layer.z_as_relative = false
	add_child(ceiling_layer)
	if game_map.zone_id != "station":
		return
	for item in game_map.ceiling:
		var kind := str(item.get("kind", ""))
		var path := GameData.sprite_path(kind)
		var tex: Texture2D = load(path)
		if tex == null:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = true
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var tile: Vector2i = item.get("tile", Vector2i.ZERO)
		sprite.position = Grid.tile_to_world(tile) + Vector2(0, -28)
		var span := float(item.get("span", 6.0)) * float(Grid.TILE)
		var scale := span / maxf(float(tex.get_width()), 1.0)
		sprite.scale = Vector2(scale, scale)
		sprite.modulate = Color(1, 1, 1, 0.94)
		sprite.set_meta("ceiling_kind", kind)
		ceiling_layer.add_child(sprite)
		ceiling_sprites.append(sprite)


func _fade_ceiling() -> void:
	if ceiling_sprites.is_empty() or player_actor == null:
		return
	for sprite in ceiling_sprites:
		if sprite == null or not is_instance_valid(sprite):
			continue
		var kind := str(sprite.get_meta("ceiling_kind", ""))
		var alpha := 0.72
		if kind == "ceiling_light_strip":
			# A faded strip loses its housing and reads as a floating white streak.
			# Keep the fixture solid, and hide it only while it would cover the player.
			alpha = 0.94
			if not overview_mode:
				var light_dist: float = sprite.position.distance_to(player_actor.position)
				if light_dist < 220.0:
					alpha = 0.0
		elif not overview_mode:
			var dist: float = sprite.position.distance_to(player_actor.position)
			if dist < 120.0:
				alpha = 0.08
			elif dist < 210.0:
				alpha = 0.26
			else:
				alpha = 0.70
		sprite.modulate.a = alpha


func _spawn_buildings() -> void:
	buildings.clear()
	for data in game_map.buildings:
		var node := BuildingNode.new()
		actors_layer.add_child(node)
		node.setup(data)
		buildings.append(node)


func _refresh_buildings() -> void:
	var open_id := ""
	for node in buildings:
		if node == null or not is_instance_valid(node):
			continue
		var inside: bool = node.contains_tile(player_tile) and not bool(node.data.get("open", false))
		if inside and not overview_mode:
			open_id = str(node.data.get("id", ""))
		node.set_cutaway(inside)
		node.z_index = -8 if inside else 0
		node.z_as_relative = true
		var origin: Vector2i = node.data.get("origin", Vector2i.ZERO)
		var size: Vector2i = node.data.get("size", Vector2i(1, 1))
		var seen := false
		var lit := false
		for y in range(origin.y, origin.y + size.y):
			for x in range(origin.x, origin.x + size.x):
				var tile := Vector2i(x, y)
				if tiles.is_explored(tile):
					seen = true
				if tiles.is_visible_tile(tile):
					lit = true
		node.visible = seen or overview_mode or game_map.zone_id != "station"
		if lit or overview_mode:
			node.modulate = Color.WHITE
		elif seen:
			node.modulate = Color(0.55, 0.54, 0.52)
		else:
			node.modulate = Color(0.08, 0.09, 0.12)
	if tiles:
		tiles.set_station_interior_view(open_id)


func debug_warp(tile: Vector2i) -> void:
	if not game_map.is_walkable(tile):
		return
	player_tile = tile
	player_actor.position = Grid.tile_to_world(tile)
	camera.position = player_actor.position
	_refresh_vision()


func debug_reveal_map() -> void:
	for y in game_map.height:
		for x in game_map.width:
			var tile := Vector2i(x, y)
			tiles.explored[tile] = true
			tiles.visible_tiles[tile] = true
	tiles.refresh_fow()
	_refresh_buildings()
	for npc in npcs:
		if npc.get("actor"):
			npc["actor"].visible = true
		elif npc.get("prop"):
			npc["prop"].visible = true
	for prop in props:
		if prop.get("node"):
			prop["node"].visible = true
			prop["node"].modulate = Color.WHITE
	for node in buildings:
		node.visible = true
		node.modulate = Color.WHITE


func debug_overview() -> void:
	overview_mode = true
	debug_reveal_map()
	camera.position_smoothing_enabled = false
	if hud:
		hud.visible = false
	var layer := hud.get_parent() if hud else null
	if layer:
		layer.visible = false
	if status_label:
		status_label.visible = false
	if threat_label:
		threat_label.visible = false
	if turn_label:
		turn_label.visible = false
	var map_w := float(game_map.width * Grid.TILE)
	var map_h := float(game_map.height * Grid.TILE)
	var zoom := minf(1280.0 / map_w, 720.0 / map_h) * 0.96
	camera.zoom = Vector2(zoom, zoom)
	camera.position = Vector2(map_w * 0.5, map_h * 0.5)
	camera.limit_smoothed = false
	camera.limit_left = -100000
	camera.limit_top = -100000
	camera.limit_right = 100000
	camera.limit_bottom = 100000
	if dialogue:
		dialogue.hide_dialogue()


func _spawn_enemy(enemy: Dictionary) -> void:
	var data: Dictionary = GameData.ENEMIES.get(str(enemy.get("id", "")), GameData.ENEMIES["brute_raider"]).duplicate(true)
	var actor := ActorSprite.new()
	var tile: Vector2i = enemy["tile"]
	actor.position = Grid.tile_to_world(tile)
	actors_layer.add_child(actor)
	var sprite_key := str(data.get("sprite", "brute_raider"))
	var tall := sprite_key in ["warlord_grelok", "mutant_brute", "brute_raider", "brute_hexer", "spore_beast"] or bool(data.get("boss", false))
	actor.setup(sprite_key, GameData.BRUTE_HEIGHT if tall else GameData.HUMANOID_HEIGHT)
	enemies.append({
		"data": enemy,
		"stats": data,
		"actor": actor,
		"tile": tile,
		"home": tile,
		"hp": float(data.get("hp", 30)),
		"max_hp": float(data.get("hp", 30)),
		"state": "unaware",
		"alert_tile": tile,
		"alive": true,
		"daze": 0,
	})


func _process(_delta: float) -> void:
	if camera and player_actor and not overview_mode:
		camera.position = player_actor.position
	_update_floaters(_delta)
	_wander_ambient(_delta)
	_fade_ceiling()
	if tiles:
		var mouse_tile := Grid.world_to_tile(get_global_mouse_position())
		tiles.set_hover(mouse_tile, _hover_kind(mouse_tile))
		_refresh_enemy_intent()
		_update_citadel_gate()
	_refresh_threat()
	if turn_label:
		turn_label.text = "%s  ·  Turn %d" % [GameData.ZONE_TITLES.get(game_map.zone_id, game_map.zone_id), GameState.world_turn]
	var covered := hud != null and hud.overlay != null and hud.overlay.visible
	if status_label:
		status_label.visible = not covered
	if threat_label:
		threat_label.visible = not covered
	if turn_label:
		turn_label.visible = not covered


func _unhandled_input(event: InputEvent) -> void:
	if dialogue.visible:
		if event.is_action_pressed("cancel_action"):
			dialogue.hide_dialogue()
			get_viewport().set_input_as_handled()
		return
	if hud and hud.overlay and hud.overlay.visible:
		return
	if busy:
		return
	if event.is_action_pressed("wait_turn"):
		_player_wait()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("rest_action"):
		_player_rest()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("swap_loadout"):
		_swap_loadout()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		_interact_nearest()
		get_viewport().set_input_as_handled()
		return
	for i in 9:
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			_use_hotbar(i)
			get_viewport().set_input_as_handled()
			return
	var step := Vector2i.ZERO
	if event.is_action_pressed("move_left"):
		step = Vector2i(-1, 0)
	elif event.is_action_pressed("move_right"):
		step = Vector2i(1, 0)
	elif event.is_action_pressed("move_up"):
		step = Vector2i(0, -1)
	elif event.is_action_pressed("move_down"):
		step = Vector2i(0, 1)
	elif event.is_action_pressed("diag_nw"):
		step = Vector2i(-1, -1)
	elif event.is_action_pressed("diag_ne"):
		step = Vector2i(1, -1)
	elif event.is_action_pressed("diag_sw"):
		step = Vector2i(-1, 1)
	elif event.is_action_pressed("diag_se"):
		step = Vector2i(1, 1)
	if step != Vector2i.ZERO:
		path.clear()
		_try_step(step)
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
	_handle_click(Grid.world_to_tile(world))
	get_viewport().set_input_as_handled()


func _handle_click(tile: Vector2i) -> void:
	if pending_ability != "":
		_resolve_ability(pending_ability, tile)
		pending_ability = ""
		return
	var foe := _enemy_at(tile)
	if not foe.is_empty() and Grid.chebyshev(player_tile, tile) <= maxi(1, GameState.weapon_range()):
		_player_attack(foe)
		return
	if _interact_tile(tile):
		return
	_begin_path(tile)


func _begin_path(goal: Vector2i) -> void:
	if not game_map.in_bounds(goal):
		return
	if not _can_stand(goal) and goal != player_tile:
		goal = _nearest_stand(goal)
	path = Grid.astar(player_tile, goal, func(t: Vector2i) -> bool: return _can_stand(t) or t == player_tile)
	_continue_path()


func _continue_path() -> void:
	if path.is_empty() or busy:
		return
	if _hostile_in_los():
		path.clear()
		_set_status("A hostile has you in sight. Pathing halted.")
		return
	var nxt: Vector2i = path[0]
	path.pop_front()
	var delta := nxt - player_tile
	_try_step(delta, true)


func _try_step(delta: Vector2i, from_path: bool = false) -> void:
	if GameState.daze > 0:
		_set_status("You are dazed and lose the beat.")
		_end_player_turn()
		return
	var dest := player_tile + delta
	var foe := _enemy_at(dest)
	if not foe.is_empty():
		_player_attack(foe)
		return
	if _npc_at(dest) != null or _interactable_at(dest):
		_interact_tile(dest)
		return
	if not _can_stand(dest):
		if not from_path:
			_set_status("Blocked.")
		path.clear()
		return
	_move_player(dest, from_path)


func _move_player(dest: Vector2i, from_path: bool) -> void:
	busy = true
	player_actor.face_toward(Grid.tile_to_world(dest) - player_actor.position)
	if instant:
		player_actor.position = Grid.tile_to_world(dest)
	else:
		await player_actor.play_walk_to(Grid.tile_to_world(dest))
	player_tile = dest
	GameState.remember_world(game_map.zone_id, player_actor.position, player_tile)
	_check_portal()
	var extra := GameState.move_turn_cost()
	_end_player_turn()
	if extra > 1:
		_end_player_turn()
	busy = false
	if from_path and not path.is_empty() and not _hostile_in_los():
		_continue_path()
	elif _hostile_in_los():
		path.clear()


func _player_attack(foe: Dictionary) -> void:
	busy = true
	path.clear()
	var dist := Grid.chebyshev(player_tile, foe["tile"])
	if dist > GameState.weapon_range():
		_set_status("Out of range.")
		busy = false
		return
	if dist > 1 and not tiles.is_visible_tile(foe["tile"]):
		_set_status("No line of sight.")
		busy = false
		return
	if GameState.weapon_class() == "wand" and dist > 1:
		if not instant:
			await player_actor.play_cast()
		_spawn_fx("arc_beam", player_actor.position, foe["actor"].position)
	else:
		if not instant:
			await player_actor.play_attack(foe["actor"].position)
			_spawn_fx("slash", player_actor.position, foe["actor"].position)
	var hit := randf() <= GameState.accuracy() or instant
	if hit:
		var dmg := GameState.weapon_damage() * GameState.damage_multiplier()
		if GameState.cloak_turns > 0:
			dmg *= 1.45
			GameState.cloak_turns = 0
		_hurt_enemy(foe, dmg, true)
	else:
		_float("Miss", foe["actor"].position, UIKit.MUTED)
	_end_player_turn()
	busy = false


func _use_hotbar(index: int) -> void:
	if busy or index < 0 or index >= GameState.hotbar.size():
		return
	var ability_id := str(GameState.hotbar[index])
	if ability_id.is_empty():
		return
	var data: Dictionary = GameData.ability_data(ability_id)
	if data.is_empty():
		return
	if not GameState.learned_abilities.has(ability_id):
		_set_status("%s is not learned." % str(data.get("name", ability_id)))
		return
	if GameState.cooldown_of(ability_id) > 0:
		_set_status("%s is cooling down." % str(data.get("name", ability_id)))
		return
	var cost := GameState.energy_cost(int(data.get("energy", data.get("cost", 0))))
	if GameState.mana < float(cost):
		_set_status("Not enough energy.")
		return
	var need := str(data.get("weapon", ""))
	if need == "wand" and not GameState.has_wand():
		_set_status("That art needs a wand or arc staff.")
		return
	if need == "shield" and str(GameState.equipment.get("off_hand", "")).is_empty():
		_set_status("Shield abilities need a shield in the off hand.")
		return
	if not need.is_empty() and need != "wand" and need != "shield":
		var held := Stoneshard.weapon_tree_for(GameState.weapon_class())
		if held != str(data.get("tree", "")):
			_set_status("%s needs its matching weapon." % str(data.get("name", ability_id)))
			return
	var rng := int(data.get("range", 0))
	if rng <= 0:
		_resolve_ability(ability_id, player_tile)
	else:
		pending_ability = ability_id
		_set_status("Choose a target tile for %s." % str(data.get("name", ability_id)))


func _resolve_ability(ability_id: String, tile: Vector2i) -> void:
	var data: Dictionary = GameData.ability_data(ability_id)
	if data.is_empty():
		return
	busy = true
	var cost := GameState.energy_cost(int(data.get("energy", data.get("cost", 0))))
	GameState.mana = maxf(0.0, GameState.mana - float(cost))
	GameState.set_cooldown(ability_id, int(data.get("cooldown", 0)))
	if GameState.roll_backfire(ability_id):
		var backlash := float(cost)
		GameState.apply_hit(backlash, "torso", false)
		_float("Backfire", player_actor.position, UIKit.DANGER)
		_set_status("%s backfires." % str(data.get("name", ability_id)))
		_end_player_turn()
		busy = false
		if hud:
			hud.refresh()
		return
	if not instant:
		await player_actor.play_cast()
	_spawn_fx(str(data.get("icon", ability_id)), player_actor.position, Grid.tile_to_world(tile))
	var power := GameState.spell_damage(float(data.get("damage", 10)), str(data.get("tree", "")))
	if not bool(data.get("magic", false)):
		power = maxf(float(data.get("damage", 8)), GameState.weapon_damage() * 0.85)
	match str(data.get("effect", ability_id)):
		"knockback":
			_ability_knockback(tile)
		"cleave":
			_ability_cleave()
		"chain":
			_ability_chain_power(tile, power)
		"beam":
			_ability_beam_power(tile, power)
		"bolt", "strike":
			_ability_hit_tile(tile, power)
		"shield":
			GameState.shield_turns = 4
			_set_status("Shield raised.")
		"cone":
			_ability_cone(tile, power, true)
		"cloud":
			clouds.append({"tile": tile, "turns": 3, "damage": power * 0.45})
			_ability_hit_tile(tile, power)
		"vortex":
			_ability_vortex(tile)
			_ability_hit_tile(tile, power)
		"cloak":
			GameState.cloak_turns = 4
			_set_status("Cloak settles.")
		"ring":
			_ability_ring(player_tile, maxi(1, int(data.get("range", 1))), power)
		"turret":
			turrets.append({"tile": tile, "turns": 6})
			_set_status("Auto-turret deployed.")
		"heal":
			var heal := 18.0 + float(GameState.derived_stats().get("healing_efficiency", 100.0)) * 0.06
			GameState.hp = minf(GameState.max_hp(), GameState.hp + heal)
			GameState.pain = maxf(0.0, GameState.pain - 12.0)
			_float("+HP", player_actor.position, UIKit.OK)
		"buff":
			GameState.shield_turns = maxi(GameState.shield_turns, 2)
			_set_status("%s takes hold." % str(data.get("name", ability_id)))
		_:
			_ability_hit_tile(tile, power)
	_end_player_turn()
	busy = false
	if hud:
		hud.refresh()


func _ability_knockback(tile: Vector2i) -> void:
	var foe := _enemy_at(tile)
	if foe.is_empty() or Grid.chebyshev(player_tile, tile) > 1:
		_set_status("No adjacent foe to slam.")
		return
	var dir: Vector2i = tile - player_tile
	if dir == Vector2i.ZERO:
		dir = Vector2i(1, 0)
	dir = Vector2i(signi(dir.x), signi(dir.y))
	var dest: Vector2i = tile + dir
	_hurt_enemy(foe, GameState.weapon_damage() + 4.0, true)
	if _can_stand(dest) and _enemy_at(dest).is_empty():
		foe["tile"] = dest
		foe["actor"].position = Grid.tile_to_world(dest)
	else:
		foe["daze"] = 2
		_hurt_enemy(foe, 8.0, false)
		if foe["actor"] and foe["actor"].has_method("play_dazed"):
			foe["actor"].play_dazed()
		_float("Slam!", foe["actor"].position, UIKit.AMBER)


func _ability_cleave() -> void:
	for foe in enemies:
		if bool(foe.get("alive", false)) and Grid.chebyshev(player_tile, foe["tile"]) == 1:
			_hurt_enemy(foe, GameState.weapon_damage() * 0.85, true)


func _ability_chain_power(tile: Vector2i, power: float) -> void:
	var first := _enemy_at(tile)
	if first.is_empty():
		first = _nearest_enemy(tile, 2)
	if first.is_empty():
		return
	_hurt_enemy(first, power, false)
	var hops := 0
	for foe in enemies:
		if hops >= 2:
			break
		if not bool(foe.get("alive", false)) or foe == first:
			continue
		if Grid.chebyshev(first["tile"], foe["tile"]) <= 3:
			_spawn_fx("chain_lightning", first["actor"].position, foe["actor"].position)
			_hurt_enemy(foe, power * 0.75, false)
			hops += 1


func _ability_beam_power(tile: Vector2i, power: float) -> void:
	var line := Grid.bresenham(player_tile, tile)
	for step in line:
		if step == player_tile:
			continue
		if game_map.blocks_los(step):
			break
		_ability_hit_tile(step, power)


func _ability_chain(tile: Vector2i) -> void:
	var first := _enemy_at(tile)
	if first.is_empty():
		first = _nearest_enemy(tile, 2)
	if first.is_empty():
		return
	_hurt_enemy(first, GameState.spell_damage(12.0, "electromancy"), false)
	var hops := 0
	for foe in enemies:
		if hops >= 2:
			break
		if not bool(foe.get("alive", false)) or foe == first:
			continue
		if Grid.chebyshev(first["tile"], foe["tile"]) <= 3:
			_spawn_fx("chain_lightning", first["actor"].position, foe["actor"].position)
			_hurt_enemy(foe, 10.0, false)
			hops += 1


func _ability_beam(tile: Vector2i) -> void:
	var line := Grid.bresenham(player_tile, tile)
	for step in line:
		if step == player_tile:
			continue
		if game_map.blocks_los(step):
			break
		_ability_hit_tile(step, GameState.spell_damage(11.0, "electromancy"))


func _ability_cone(tile: Vector2i, dmg: float, pain: bool) -> void:
	var dir: Vector2i = tile - player_tile
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		var d: Vector2i = foe["tile"] - player_tile
		if Grid.chebyshev(player_tile, foe["tile"]) <= 3 and signi(d.x) == signi(dir.x) and signi(d.y) == signi(dir.y):
			_hurt_enemy(foe, dmg, true)
			if pain:
				GameState.pain += 0.0


func _ability_vortex(tile: Vector2i) -> void:
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		if Grid.chebyshev(tile, foe["tile"]) <= 2:
			_hurt_enemy(foe, 11.0, false)
			var foe_tile: Vector2i = foe["tile"]
			var pull: Vector2i = tile - foe_tile
			var dest: Vector2i = foe["tile"] + Vector2i(signi(pull.x), signi(pull.y))
			if _can_stand(dest) and _enemy_at(dest).is_empty() and dest != player_tile:
				foe["tile"] = dest
				foe["actor"].position = Grid.tile_to_world(dest)


func _ability_ring(center: Vector2i, radius: int, dmg: float) -> void:
	for foe in enemies:
		if bool(foe.get("alive", false)) and Grid.chebyshev(center, foe["tile"]) <= radius and foe["tile"] != center:
			_hurt_enemy(foe, dmg, false)


func _ability_knock_ring() -> void:
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		if Grid.chebyshev(player_tile, foe["tile"]) == 1:
			var dir: Vector2i = foe["tile"] - player_tile
			var dest: Vector2i = foe["tile"] + Vector2i(signi(dir.x), signi(dir.y))
			if _can_stand(dest) and _enemy_at(dest).is_empty():
				foe["tile"] = dest
				foe["actor"].position = Grid.tile_to_world(dest)
			else:
				foe["daze"] = 2
				if foe["actor"] and foe["actor"].has_method("play_dazed"):
					foe["actor"].play_dazed()
				_hurt_enemy(foe, 6.0, false)


func _ability_hit_tile(tile: Vector2i, dmg: float) -> void:
	var foe := _enemy_at(tile)
	if not foe.is_empty():
		_hurt_enemy(foe, dmg, false)


func _hurt_enemy(foe: Dictionary, dmg: float, slash: bool) -> void:
	if foe.is_empty() or not bool(foe.get("alive", false)):
		return
	foe["hp"] = float(foe["hp"]) - dmg
	foe["state"] = "hostile"
	if foe["actor"]:
		foe["actor"].set_alert("hostile")
		foe["actor"].play_hit(player_actor.position)
	_float("-%d" % int(round(dmg)), foe["actor"].position, UIKit.DANGER)
	if slash and randf() < 0.3:
		_float("Bleed", foe["actor"].position + Vector2(0, -12), UIKit.HP)
	if float(foe["hp"]) <= 0.0:
		_kill_enemy(foe)


func _kill_enemy(foe: Dictionary) -> void:
	foe["alive"] = false
	var key := str(foe["data"].get("key", ""))
	GameState.mark_enemy_defeated(key)
	var encounter := str(foe["data"].get("encounter", ""))
	var credits := int(round(float(foe["stats"].get("credits", 8)) * GameState.credit_multiplier()))
	GameState.credits += credits
	GameState.add_item("scrap_metal")
	var xp_gain := int(foe["stats"].get("xp", 28))
	if bool(foe["stats"].get("boss", false)):
		xp_gain = 220
	GameState.gain_xp(xp_gain, str(foe["stats"].get("name", "Kill")))
	if randf() < 0.25:
		GameState.add_item("bandage")
	if randf() < 0.08:
		var trees: Array = Stoneshard.TREES.keys()
		var tree_id := str(trees[randi() % trees.size()])
		GameState.add_item(Stoneshard.slate_id(tree_id))
		_set_status("A data slate dropped.")
	loot_piles.append({"tile": foe["tile"], "credits": credits})
	_float("+%d CR" % credits, foe["actor"].position, UIKit.AMBER)
	if not instant and foe["actor"]:
		foe["actor"].play_death()
	elif foe["actor"]:
		foe["actor"].visible = false
	_check_encounter_clear(encounter)
	if game_map.zone_id == "zuno" and randf() < 0.22:
		GameState.add_item("zuno_slag_greatsword")
		_set_status("Zuno slag greatsword recovered.")
	GameState.changed.emit()


func _check_encounter_clear(encounter: String) -> void:
	if encounter.is_empty() or encounter == "fauna":
		return
	for foe in enemies:
		if bool(foe.get("alive", false)) and str(foe["data"].get("encounter", "")) == encounter:
			return
	GameState.note_combat_victory(encounter)


func _player_wait() -> void:
	if busy:
		return
	path.clear()
	_end_player_turn()


func _player_rest() -> void:
	if busy:
		return
	if _hostile_nearby(8):
		_set_status("Cannot rest while hostiles are near.")
		return
	_set_status(GameState.rest_until_healed())
	if hud:
		hud.refresh()


func _swap_loadout() -> void:
	_set_status(GameState.swap_loadout())
	if hud:
		hud.refresh()


func _end_player_turn() -> void:
	_tick_hazards()
	var notes := GameState.tick_body()
	for note in notes:
		_float(str(note), player_actor.position, UIKit.HP)
	_enemy_turns()
	_turret_turns()
	_refresh_vision()
	if GameState.hp <= 0.0:
		_player_died()
	if hud:
		hud.refresh()
	SaveManager.autosave()


func _tick_hazards() -> void:
	for i in range(clouds.size() - 1, -1, -1):
		var cloud: Dictionary = clouds[i]
		cloud["turns"] = int(cloud["turns"]) - 1
		_ability_hit_tile(cloud["tile"], float(cloud.get("damage", 5.0)))
		if player_tile == cloud["tile"]:
			GameState.apply_hit(float(cloud.get("damage", 5.0)), "torso", false)
		if int(cloud["turns"]) <= 0:
			clouds.remove_at(i)
	for i in range(turrets.size() - 1, -1, -1):
		turrets[i]["turns"] = int(turrets[i]["turns"]) - 1
		if int(turrets[i]["turns"]) <= 0:
			turrets.remove_at(i)


func _turret_turns() -> void:
	for turret in turrets:
		var best := _nearest_enemy(turret["tile"], 5)
		if best.is_empty():
			continue
		_spawn_fx("auto_turret", Grid.tile_to_world(turret["tile"]), best["actor"].position)
		_hurt_enemy(best, 8.0, false)


func _enemy_turns() -> void:
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		if int(foe.get("daze", 0)) > 0:
			foe["daze"] = int(foe["daze"]) - 1
			if foe["actor"] and foe["actor"].has_method("play_dazed"):
				foe["actor"].play_dazed()
			continue
		_update_awareness(foe)
		var state := str(foe.get("state", "unaware"))
		if state == "unaware":
			_patrol(foe)
		elif state == "alert":
			_investigate(foe)
		else:
			_hostile_act(foe)


func _update_awareness(foe: Dictionary) -> void:
	var vision := int(foe["stats"].get("vision", 6))
	if GameState.cloak_turns > 0:
		vision = maxi(2, vision - 3)
	var sees := Grid.chebyshev(foe["tile"], player_tile) <= vision and Grid.has_los(foe["tile"], player_tile, func(t: Vector2i) -> bool: return game_map.blocks_los(t))
	if sees:
		foe["state"] = "hostile"
		foe["alert_tile"] = player_tile
		if foe["actor"]:
			foe["actor"].set_alert("hostile")
	elif str(foe.get("state", "")) == "hostile":
		foe["state"] = "alert"
		if foe["actor"]:
			foe["actor"].set_alert("alert")
	elif str(foe.get("state", "")) == "alert" and foe["tile"] == foe.get("alert_tile", foe["tile"]):
		foe["state"] = "unaware"
		if foe["actor"]:
			foe["actor"].set_alert("unaware")


func _patrol(foe: Dictionary) -> void:
	if randf() > 0.45:
		return
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	dirs.shuffle()
	for d in dirs:
		var dest: Vector2i = foe["tile"] + d
		if Grid.chebyshev(dest, foe["home"]) <= 3 and _enemy_can_stand(dest):
			_move_enemy(foe, dest)
			return


func _investigate(foe: Dictionary) -> void:
	var goal: Vector2i = foe.get("alert_tile", foe["home"])
	_step_enemy_toward(foe, goal)


func _hostile_act(foe: Dictionary) -> void:
	var dist := Grid.chebyshev(foe["tile"], player_tile)
	var reach := int(foe["stats"].get("attack_range", 1))
	if float(foe["hp"]) < float(foe["max_hp"]) * 0.25 and not bool(foe["stats"].get("boss", false)):
		if randf() < 0.4:
			_step_enemy_toward(foe, foe["home"])
			return
	if dist <= reach and Grid.has_los(foe["tile"], player_tile, func(t: Vector2i) -> bool: return game_map.blocks_los(t)):
		_enemy_attack(foe)
		return
	_step_enemy_toward(foe, player_tile)


func _enemy_attack(foe: Dictionary) -> void:
	if foe["actor"] and not instant:
		if bool(foe["stats"].get("caster", false)):
			foe["actor"].play_cast()
			var bolt := "grelok_dark_bolt" if str(foe["stats"].get("sprite", "")) == "warlord_grelok" else ("arc_beam" if str(foe["stats"].get("sprite", "")) != "brute_hexer" else "void_vortex")
			_spawn_fx(bolt, foe["actor"].position, player_actor.position)
		else:
			foe["actor"].play_attack(player_actor.position)
			_spawn_fx("slash", foe["actor"].position, player_actor.position)
	var dmg := float(foe["stats"].get("damage", 8))
	var result := GameState.apply_hit(dmg, "", not bool(foe["stats"].get("caster", false)))
	player_actor.play_hit(foe["actor"].position)
	_float("-%d" % int(round(float(result.get("damage", dmg)))), player_actor.position, UIKit.DANGER)
	for effect in result.get("effects", []):
		_float(str(effect), player_actor.position + Vector2(0, -14), UIKit.AMBER)


func _step_enemy_toward(foe: Dictionary, goal: Vector2i) -> void:
	var path_e := Grid.astar(foe["tile"], goal, func(t: Vector2i) -> bool: return _enemy_can_stand(t) or t == goal, 200)
	if path_e.is_empty():
		return
	var nxt: Vector2i = path_e[0]
	if nxt == player_tile:
		return
	if _enemy_can_stand(nxt):
		_move_enemy(foe, nxt)


func _move_enemy(foe: Dictionary, dest: Vector2i) -> void:
	foe["tile"] = dest
	if foe["actor"]:
		foe["actor"].face_toward(Grid.tile_to_world(dest) - foe["actor"].position)
		if instant:
			foe["actor"].position = Grid.tile_to_world(dest)
		else:
			foe["actor"].play_walk_to(Grid.tile_to_world(dest))


func _refresh_vision() -> void:
	var radius := GameData.VISION
	if str(GameState.equipment.get("backpack", "")) == "glow_backpack":
		radius += 1
	tiles.compute_vision(player_tile, radius)
	_refresh_buildings()
	for npc in npcs:
		var vis := tiles.is_visible_tile(npc["tile"]) or tiles.is_explored(npc["tile"])
		if npc.get("actor"):
			npc["actor"].visible = tiles.is_visible_tile(npc["tile"])
		elif npc.get("prop"):
			npc["prop"].visible = vis
	for foe in enemies:
		if foe.get("actor"):
			foe["actor"].visible = bool(foe.get("alive", false)) and tiles.is_visible_tile(foe["tile"])
	for prop in props:
		if prop.get("node"):
			prop["node"].visible = tiles.is_explored(prop["tile"])
			prop["node"].modulate = Color.WHITE if tiles.is_visible_tile(prop["tile"]) else Color(0.4, 0.38, 0.36)


func _refresh_threat() -> void:
	if threat_label == null:
		return
	var hostile := 0
	var alert := 0
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		if str(foe.get("state", "")) == "hostile":
			hostile += 1
		elif str(foe.get("state", "")) == "alert":
			alert += 1
	if hostile > 0:
		threat_label.text = "THREAT  ! x%d" % hostile
		threat_label.add_theme_color_override("font_color", UIKit.DANGER)
	elif alert > 0:
		threat_label.text = "ALERT  ? x%d" % alert
		threat_label.add_theme_color_override("font_color", UIKit.AMBER)
	else:
		threat_label.text = "Calm"
		threat_label.add_theme_color_override("font_color", UIKit.OK)


func _interact_nearest() -> void:
	for d in Grid.neighbors8(player_tile) + [player_tile]:
		if _interact_tile(d):
			return
	_set_status("Nothing in reach.")


func _interact_tile(tile: Vector2i) -> bool:
	if Grid.chebyshev(player_tile, tile) > 1 and tile != player_tile:
		if _npc_at(tile) != null or _interactable_at(tile):
			_begin_path(tile)
			return true
		return false
	var npc = _npc_at(tile)
	if npc != null:
		_open_npc(str(npc["data"].get("id", "")))
		return true
	for prop in props:
		if prop["tile"] != tile:
			continue
		if bool(prop.get("salvage", false)):
			_salvage()
			return true
		if bool(prop.get("container", false)):
			_open_container(prop)
			return true
		if bool(prop.get("ship", false)):
			_open_npc("shuttle")
			return true
	if game_map.doors.has(tile):
		_set_status("The hatch cycles.")
		_end_player_turn()
		return true
	if loot_piles.size() > 0:
		for pile in loot_piles:
			if pile["tile"] == tile:
				_set_status("You gather the drop.")
				return true
	return false


func _interactable_at(tile: Vector2i) -> bool:
	for prop in props:
		if prop["tile"] == tile and (bool(prop.get("salvage", false)) or bool(prop.get("container", false)) or bool(prop.get("ship", false))):
			return true
	return game_map.doors.has(tile)


func _open_container(prop: Dictionary) -> void:
	var data: Dictionary = prop["data"]
	if bool(data.get("opened", false)):
		_set_status("The container is empty.")
		return
	data["opened"] = true
	for item_id in data.get("loot", []):
		GameState.add_item(str(item_id))
	_set_status("You loot the container.")
	_end_player_turn()


func _salvage() -> void:
	var roll := randf() * 100.0
	var perception := int(GameState.attributes.get("perception", 10))
	if roll < 18.0 + float(perception) * 0.6:
		GameState.add_item("energy_core")
		GameState.note_salvage_core()
		GameState.gain_xp(12, "Salvage")
		_set_status("Energy Core recovered.")
	elif roll < 70.0 + float(perception) * 0.4:
		GameState.add_item("scrap_metal")
		GameState.add_item("scrap_metal")
		_set_status("Salvage haul: Scrap Metal x2.")
	else:
		_set_status("The node is stripped slag.")
	_end_player_turn()


func _open_npc(id: String) -> void:
	path.clear()
	dialogue.open_npc(id)
	_set_npc_talking(id, true)


func _on_dialogue_closed() -> void:
	_set_npc_talking("", false)


func _set_npc_talking(id: String, talking: bool) -> void:
	for npc in npcs:
		if npc.get("actor") == null:
			continue
		var match_id := talking and str(npc["data"].get("id", "")) == id
		npc["actor"].set_talking(match_id)


func _check_portal() -> void:
	if not game_map.portals.has(player_tile):
		return
	var portal: Dictionary = game_map.portals[player_tile]
	if bool(portal.get("need_apartment", false)) and not GameState.apartment_owned:
		_set_status("This hatch is sealed. Buy a Personal Apartment first.")
		return
	if bool(portal.get("shuttle", false)):
		var result := GameState.travel_to_zone(str(portal.get("zone", "station")))
		_set_status(result)
		if result.begins_with("Shuttle fare"):
			return
	change_zone(str(portal.get("zone", "station")), portal.get("spawn", Vector2i(-1, -1)))


func change_zone(next_zone: String, spawn_tile: Vector2i = Vector2i(-1, -1)) -> void:
	GameState.world_zone = next_zone
	GameState.player_tx = spawn_tile.x if spawn_tile.x >= 0 else 0
	GameState.player_ty = spawn_tile.y if spawn_tile.y >= 0 else 0
	GameState.player_x = 0.0
	GameState.player_y = 0.0
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_free_roam()


func _player_died() -> void:
	GameState.defeat_penalty()
	get_tree().get_first_node_in_group("main").show_station()


func _can_stand(tile: Vector2i) -> bool:
	if not game_map.is_walkable(tile):
		return false
	if tile != player_tile and not _enemy_at(tile).is_empty():
		return false
	if _npc_at(tile) != null:
		return false
	for prop in props:
		if prop["tile"] == tile and bool(prop.get("data", {}).get("blocking", true)):
			if bool(prop.get("salvage", false)) or bool(prop.get("container", false)) or bool(prop.get("ship", false)):
				return false
			if bool(prop.get("data", {}).get("blocking", false)):
				return false
	var blocked := game_map.occupant_block_tiles()
	if blocked.has(tile):
		return false
	return true


func _enemy_can_stand(tile: Vector2i) -> bool:
	if not game_map.is_walkable(tile) or tile == player_tile:
		return false
	if not _enemy_at(tile).is_empty():
		return false
	if game_map.occupant_block_tiles().has(tile):
		return false
	return true


func _enemy_at(tile: Vector2i) -> Dictionary:
	for foe in enemies:
		if bool(foe.get("alive", false)) and foe["tile"] == tile:
			return foe
	return {}


func _wander_ambient(delta: float) -> void:
	if game_map == null or game_map.zone_id != "station" or busy:
		return
	_wander_t += delta
	if _wander_t < 1.6:
		return
	_wander_t = 0.0
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for npc in npcs:
		var data: Dictionary = npc.get("data", {})
		if not bool(data.get("wander", false)) or npc.get("actor") == null:
			continue
		if randf() > 0.45:
			continue
		var here: Vector2i = npc["tile"]
		var step: Vector2i = dirs[randi() % dirs.size()]
		var dest := here + step
		if dest == player_tile or not game_map.is_walkable(dest):
			continue
		if _npc_at(dest) != null or game_map.occupant_block_tiles().has(dest):
			continue
		npc["tile"] = dest
		data["tile"] = dest
		npc["actor"].play_walk_to(Grid.tile_to_world(dest), 0.45)


func _npc_at(tile: Vector2i):
	for npc in npcs:
		if npc["tile"] == tile:
			return npc
	return null


func _nearest_enemy(tile: Vector2i, radius: int) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 999
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		var d := Grid.chebyshev(tile, foe["tile"])
		if d <= radius and d < best_d:
			best_d = d
			best = foe
	return best


func _nearest_stand(tile: Vector2i) -> Vector2i:
	for radius in range(1, 6):
		for y in range(tile.y - radius, tile.y + radius + 1):
			for x in range(tile.x - radius, tile.x + radius + 1):
				var t := Vector2i(x, y)
				if _can_stand(t):
					return t
	return player_tile


func _open_tile_near(tile: Vector2i) -> Vector2i:
	for n in Grid.neighbors8(tile):
		if _can_stand(n):
			return n
	return tile + Vector2i(1, 0)


func _hostile_in_los() -> bool:
	for foe in enemies:
		if bool(foe.get("alive", false)) and str(foe.get("state", "")) == "hostile":
			return true
		if bool(foe.get("alive", false)):
			var vision := int(foe["stats"].get("vision", 6))
			if Grid.chebyshev(foe["tile"], player_tile) <= vision and Grid.has_los(foe["tile"], player_tile, func(t: Vector2i) -> bool: return game_map.blocks_los(t)):
				return true
	return false


func _hostile_nearby(radius: int) -> bool:
	for foe in enemies:
		if bool(foe.get("alive", false)) and Grid.chebyshev(foe["tile"], player_tile) <= radius:
			if game_map.zone_id == "station" or game_map.zone_id == "apartment":
				continue
			return true
	return false


func _spawn_map_lights() -> void:
	for light_data in game_map.lights:
		var tile: Vector2i = light_data.get("tile", Vector2i.ZERO)
		var color: Color = light_data.get("color", Color(1.0, 0.8, 0.45))
		var warm := color.b < 0.7
		var lamp := PointLight2D.new()
		lamp.texture = load(GameData.vfx_path("light_glow_warm" if warm else "light_glow_cyan"))
		lamp.color = color
		lamp.energy = 1.35
		lamp.texture_scale = 1.7
		lamp.position = Grid.tile_to_world(tile)
		add_child(lamp)
	if game_map.zone_id == "zuno":
		for tile in game_map.lava.keys():
			if int(tile.y) % 4 != 0:
				continue
			var lava_light := PointLight2D.new()
			lava_light.texture = load(GameData.vfx_path("light_glow_warm"))
			lava_light.color = Color(1.0, 0.42, 0.12)
			lava_light.energy = 0.95
			lava_light.texture_scale = 1.2
			lava_light.position = Grid.tile_to_world(tile)
			add_child(lava_light)


func _hover_kind(tile: Vector2i) -> String:
	if pending_ability != "":
		return "spell_target"
	var foe := _enemy_at(tile)
	if not foe.is_empty() and Grid.chebyshev(player_tile, tile) <= GameState.weapon_range():
		return "attack"
	if _npc_at(tile) != null or _interactable_at(tile):
		return "interact"
	return "move"


func _refresh_enemy_intent() -> void:
	if tiles == null:
		return
	var marks: Array = []
	for foe in enemies:
		if not bool(foe.get("alive", false)):
			continue
		if str(foe.get("state", "")) != "hostile":
			continue
		var reach := int(foe["stats"].get("attack_range", 1))
		if Grid.chebyshev(foe["tile"], player_tile) <= reach:
			marks.append(player_tile)
	tiles.set_intent_tiles(marks)


func _update_citadel_gate() -> void:
	if game_map.zone_id != "zuno":
		return
	for prop in props:
		if str(prop.get("data", {}).get("kind", "")) != "zuno_citadel_gate":
			continue
		var node: PropNode = prop.get("node")
		if node == null:
			continue
		var near := Grid.chebyshev(player_tile, prop["tile"]) <= 2
		if near and not bool(prop.get("opened", false)):
			prop["opened"] = true
			node.play_gate(true)
		elif not near and bool(prop.get("opened", false)):
			prop["opened"] = false
			node.play_gate(false)


func _spawn_fx(kind: String, origin: Vector2, target: Vector2) -> void:
	if instant:
		return
	var fx := CombatFx.new()
	fx_layer.add_child(fx)
	fx.burst(kind, origin, target)


func _float(text: String, at: Vector2, color: Color) -> void:
	var lab := Label.new()
	lab.text = text
	lab.position = at + Vector2(-12, -36)
	lab.add_theme_font_size_override("font_size", 13)
	lab.add_theme_color_override("font_color", color)
	lab.z_index = 20
	fx_layer.add_child(lab)
	floaters.append({"node": lab, "life": 0.8})


func _update_floaters(delta: float) -> void:
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
		f["life"] = float(f["life"]) - delta
		var node: Label = f["node"]
		node.position.y -= 18.0 * delta
		node.modulate.a = clampf(float(f["life"]) / 0.8, 0.0, 1.0)
		if float(f["life"]) <= 0.0:
			node.queue_free()
			floaters.remove_at(i)


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text
	if hud:
		hud.refresh()
	if dialogue:
		dialogue.refresh()


func _to_title() -> void:
	get_tree().get_first_node_in_group("main").show_title()


func debug_player_pos() -> Vector2:
	return player_actor.position if player_actor else Vector2.ZERO


func debug_player_tile() -> Vector2i:
	return player_tile


func debug_nudge(dir: Vector2, steps: int = 1) -> void:
	var step := Vector2i(int(signf(dir.x)), int(signf(dir.y)))
	if step == Vector2i.ZERO:
		step = Vector2i(1, 0)
	for _i in steps:
		var dest := player_tile + step
		if _can_stand(dest):
			player_tile = dest
			player_actor.position = Grid.tile_to_world(dest)
			GameState.remember_world(game_map.zone_id, player_actor.position, player_tile)
			_end_player_turn()
		else:
			var found := false
			for n in Grid.neighbors8(player_tile):
				if _can_stand(n):
					player_tile = n
					player_actor.position = Grid.tile_to_world(n)
					found = true
					_end_player_turn()
					break
			if not found:
				break
	_refresh_vision()


func debug_interact(npc_id: String) -> bool:
	for npc in npcs:
		if str(npc["data"].get("id", "")) == npc_id:
			player_tile = npc["tile"] + Vector2i(0, 1)
			if not game_map.is_walkable(player_tile):
				player_tile = npc["tile"] + Vector2i(1, 0)
			player_actor.position = Grid.tile_to_world(player_tile)
			_open_npc(npc_id)
			return dialogue.visible
	return false


func debug_path_to(tile: Vector2i) -> int:
	var p := Grid.astar(player_tile, tile, func(t: Vector2i) -> bool: return game_map.is_walkable(t), 4000)
	return p.size()


func debug_has_los(a: Vector2i, b: Vector2i) -> bool:
	return Grid.has_los(a, b, func(t: Vector2i) -> bool: return game_map.blocks_los(t))


func debug_visible_count() -> int:
	return tiles.visible_tiles.size()


func debug_force_zone_combat(zone: String) -> Dictionary:
	change_zone(zone)
	return {}


func debug_melee_nearest() -> bool:
	var foe := _nearest_enemy(player_tile, 40)
	if foe.is_empty():
		return false
	player_tile = foe["tile"] + Vector2i(-1, 0)
	if not game_map.is_walkable(player_tile):
		player_tile = foe["tile"] + Vector2i(0, 1)
	player_actor.position = Grid.tile_to_world(player_tile)
	var hp_before := float(foe["hp"])
	_hurt_enemy(foe, 12.0, true)
	_ability_knockback(foe["tile"])
	_refresh_vision()
	if camera:
		camera.position = player_actor.position
	return float(foe.get("hp", 0.0)) < hp_before or not bool(foe.get("alive", true))


func debug_cast_wand() -> bool:
	GameState.equipment["main_hand"] = "arc_wand"
	GameState.equipped_weapon = "arc_wand"
	if GameState.count_item("arc_wand") <= 0:
		GameState.add_item("arc_wand")
	GameState.mana = GameState.max_mana()
	var foe := _nearest_enemy(player_tile, 20)
	if foe.is_empty():
		return GameState.has_wand()
	player_tile = foe["tile"] + Vector2i(-2, 0)
	player_actor.position = Grid.tile_to_world(player_tile)
	var before := float(foe["hp"])
	_ability_beam(foe["tile"])
	_refresh_vision()
	if camera:
		camera.position = player_actor.position
	return float(foe.get("hp", 0.0)) < before or not bool(foe.get("alive", true))


func debug_aggro_any() -> bool:
	for foe in enemies:
		if bool(foe.get("alive", false)):
			foe["state"] = "hostile"
			return true
	return false
