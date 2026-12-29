class_name TileLayer
extends Node2D

var game_map: GameMap
var floor_sprites: Dictionary = {}
var wall_sprites: Dictionary = {}
var overlay_sprites: Dictionary = {}
var lava_sprites: Array[Sprite2D] = []
var cache: Dictionary = {}
var lava_frame: int = 0
var lava_timer: float = 0.0
var visible_set: Dictionary = {}
var explored_set: Dictionary = {}
var visible_tiles: Dictionary = {}
var explored: Dictionary = {}
var hover: Vector2i = Vector2i(-1, -1)
var hover_rect: ColorRect
var hover_cursor: AnimatedSprite2D
var intent_marks: Array = []
var intent_tiles: Array = []
var wall_fronts: Array = []
var station_side_faces: Array = []
var station_open_id: String = ""


func setup(p_map: GameMap) -> void:
	build(p_map)


func build(p_map: GameMap) -> void:
	game_map = p_map
	for child in get_children():
		child.queue_free()
	floor_sprites.clear()
	wall_sprites.clear()
	overlay_sprites.clear()
	lava_sprites.clear()
	wall_fronts.clear()
	station_side_faces.clear()
	cache.clear()
	visible_tiles.clear()
	explored.clear()
	y_sort_enabled = false
	for y in game_map.height:
		for x in game_map.width:
			var tile := Vector2i(x, y)
			_build_tile(tile)
	hover_cursor = AnimatedSprite2D.new()
	hover_cursor.sprite_frames = load("res://assets/spriteframes/tactical_tile_cursors.tres")
	hover_cursor.centered = true
	hover_cursor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hover_cursor.visible = false
	hover_cursor.z_as_relative = false
	hover_cursor.z_index = 12
	add_child(hover_cursor)
	refresh_fow()


func set_hover(tile: Vector2i, kind: String = "move") -> void:
	hover = tile
	if hover_cursor == null:
		return
	if game_map != null and game_map.in_bounds(tile):
		hover_cursor.visible = true
		hover_cursor.position = Grid.tile_to_world(tile)
		if hover_cursor.sprite_frames and hover_cursor.sprite_frames.has_animation(kind):
			hover_cursor.animation = kind
			hover_cursor.frame = 0
	else:
		hover_cursor.visible = false


func set_intent_tiles(tiles_in: Array) -> void:
	if tiles_in == intent_tiles:
		return
	intent_tiles = tiles_in.duplicate()
	for mark in intent_marks:
		if is_instance_valid(mark):
			mark.queue_free()
	intent_marks.clear()
	var frames: SpriteFrames = load("res://assets/spriteframes/tactical_tile_cursors.tres")
	for tile in tiles_in:
		var mark := AnimatedSprite2D.new()
		mark.sprite_frames = frames
		mark.centered = true
		mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mark.position = Grid.tile_to_world(tile)
		mark.animation = "enemy_intent"
		mark.frame = 0
		mark.z_as_relative = false
		mark.z_index = 11
		add_child(mark)
		intent_marks.append(mark)


func compute_vision(origin: Vector2i, radius: int) -> void:
	visible_tiles.clear()
	for y in range(origin.y - radius, origin.y + radius + 1):
		for x in range(origin.x - radius, origin.x + radius + 1):
			var tile := Vector2i(x, y)
			if not game_map.in_bounds(tile):
				continue
			if Grid.chebyshev(origin, tile) > radius:
				continue
			if Grid.has_los(origin, tile, func(t: Vector2i) -> bool: return game_map.blocks_los(t)):
				visible_tiles[tile] = true
				explored[tile] = true
	refresh_fow()


func is_explored(tile: Vector2i) -> bool:
	return bool(explored.get(tile, false))


func refresh_fow() -> void:
	apply_visibility(visible_tiles, explored)


func _process(delta: float) -> void:
	if lava_sprites.is_empty():
		return
	lava_timer += delta
	if lava_timer < 0.38:
		return
	lava_timer = 0.0
	lava_frame = 1 - lava_frame
	var tex: Texture2D = _tex("res://assets/tiles/zuno_lava_tile_%d.png" % lava_frame)
	for sprite in lava_sprites:
		if is_instance_valid(sprite):
			sprite.texture = tex


func _build_tile(tile: Vector2i) -> void:
	var kind := game_map.tile_kind(tile)
	var origin := Vector2(tile.x * Grid.TILE, tile.y * Grid.TILE)
	if game_map.is_wall(tile):
		# Building footprints stay blocked, but the floor shows under the facade.
		# Drawing wall tops there left a black rectangle around every building.
		if game_map.zone_id == "station" and game_map.building_tiles.has(tile):
			if _station_alcove_wall(tile):
				_paint_alcove_wall(tile, origin)
				return
			_paint_station_underlay(tile, origin)
			return
		_build_wall(tile, kind, origin)
		return
	if game_map.zone_id == "station" and bool(game_map.interiors.get(tile, false)):
		_paint_station_interior(tile, origin)
		return
	var floor_tex := _floor_texture(kind, tile)
	if game_map.zone_id == "station" and kind == "station_deck":
		floor_tex = _station_floor_texture(tile)
	if game_map.zone_id == "station" and tile == game_map.plaza_mark:
		floor_tex = _tex("res://assets/environments/station/floors/station_plaza_medallion_tile.png")
	elif game_map.zone_id == "station" and _hangar_stripe(tile):
		floor_tex = _tex("res://assets/environments/station/floors/hangar_warning_stripe_tile.png")
	elif game_map.zone_id == "station" and kind == "station_deck" and _touches_interior(tile):
		var t_idx := absi(tile.x * 13 + tile.y * 7) % 4
		floor_tex = _tex("res://assets/environments/station/floors/deck_interior_transition_%d.png" % t_idx)
	if kind == "zuno_volcanic" and _near_lava(tile):
		floor_tex = _tex("res://assets/tiles/zuno_lava_shore_tile.png")
	elif kind == "arid_frontier" and _near_wall(tile) and absi(tile.x * 17 + tile.y * 31) % 2 == 0:
		floor_tex = _tex("res://assets/tiles/arid_rock_sand_transition_tile.png")
	var floor := _sprite(floor_tex, origin, Vector2(Grid.TILE, Grid.TILE))
	floor.z_index = -20
	if game_map.zone_id == "station" and not _landing_pad_edge(tile) and not _landing_pad_border(tile):
		floor.flip_h = ((tile.x * 3 + tile.y) % 2) == 0
		floor.flip_v = ((tile.x + tile.y * 5) % 3) == 0
	add_child(floor)
	floor_sprites[tile] = floor
	if kind == "zuno_lava":
		lava_sprites.append(floor)
	var decal_key := _decal_for(tile, kind)
	if decal_key != "":
		var decal := _sprite(_tex(GameData.decal_path(decal_key)), origin, Vector2(Grid.TILE, Grid.TILE))
		decal.z_index = -18
		decal.modulate = Color(1, 1, 1, 0.92)
		var jitter := absi(tile.x * 19 + tile.y * 23)
		decal.position += Vector2(float(jitter % 17) - 8.0, float((jitter / 17) % 13) - 6.0)
		add_child(decal)
		overlay_sprites[tile] = decal
	# Building footprints block movement, but they are not walls. Their shadow made a hard box under the shuttle.
	if _casts_wall_shadow(tile + Vector2i(0, -1)):
		var south := _sprite(_tex(GameData.vfx_path("wall_shadow_south")), origin, Vector2(Grid.TILE, Grid.TILE * 0.55))
		south.z_index = -16
		add_child(south)
		overlay_sprites[Vector2i(tile.x, tile.y + 1000)] = south
	if _casts_wall_shadow(tile + Vector2i(-1, 0)):
		var shadow_x := origin
		var shadow_w := Grid.TILE * 0.55
		if game_map.zone_id == "station":
			shadow_x = origin + Vector2(Grid.TILE * 0.50, 0)
			shadow_w = Grid.TILE * 0.42
		var east := _sprite(_tex(GameData.vfx_path("wall_shadow_east")), shadow_x, Vector2(shadow_w, Grid.TILE))
		east.z_index = -16
		add_child(east)
		overlay_sprites[Vector2i(tile.x + 2000, tile.y)] = east
	if game_map.zone_id == "station" and _casts_wall_shadow(tile + Vector2i(1, 0)):
		# Side face stands on the deck edge, so the shadow falls just onto the open floor.
		var west := _sprite(_tex(GameData.vfx_path("wall_shadow_east")), origin + Vector2(Grid.TILE * 0.08, 0), Vector2(Grid.TILE * 0.42, Grid.TILE))
		west.flip_h = true
		west.modulate = Color(1, 1, 1, 0.95)
		west.z_index = -16
		add_child(west)
		overlay_sprites[Vector2i(tile.x + 3000, tile.y)] = west
	if game_map.zone_id == "station" and _casts_wall_shadow(tile + Vector2i(0, 1)):
		var north := _sprite(_tex(GameData.vfx_path("wall_shadow_south")), origin + Vector2(0, Grid.TILE * 0.45), Vector2(Grid.TILE, Grid.TILE * 0.55))
		north.flip_v = true
		north.z_index = -16
		add_child(north)
		overlay_sprites[Vector2i(tile.x, tile.y + 4000)] = north


func _build_wall(tile: Vector2i, kind: String, origin: Vector2) -> void:
	var top_path := _wall_top_path(kind, tile)
	var top := _sprite(_tex(top_path), origin, Vector2(Grid.TILE, Grid.TILE))
	top.z_index = -12
	add_child(top)
	wall_sprites[tile] = top
	# East and west hull bands sit under the viewports. Floor-like tops made the windows look deck-set.
	if game_map.zone_id == "station" and (tile.x <= 2 or tile.x >= game_map.width - 3):
		var hull := _make_hull_band(tile, origin)
		add_child(hull)
		station_side_faces.append(hull)
	var south := tile + Vector2i(0, 1)
	var north := tile + Vector2i(0, -1)
	var faces_south := south.y < game_map.height and not game_map.is_wall(south)
	var faces_north := north.y >= 0 and not game_map.is_wall(north)
	if (faces_south or faces_north) and not game_map.building_tiles.has(tile):
		var front := _make_wall_front(tile, kind, faces_south)
		wall_fronts.append(front)
	elif game_map.zone_id == "station" and not game_map.building_tiles.has(tile):
		var faces_west := tile.x > 0 and not game_map.is_wall(tile + Vector2i(-1, 0))
		var faces_east := tile.x + 1 < game_map.width and not game_map.is_wall(tile + Vector2i(1, 0))
		if faces_west or faces_east:
			var side := _make_wall_side(tile, kind, faces_west)
			add_child(side)
			station_side_faces.append(side)


func set_station_interior_view(building_id: String) -> void:
	if game_map == null or game_map.zone_id != "station":
		return
	if station_open_id == building_id:
		return
	station_open_id = building_id
	for tile in game_map.building_tiles.keys():
		var id := str(game_map.building_tiles[tile])
		if not _station_enterable(id):
			continue
		_erase_tile_visuals(tile)
		_build_tile(tile)
	refresh_fow()


func apply_visibility(visible: Dictionary, explored: Dictionary) -> void:
	visible_set = visible
	explored_set = explored
	for tile in floor_sprites.keys():
		_modulate_tile(tile, floor_sprites[tile])
	for key in wall_sprites.keys():
		var tile: Vector2i = key
		if tile.y < 0:
			tile = Vector2i(tile.x, -tile.y - 1)
		_modulate_tile(tile, wall_sprites[key])
	for key in overlay_sprites.keys():
		var tile: Vector2i = key
		if tile.y >= 4000:
			tile = Vector2i(tile.x, tile.y - 4000)
		elif tile.y >= 1000:
			tile = Vector2i(tile.x, tile.y - 1000)
		elif tile.x >= 3000:
			tile = Vector2i(tile.x - 3000, tile.y)
		elif tile.x >= 2000:
			tile = Vector2i(tile.x - 2000, tile.y)
		_modulate_tile(tile, overlay_sprites[key])
	for front in wall_fronts:
		if front == null or not is_instance_valid(front):
			continue
		var wall_tile: Vector2i = front.get_meta("wall_tile", Vector2i.ZERO)
		_modulate_tile(wall_tile, front)
	for side in station_side_faces:
		if side == null or not is_instance_valid(side):
			continue
		var side_tile: Vector2i = side.get_meta("wall_tile", Vector2i.ZERO)
		_modulate_tile(side_tile, side)


func is_visible_tile(tile: Vector2i) -> bool:
	return bool(visible_tiles.get(tile, false)) or bool(visible_set.get(tile, false))


func _make_wall_front(tile: Vector2i, kind: String, faces_south: bool) -> Node2D:
	var holder := Node2D.new()
	var sort_y := float((tile.y + 1) * Grid.TILE) if faces_south else float(tile.y * Grid.TILE + 2)
	holder.position = Vector2(tile.x * Grid.TILE + Grid.TILE * 0.5, sort_y)
	holder.set_meta("wall_tile", tile)
	var front := Sprite2D.new()
	front.texture = _tex(_wall_front_path(kind, tile))
	front.centered = false
	front.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var front_h := float(Grid.TILE) * 1.5
	if game_map.zone_id == "station" and (tile.x <= 2 or tile.y <= 2 or tile.x >= game_map.width - 3 or tile.y >= game_map.height - 3):
		front_h = float(Grid.TILE) * 2.35
	if front.texture:
		front.scale = Vector2(float(Grid.TILE) / float(front.texture.get_width()), front_h / float(front.texture.get_height()))
	front.position = Vector2(-Grid.TILE * 0.5, -front_h if faces_south else -Grid.TILE * 0.35)
	holder.add_child(front)
	holder.set_meta("front_sprite", front)
	return holder


func _hull_rib_sprite(tile: Vector2i, origin: Vector2, size: Vector2, shade: Color) -> Sprite2D:
	# Middle of the front texture is vertical ribs. The baked cap and base would band every tile.
	var face := Sprite2D.new()
	var tex := _tex("res://assets/environments/station/walls/station_wall_front.png")
	face.texture = tex
	face.centered = false
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.region_enabled = true
	var slice_y := 18.0 + float((tile.y * 28) % 120)
	face.region_rect = Rect2(0, slice_y, 128, 48)
	face.modulate = shade
	face.position = origin
	face.scale = Vector2(size.x / 128.0, size.y / 48.0)
	return face


func _make_hull_band(tile: Vector2i, origin: Vector2) -> Node2D:
	# Bulkhead plating across the hull thickness, so a viewport sits in the wall rather than on deck.
	var holder := Node2D.new()
	holder.set_meta("wall_tile", tile)
	holder.z_index = -11
	var outer := tile.x <= 1 or tile.x >= game_map.width - 2
	var shade := Color(0.52, 0.56, 0.62, 1) if outer else Color(0.74, 0.78, 0.84, 1)
	var face := _hull_rib_sprite(tile, origin, Vector2(Grid.TILE, Grid.TILE), shade)
	holder.add_child(face)
	# A seam only between hull columns. A bar on every row turned the band into stacked slats.
	var seam := ColorRect.new()
	seam.color = Color(0.08, 0.09, 0.11, 1)
	seam.size = Vector2(2, Grid.TILE)
	seam.position = origin + Vector2(Grid.TILE - 2, 0)
	holder.add_child(seam)
	holder.set_meta("front_sprite", face)
	return holder


func _make_wall_side(tile: Vector2i, kind: String, faces_west: bool) -> Node2D:
	# 3/4 face on the deck side of an east or west hull run.
	var holder := Node2D.new()
	holder.position = Vector2(tile.x * Grid.TILE + Grid.TILE * 0.5, float((tile.y + 1) * Grid.TILE))
	holder.z_index = -10
	holder.set_meta("wall_tile", tile)
	var face_w := 34.0
	var face_h := float(Grid.TILE)
	var face_x := (-Grid.TILE * 0.5 - face_w) if faces_west else (Grid.TILE * 0.5)
	var face := _hull_rib_sprite(tile, Vector2(face_x, -face_h), Vector2(face_w, face_h), Color(0.78, 0.82, 0.88, 1))
	face.flip_h = not faces_west
	holder.add_child(face)
	# Cap where the face meets the hull band, base trim where it meets the deck.
	var cap := ColorRect.new()
	cap.color = Color(0.72, 0.76, 0.82, 1)
	cap.size = Vector2(5, face_h)
	cap.position = Vector2((face_x + face_w - 5.0) if faces_west else face_x, -face_h)
	holder.add_child(cap)
	var base := ColorRect.new()
	base.color = Color(0.03, 0.04, 0.05, 1)
	base.size = Vector2(5, face_h)
	base.position = Vector2(face_x if faces_west else face_x + face_w - 5.0, -face_h)
	holder.add_child(base)
	var shadow := ColorRect.new()
	shadow.color = Color(0.01, 0.015, 0.02, 0.85)
	shadow.size = Vector2(8, face_h)
	shadow.position = Vector2((face_x - 8.0) if faces_west else (face_x + face_w), -face_h)
	holder.add_child(shadow)
	holder.set_meta("front_sprite", face)
	return holder


func _modulate_tile(tile: Vector2i, sprite: CanvasItem) -> void:
	if sprite == null or not is_instance_valid(sprite):
		return
	if bool(visible_set.get(tile, false)):
		sprite.modulate = Color(1, 1, 1, 1)
	elif bool(explored_set.get(tile, false)):
		sprite.modulate = Color(0.22, 0.21, 0.2, 1)
	else:
		sprite.modulate = Color(0.025, 0.028, 0.04, 1)


func _floor_texture(kind: String, tile: Vector2i) -> Texture2D:
	var variants: Array[String] = []
	match kind:
		"station_deck":
			variants = [
				"res://assets/environments/station/floors/station_deck_tile_0.png",
				"res://assets/environments/station/floors/station_deck_tile_1.png",
				"res://assets/environments/station/floors/station_deck_tile_2.png",
				"res://assets/environments/station/floors/station_deck_tile_3.png",
				"res://assets/environments/station/floors/station_deck_tile_4.png",
				"res://assets/environments/station/floors/station_deck_tile_5.png",
				"res://assets/environments/station/floors/station_deck_tile_6.png",
				"res://assets/environments/station/floors/station_deck_tile_7.png",
				"res://assets/environments/station/floors/station_deck_tile_8.png",
				"res://assets/environments/station/floors/station_deck_tile_9.png",
				"res://assets/environments/station/floors/station_deck_tile_10.png",
				"res://assets/environments/station/floors/station_deck_tile_11.png",
			]
		"interior_floor":
			variants = [
				"res://assets/tiles/interior_floor_tile_0.png",
				"res://assets/tiles/interior_floor_tile_1.png",
				"res://assets/tiles/interior_floor_tile_2.png",
			]
		"arid_frontier":
			variants = [
				"res://assets/tiles/arid_frontier_tile_0.png",
				"res://assets/tiles/arid_frontier_tile_1.png",
				"res://assets/tiles/arid_frontier_tile_2.png",
				"res://assets/tiles/arid_frontier_tile_3.png",
			]
		"arid_road":
			variants = [
				"res://assets/tiles/arid_road_tile_0.png",
				"res://assets/tiles/arid_road_tile_1.png",
			]
		"zuno_volcanic":
			variants = [
				"res://assets/tiles/zuno_volcanic_tile_0.png",
				"res://assets/tiles/zuno_volcanic_tile_1.png",
				"res://assets/tiles/zuno_volcanic_tile_2.png",
				"res://assets/tiles/zuno_volcanic_tile_3.png",
			]
		"zuno_lava":
			variants = [
				"res://assets/tiles/zuno_lava_tile_0.png",
				"res://assets/tiles/zuno_lava_tile_1.png",
			]
		_:
			return _tex(GameData.tile_path(kind))
	var idx := absi(tile.x * 73856093 + tile.y * 19349663) % variants.size()
	return _tex(variants[idx])


func _paint_station_underlay(tile: Vector2i, origin: Vector2) -> void:
	var under := _sprite(_station_floor_texture(tile), origin, Vector2(Grid.TILE, Grid.TILE))
	under.z_index = -20
	if not _landing_pad_edge(tile) and not _landing_pad_border(tile):
		under.flip_h = ((tile.x * 3 + tile.y) % 2) == 0
		under.flip_v = ((tile.x + tile.y * 5) % 3) == 0
	add_child(under)
	floor_sprites[tile] = under


func _paint_station_interior(tile: Vector2i, origin: Vector2) -> void:
	var id := str(game_map.building_tiles.get(tile, ""))
	if id != "" and id == station_open_id:
		var floor := _sprite(_floor_texture("interior_floor", tile), origin, Vector2(Grid.TILE, Grid.TILE))
		floor.z_index = -20
		add_child(floor)
		floor_sprites[tile] = floor
		return
	if _station_alcove_wall(tile):
		_paint_alcove_wall(tile, origin)
		return
	# Closed interiors used to show near-black floor around the facade.
	# From outside, the deck continues up to the building base instead.
	_paint_station_underlay(tile, origin)


func _paint_alcove_wall(tile: Vector2i, origin: Vector2) -> void:
	var top := _sprite(_tex(_wall_top_path("station_wall", tile)), origin, Vector2(Grid.TILE, Grid.TILE))
	top.z_index = -12
	add_child(top)
	wall_sprites[tile] = top


func _station_alcove_wall(tile: Vector2i) -> bool:
	var id := str(game_map.building_tiles.get(tile, ""))
	if id == "" or id == station_open_id:
		return false
	var building := _building_by_id(id)
	if building.is_empty() or str(building.get("cutaway", "")) == "":
		return false
	var origin: Vector2i = building.get("origin", Vector2i.ZERO)
	var size: Vector2i = building.get("size", Vector2i.ZERO)
	# Landmarks set into the north bulkhead sit in a hull recess.
	# Only the rows behind the sprite are plating. The deck wraps the base.
	if origin.y > 4:
		return false
	var max_h := float(building.get("max_height", 0.0))
	if max_h <= 0.0:
		max_h = float(size.y * Grid.TILE)
	var anchor_y := float(origin.y + size.y) * float(Grid.TILE)
	var sprite_top := anchor_y - max_h + 8.0
	var back_row := int(floor(sprite_top / float(Grid.TILE)))
	return tile.y <= back_row


func _station_enterable(id: String) -> bool:
	var building := _building_by_id(id)
	return not building.is_empty() and str(building.get("cutaway", "")) != ""


func _building_by_id(id: String) -> Dictionary:
	if game_map == null:
		return {}
	for building in game_map.buildings:
		if str(building.get("id", "")) == id:
			return building
	return {}


func _erase_tile_visuals(tile: Vector2i) -> void:
	if floor_sprites.has(tile):
		var floor: Node = floor_sprites[tile]
		if is_instance_valid(floor):
			floor.queue_free()
		floor_sprites.erase(tile)
	if wall_sprites.has(tile):
		var wall: Node = wall_sprites[tile]
		if is_instance_valid(wall):
			wall.queue_free()
		wall_sprites.erase(tile)
	for key in [tile, Vector2i(tile.x, tile.y + 1000), Vector2i(tile.x + 2000, tile.y), Vector2i(tile.x + 3000, tile.y), Vector2i(tile.x, tile.y + 4000)]:
		if overlay_sprites.has(key):
			var overlay: Node = overlay_sprites[key]
			if is_instance_valid(overlay):
				overlay.queue_free()
			overlay_sprites.erase(key)


func _station_floor_texture(tile: Vector2i) -> Texture2D:
	if game_map.landing_pad.has(tile):
		if _landing_pad_edge(tile):
			return _tex(_landing_pad_edge_path(tile))
		if _landing_pad_border(tile):
			return _tex("res://assets/environments/station/floors/landing_pad_border.png")
	var zone := str(game_map.floor_zone.get(tile, "street"))
	if zone == "street" and game_map.building_tiles.has(tile):
		zone = _neighbor_zone(tile)
	var prefix := "res://assets/environments/station/floors/station_deck_tile_"
	var rust_index := 9
	var rust_span := 3
	match zone:
		"plaza":
			prefix = "res://assets/environments/station/floors/plaza_plate_"
			rust_index = 2
			rust_span = 2
		"hangar":
			prefix = "res://assets/environments/station/floors/hangar_plate_"
			rust_index = 3
			rust_span = 1
		"alley":
			prefix = "res://assets/environments/station/floors/alley_grate_"
			rust_index = 2
			rust_span = 2
		"poor":
			prefix = "res://assets/environments/station/floors/poor_plate_"
			rust_index = 2
			rust_span = 2
	var roll := absi(tile.x * 73856093 + tile.y * 19349663 + zone.hash())
	if _station_rust_tile(tile):
		var intensity := _station_rust_intensity(tile)
		var rust_idx := rust_index + mini(intensity, rust_span - 1)
		return _tex("%s%d.png" % [prefix, rust_idx])
	return _tex("%s%d.png" % [prefix, _station_clean_index(tile, zone, roll)])


func _station_clean_index(tile: Vector2i, zone: String, roll: int) -> int:
	# Occasional vents, hatches, and repair patches break the repeat.
	# Walking streets lean on worn plates; open deck stays mixed.
	var pick := _station_hash(tile) % 29
	if zone == "street":
		if pick == 0:
			return 4
		if pick == 1:
			return 5
		if pick == 2:
			return 6
		if _station_walking_path(tile) and pick <= 8:
			return 3 if pick % 2 == 0 else 1
		var street_pool := [0, 1, 2, 7, 8, 1, 3]
		return street_pool[_station_hash(tile + Vector2i(5, 2)) % street_pool.size()]
	if zone == "plaza":
		# Sparse, irregular hatches. A linear hash used to stripe them across the plaza.
		if pick == 0 and _station_cluster(tile) > 0.42 and not _plaza_hatch_neighbor(tile):
			return 1
		return 0
	if zone == "hangar":
		return 1 if pick <= 2 else (2 if pick <= 5 else 0)
	if zone == "alley":
		return roll % 2
	if zone == "poor":
		return 1 if pick <= 3 else 0
	return roll % 3


func _plaza_hatch_neighbor(tile: Vector2i) -> bool:
	# Keep hatches from pairing up into a visible clump.
	for offset in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(1, -1)]:
		var other: Vector2i = tile + offset
		if str(game_map.floor_zone.get(other, "")) != "plaza":
			continue
		if _station_rust_tile(other):
			continue
		var pick := _station_hash(other) % 29
		if pick == 0 and _station_cluster(other) > 0.42:
			return true
	return false


func _station_walking_path(tile: Vector2i) -> bool:
	# Main concourse lanes and the north-south spine.
	if tile.y >= 33 and tile.y <= 37:
		return true
	if tile.y >= 48 and tile.y <= 52:
		return true
	if tile.x >= 45 and tile.x <= 49 and tile.y >= 14 and tile.y <= 52:
		return true
	return false


func _station_rust_tile(tile: Vector2i) -> bool:
	# About 10-15% of deck tiles. Irregular clusters near walls, drains, and seams.
	var cluster := _station_cluster(tile)
	var h := absi(tile.x * 374761 + tile.y * 668265 + (tile.x * 17 + tile.y * 31))
	var near_wear := _near_wall(tile) or _near_station_drain(tile)
	if near_wear:
		return cluster > 0.55 and h % 4 != 0
	# Sparse seam rust inland, still clustered rather than a checker.
	return cluster > 0.78 and h % 9 == 0


func _station_rust_intensity(tile: Vector2i) -> int:
	var cluster := _station_cluster(tile)
	var h := absi(tile.x * 19 + tile.y * 47)
	if cluster > 0.78 or (_near_station_drain(tile) and h % 3 == 0):
		return 2
	if cluster > 0.52:
		return 1
	return 0


func _near_station_drain(tile: Vector2i) -> bool:
	var zone := str(game_map.floor_zone.get(tile, ""))
	if zone == "alley":
		return true
	if zone == "hangar" and (_near_wall(tile) or _hangar_stripe(tile)):
		return true
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var other := str(game_map.floor_zone.get(tile + offset, ""))
		if other == "alley":
			return true
	return false


func _neighbor_zone(tile: Vector2i) -> String:
	for offset in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		var zone := str(game_map.floor_zone.get(tile + offset, ""))
		if zone != "":
			return zone
	return "street"


func _decal_for(tile: Vector2i, kind: String) -> String:
	var roll := absi(tile.x * 374761393 + tile.y * 668265263) % 11
	if kind == "station_deck" or kind == "interior_floor":
		if game_map.building_tiles.has(tile):
			return ""
		# Open streets and plazas stay clean. Grates and stains only belong beside walls, ducts, or maintenance alleys.
		var zone := str(game_map.floor_zone.get(tile, ""))
		var pick := absi(tile.x * 17 + tile.y * 29) % 7
		if zone == "alley" and _near_wall(tile) and pick == 0:
			return "station_grate" if (tile.x + tile.y) % 2 == 0 else "station_cable"
		if zone == "hangar" and _near_wall(tile) and pick == 0:
			return "station_oil_stain" if (tile.x + tile.y) % 2 == 0 else "station_grate"
		if _beside_station_system(tile) and pick <= 1:
			return "station_coolant" if pick == 0 else "station_grate"
		return ""
	if roll != 0:
		return ""
	match kind:
		"arid_frontier", "arid_road":
			return "arid_cracks" if (tile.x * 3 + tile.y) % 2 == 0 else "arid_bones_debris"
		"zuno_volcanic":
			return "zuno_ember_crack" if (tile.x + tile.y) % 2 == 0 else "zuno_scorch"
		_:
			return ""


func _wall_top_path(kind: String, tile: Vector2i = Vector2i.ZERO) -> String:
	if kind.begins_with("arid"):
		return "res://assets/tiles/arid_wall_top.png"
	if kind.begins_with("zuno"):
		return "res://assets/tiles/zuno_wall_top.png"
	return _station_wall_variant("res://assets/environments/station/walls/station_wall_top", tile)


func _station_hash(tile: Vector2i) -> int:
	var h := tile.x * 374761393 + tile.y * 668265263 + tile.x * tile.y * 1274126177
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h)


func _station_cluster(tile: Vector2i) -> float:
	var n := sin(float(tile.x) * 0.37 + float(tile.y) * 0.19) * cos(float(tile.y) * 0.31 - float(tile.x) * 0.13)
	var m := sin(float(tile.x) * 0.11 - float(tile.y) * 0.27)
	return clampf(0.5 + 0.35 * n + 0.25 * m, 0.0, 1.0)


func _beside_station_system(tile: Vector2i) -> bool:
	for prop in game_map.props:
		var kind := str(prop.get("kind", ""))
		if kind != "atmosphere_scrubber" and kind != "coolant_pipes" and kind != "air_vent" and kind != "industrial_tank":
			continue
		var other: Vector2i = prop.get("tile", Vector2i(-99, -99))
		if absi(other.x - tile.x) + absi(other.y - tile.y) == 1:
			return true
	return false


func _hangar_stripe(tile: Vector2i) -> bool:
	if not bool(game_map.hangar.get(tile, false)):
		return false
	if game_map.landing_pad.has(tile):
		return false
	return tile.y == 54 or tile.x == 6 or tile.x == 89


func _landing_pad_edge(tile: Vector2i) -> bool:
	if game_map == null or not game_map.landing_pad.has(tile):
		return false
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if not game_map.landing_pad.has(tile + offset):
			return true
	return false


func _landing_pad_edge_path(tile: Vector2i) -> String:
	var side := "s"
	if not game_map.landing_pad.has(tile + Vector2i(0, 1)):
		side = "s"
	elif not game_map.landing_pad.has(tile + Vector2i(0, -1)):
		side = "n"
	elif not game_map.landing_pad.has(tile + Vector2i(1, 0)):
		side = "e"
	elif not game_map.landing_pad.has(tile + Vector2i(-1, 0)):
		side = "w"
	return "res://assets/environments/station/floors/landing_pad_edge_%s.png" % side


func _landing_pad_border(tile: Vector2i) -> bool:
	if game_map == null or not game_map.landing_pad.has(tile):
		return false
	if _landing_pad_edge(tile):
		return false
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if _landing_pad_edge(tile + offset):
			return true
	return false


func _casts_wall_shadow(tile: Vector2i) -> bool:
	return game_map.is_wall(tile) and not game_map.building_tiles.has(tile)


func _touches_interior(tile: Vector2i) -> bool:
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if bool(game_map.interiors.get(tile + offset, false)):
			return true
	return false


func _near_lava(tile: Vector2i) -> bool:
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if bool(game_map.lava.get(tile + offset, false)):
			return true
	return false


func _near_wall(tile: Vector2i) -> bool:
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if game_map.is_wall(tile + offset):
			return true
	return false


func _wall_front_path(kind: String, tile: Vector2i = Vector2i.ZERO) -> String:
	if kind.begins_with("arid"):
		return "res://assets/tiles/arid_dome_wall_front.png"
	if kind.begins_with("zuno"):
		return "res://assets/tiles/zuno_wall_front.png"
	return _station_wall_variant("res://assets/environments/station/walls/station_wall_front", tile)


func _station_wall_variant(prefix: String, tile: Vector2i) -> String:
	# Break the repeating hull band. Same tile always picks the same face.
	var pick := absi(tile.x * 13 + tile.y * 29 + tile.x * tile.y * 3) % 4
	if pick == 0:
		return prefix + ".png"
	return "%s_%d.png" % [prefix, pick - 1]


func _sprite(tex: Texture2D, origin: Vector2, size: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = origin
	if tex:
		sprite.scale = Vector2(size.x / float(tex.get_width()), size.y / float(tex.get_height()))
	return sprite


func _tex(path: String) -> Texture2D:
	if cache.has(path):
		return cache[path]
	var tex: Texture2D = load(path)
	cache[path] = tex
	return tex
