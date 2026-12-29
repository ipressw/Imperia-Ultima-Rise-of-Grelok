class_name GameMap
extends RefCounted

var zone_id: String = "station"
var width: int = 48
var height: int = 36
var floor_kind: String = "station_deck"
var wall_kind: String = "station_wall"
var interior_kind: String = "interior_floor"
var walkable: Dictionary = {}
var walls: Dictionary = {}
var lava: Dictionary = {}
var interiors: Dictionary = {}
var doors: Dictionary = {}
var portals: Dictionary = {}
var npcs: Array = []
var enemies: Array = []
var props: Array = []
var ships: Array = []
var nodes: Array = []
var containers: Array = []
var spawn: Vector2i = Vector2i(24, 18)
var lights: Array = []
var roads: Dictionary = {}
var buildings: Array = []
var building_tiles: Dictionary = {}
var hangar: Dictionary = {}
var plaza_mark: Vector2i = Vector2i(-1, -1)


func build(p_zone: String) -> void:
	zone_id = p_zone
	walkable.clear()
	walls.clear()
	lava.clear()
	interiors.clear()
	doors.clear()
	portals.clear()
	npcs.clear()
	enemies.clear()
	props.clear()
	ships.clear()
	nodes.clear()
	containers.clear()
	lights.clear()
	roads.clear()
	buildings.clear()
	building_tiles.clear()
	hangar.clear()
	plaza_mark = Vector2i(-1, -1)
	match p_zone:
		"apartment":
			_build_apartment()
		"frontier":
			_build_frontier()
		"zuno":
			_build_zuno()
		_:
			_build_station()
	_seal_border()


func in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < width and tile.y < height


func is_walkable(tile: Vector2i) -> bool:
	return in_bounds(tile) and bool(walkable.get(tile, false)) and not bool(walls.get(tile, false)) and not bool(lava.get(tile, false))


func is_wall(tile: Vector2i) -> bool:
	return not in_bounds(tile) or bool(walls.get(tile, false))


func blocks_los(tile: Vector2i) -> bool:
	return not in_bounds(tile) or bool(walls.get(tile, false))


func tile_kind(tile: Vector2i) -> String:
	if bool(lava.get(tile, false)):
		return "zuno_lava"
	if bool(walls.get(tile, false)) or not bool(walkable.get(tile, false)):
		return wall_kind
	if bool(roads.get(tile, false)):
		return "arid_road"
	if bool(interiors.get(tile, false)):
		return interior_kind
	return floor_kind


func _fill_all_walls() -> void:
	for y in height:
		for x in width:
			var tile := Vector2i(x, y)
			walls[tile] = true
			walkable.erase(tile)


func _carve(x0: int, y0: int, x1: int, y1: int, interior: bool = false) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var tile := Vector2i(x, y)
			if not in_bounds(tile):
				continue
			walkable[tile] = true
			walls.erase(tile)
			lava.erase(tile)
			if interior:
				interiors[tile] = true


func _wall_rect_border(x0: int, y0: int, x1: int, y1: int) -> void:
	for x in range(x0, x1 + 1):
		_set_wall(Vector2i(x, y0))
		_set_wall(Vector2i(x, y1))
	for y in range(y0, y1 + 1):
		_set_wall(Vector2i(x0, y))
		_set_wall(Vector2i(x1, y))


func _set_wall(tile: Vector2i) -> void:
	if not in_bounds(tile):
		return
	walls[tile] = true
	walkable.erase(tile)
	doors.erase(tile)


func _door(tile: Vector2i, door_id: String = "") -> void:
	walkable[tile] = true
	walls.erase(tile)
	doors[tile] = {"id": door_id if not door_id.is_empty() else "door_%d_%d" % [tile.x, tile.y], "open": true}


func _seal_border() -> void:
	for x in width:
		_set_wall(Vector2i(x, 0))
		_set_wall(Vector2i(x, height - 1))
	for y in height:
		_set_wall(Vector2i(0, y))
		_set_wall(Vector2i(width - 1, y))


func _npc(id: String, tile: Vector2i) -> void:
	var data: Dictionary = GameData.NPCS.get(id, {"name": id, "sprite": "imperial_knight"})
	npcs.append({
		"id": id,
		"name": str(data.get("name", id)),
		"sprite": str(data.get("sprite", "imperial_knight")),
		"tile": tile,
	})


func _enemy(key: String, enemy_id: String, tile: Vector2i, encounter: String) -> void:
	enemies.append({"key": key, "id": enemy_id, "tile": tile, "encounter": encounter})


func _prop(kind: String, tile: Vector2i, blocking: bool = true) -> void:
	props.append({"kind": kind, "tile": tile, "blocking": blocking})
	if blocking and is_walkable(tile):
		pass


func _ship(kind: String, tile: Vector2i) -> void:
	ships.append({"kind": kind, "tile": tile})


func _node(id: String, tile: Vector2i) -> void:
	nodes.append({"id": id, "tile": tile})


func _container(id: String, tile: Vector2i, loot: Array) -> void:
	containers.append({"id": id, "tile": tile, "loot": loot, "opened": false})


func _light(tile: Vector2i, color: Color, radius: float) -> void:
	lights.append({"tile": tile, "color": color, "radius": radius})


func occupant_block_tiles() -> Dictionary:
	var blocked: Dictionary = {}
	for prop in props:
		if bool(prop.get("blocking", true)):
			blocked[prop["tile"]] = true
	for ship in ships:
		blocked[ship["tile"]] = true
	for container in containers:
		blocked[container["tile"]] = true
	return blocked


func _build_station() -> void:
	width = 96
	height = 72
	floor_kind = "station_deck"
	wall_kind = "station_wall"
	interior_kind = "interior_floor"
	_fill_all_walls()
	# Walled concourse. Streets stay open; buildings stamp their own footprints.
	_carve(2, 2, 93, 69, false)
	_build_city_wall()
	_stamp_building("chapel", "res://assets/environments/station/buildings/chapel_spire.png", "res://assets/environments/station/buildings/chapel_cutaway.png", Vector2i(41, 4), Vector2i(12, 11), Vector2i(47, 14), true, 0.98, 360.0)
	_stamp_building("bank", "res://assets/environments/station/buildings/bank_vault.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(74, 6), Vector2i(10, 9), Vector2i(79, 14), true, 1.0, 340.0)
	_stamp_building("weapons_shop", "res://assets/environments/station/buildings/hab_rust.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(5, 24), Vector2i(8, 7), Vector2i(9, 30), true, 1.02)
	_stamp_building("armor_shop", "res://assets/environments/station/buildings/hab_slate.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(5, 33), Vector2i(8, 7), Vector2i(9, 39), true, 1.02)
	_stamp_building("electro_shop", "res://assets/environments/station/buildings/hab_bronze.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(5, 42), Vector2i(8, 7), Vector2i(9, 48), true, 1.02)
	_stamp_building("supply_shop", "res://assets/environments/station/buildings/hab_rust.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(16, 42), Vector2i(8, 7), Vector2i(20, 48), true, 1.02)
	_stamp_building("lounge", "res://assets/environments/station/buildings/hab_slate.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(70, 38), Vector2i(9, 8), Vector2i(74, 45), true, 1.0)
	_stamp_building("apartment", "res://assets/environments/station/buildings/hab_bronze.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(82, 34), Vector2i(9, 9), Vector2i(86, 42), true, 1.0)
	# Pack hab blocks into the leftover lots. One-tile gaps are the alleys.
	_pack_hab_blocks()
	# Hangar is an open bay, not a sealed room. The shed is a facade over the north lip.
	for y in range(54, 69):
		for x in range(6, 90):
			hangar[Vector2i(x, y)] = true
	buildings.append({
		"id": "hangar_shed",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(41, 54),
		"size": Vector2i(12, 3),
		"width_scale": 1.15,
		"max_height": 248.0,
		"open": true,
	})
	plaza_mark = Vector2i(24, 32)
	spawn = Vector2i(48, 58)
	_npc("hangar_clerk", Vector2i(43, 59))
	_npc("shuttle", Vector2i(54, 59))
	_npc("shipwright", Vector2i(64, 62))
	_npc("weapons", Vector2i(8, 27))
	_npc("armor", Vector2i(8, 36))
	_npc("electromancy", Vector2i(8, 45))
	_npc("supplies", Vector2i(19, 45))
	_npc("bank", Vector2i(78, 10))
	_npc("commander", Vector2i(47, 16))
	_npc("trainer", Vector2i(42, 18))
	_npc("lounge", Vector2i(74, 41))
	_npc("housing", Vector2i(84, 44))
	_npc("apartment_door", Vector2i(86, 42))
	_npc("gate_guard", Vector2i(44, 52))
	_npc("gate_guard_east", Vector2i(51, 52))
	# Market vignettes sit against stall fronts. The square stays open.
	_prop("kiosk_crimson", Vector2i(18, 28), true)
	_prop("kiosk_amber", Vector2i(30, 28), true)
	_prop("kiosk_cyan", Vector2i(18, 36), true)
	_prop("kiosk_green", Vector2i(30, 36), true)
	_prop("market_stall", Vector2i(24, 27), true)
	_prop("barrel_pallet", Vector2i(17, 27), true)
	_prop("iron_crate", Vector2i(20, 27), true)
	_prop("potion_shelf", Vector2i(31, 27), true)
	_prop("crate_stack", Vector2i(17, 37), true)
	_prop("fuel_crate", Vector2i(31, 37), true)
	_prop("signpost", Vector2i(22, 32), false)
	_prop("holo_pedestal", Vector2i(32, 33), true)
	_prop("brass_orrery", Vector2i(16, 33), true)
	_prop("imperial_banner", Vector2i(21, 29), false)
	_prop("imperial_banner", Vector2i(27, 29), false)
	_prop("control_console", Vector2i(45, 12), true)
	_prop("gothic_shrine", Vector2i(49, 12), true)
	_prop("vault_door", Vector2i(81, 12), true)
	_prop("bunk_bed", Vector2i(84, 37), true)
	_prop("locked_footlocker", Vector2i(88, 37), true)
	_prop("tavern_table", Vector2i(72, 41), true)
	_prop("forge_brazier", Vector2i(76, 40), true)
	_prop("medbay_cryopod", Vector2i(18, 44), true)
	_prop("potion_shelf", Vector2i(21, 44), true)
	# Dock vignettes along the hangar walls.
	_prop("crate_stack", Vector2i(42, 58), true)
	_prop("iron_crate", Vector2i(44, 58), true)
	_prop("barrel_pallet", Vector2i(53, 58), true)
	_prop("cargo_loader", Vector2i(40, 59), true)
	_prop("crate_stack", Vector2i(56, 58), true)
	_prop("fuel_crate", Vector2i(36, 59), true)
	_prop("crate_stack", Vector2i(10, 56), true)
	_prop("iron_crate", Vector2i(12, 56), true)
	_prop("barrel_pallet", Vector2i(10, 58), true)
	_prop("cargo_loader", Vector2i(14, 62), true)
	_prop("fuel_crate", Vector2i(84, 56), true)
	_prop("crate_stack", Vector2i(86, 58), true)
	_prop("industrial_tank", Vector2i(88, 62), true)
	_prop("mechanic_workbench", Vector2i(70, 66), true)
	_prop("arc_coil_tower", Vector2i(80, 66), true)
	_prop("crystal_cryotank", Vector2i(8, 66), true)
	_prop("steam_grate", Vector2i(24, 64), false)
	_prop("station_sparking_conduit", Vector2i(72, 56), false)
	_prop("bulkhead_gate", Vector2i(47, 53), false)
	_prop("station_bulkhead_door", Vector2i(47, 14), false)
	_prop("station_bulkhead_door", Vector2i(79, 14), false)
	_prop("station_bulkhead_door", Vector2i(9, 30), false)
	_prop("station_bulkhead_door", Vector2i(9, 39), false)
	_prop("station_bulkhead_door", Vector2i(9, 48), false)
	_prop("station_bulkhead_door", Vector2i(20, 48), false)
	_prop("station_bulkhead_door", Vector2i(74, 45), false)
	# Lamps and signs sit on wall lines, not in the lane centers.
	for lamp_tile in [Vector2i(16, 20), Vector2i(34, 20), Vector2i(52, 20), Vector2i(68, 20), Vector2i(16, 40), Vector2i(46, 40), Vector2i(62, 40), Vector2i(34, 50), Vector2i(60, 50), Vector2i(22, 56), Vector2i(74, 56), Vector2i(48, 18), Vector2i(46, 57), Vector2i(51, 57)]:
		_prop("sodium_lamp", lamp_tile, false)
		_light(lamp_tile, Color(1.0, 0.72, 0.32), 5.2)
	for sign_tile in [Vector2i(18, 24), Vector2i(30, 24), Vector2i(46, 18), Vector2i(76, 16), Vector2i(36, 56), Vector2i(62, 56)]:
		_prop("holo_sign", sign_tile, false)
		_light(sign_tile, Color(0.35, 0.88, 1.0), 4.4)
	_prop("station_wall_sconce", Vector2i(43, 8), false)
	_prop("station_wall_sconce", Vector2i(51, 8), false)
	_light(Vector2i(47, 10), Color(1.0, 0.7, 0.34), 5.0)
	_light(Vector2i(78, 10), Color(0.4, 0.85, 1.0), 4.2)
	_light(Vector2i(76, 40), Color(1.0, 0.5, 0.2), 4.6)
	_light(Vector2i(80, 66), Color(0.35, 0.85, 1.0), 5.0)
	_ship("frontier_gunship", Vector2i(38, 62))
	_ship("starfighter_interceptor", Vector2i(44, 63))
	_ship("cargo_hauler", Vector2i(55, 62))
	_ship("rescue_dropship", Vector2i(60, 63))
	_ship("salvage_tug", Vector2i(34, 64))
	_ship("hover_tank", Vector2i(66, 61))
	_container("plaza_locker", Vector2i(32, 31), ["bandage", "scrap_metal", "heavy_arc_hammer"])
	_container("market_crate", Vector2i(16, 25), ["painkillers", "crossbow", "frontier_boarding_axe"])
	portals[Vector2i(86, 42)] = {"zone": "apartment", "spawn": Vector2i(8, 16), "need_apartment": true}


func _build_city_wall() -> void:
	for x in range(2, 94):
		_set_wall(Vector2i(x, 2))
		if x < 44 or x > 51:
			_set_wall(Vector2i(x, 53))
		_set_wall(Vector2i(x, 69))
	for y in range(2, 70):
		_set_wall(Vector2i(2, y))
		_set_wall(Vector2i(93, y))
	# South bulkhead gate opens the hangar onto the concourse.
	for x in range(44, 52):
		_carve_tile(Vector2i(x, 53))
		_door(Vector2i(x, 53), "city_gate")


func _pack_hab_blocks() -> void:
	var reserved: Array[Rect2i] = [
		Rect2i(40, 3, 15, 17),
		Rect2i(72, 4, 13, 15),
		Rect2i(4, 22, 12, 29),
		Rect2i(15, 22, 22, 20),
		Rect2i(15, 41, 12, 11),
		Rect2i(67, 35, 14, 13),
		Rect2i(80, 32, 13, 15),
		Rect2i(44, 15, 6, 38),
		Rect2i(4, 20, 88, 2),
		Rect2i(4, 49, 88, 4),
	]
	var sprites: Array[String] = [
		"res://assets/environments/station/buildings/hab_rust.png",
		"res://assets/environments/station/buildings/hab_slate.png",
		"res://assets/environments/station/buildings/hab_bronze.png",
	]
	var n := 0
	var y := 4
	while y <= 46:
		var row_h := 5 + (n % 2)
		var x := 4 + (2 if (n % 2 == 1) else 0)
		while x <= 86:
			var w := 5 + (1 if n % 3 == 0 else 0)
			if _can_stamp_hab(x, y, w, row_h, reserved):
				_stamp_building("hab_%d" % n, sprites[n % 3], "", Vector2i(x, y), Vector2i(w, row_h), Vector2i(-1, -1), false, 1.02)
				n += 1
				x += w + 1
			else:
				x += 1
		y += row_h + 1
	# Fill leftover lots with smaller wings so the concourse stays packed.
	for fy in range(4, 48):
		for fx in range(4, 88):
			for size in [Vector2i(5, 4), Vector2i(4, 4), Vector2i(4, 5)]:
				if _can_stamp_hab(fx, fy, size.x, size.y, reserved):
					_stamp_building("hab_fill_%d" % n, sprites[n % 3], "", Vector2i(fx, fy), size, Vector2i(-1, -1), false, 1.02)
					n += 1
					break


func _can_stamp_hab(x: int, y: int, w: int, h: int, reserved: Array[Rect2i]) -> bool:
	if x < 4 or y < 4 or x + w > 92 or y + h > 52:
		return false
	var rect := Rect2i(x, y, w, h)
	for block in reserved:
		if rect.intersects(block):
			return false
	for yy in range(y - 1, y + h + 1):
		for xx in range(x - 1, x + w + 1):
			if building_tiles.has(Vector2i(xx, yy)):
				return false
	return true


func _stamp_building(id: String, sprite: String, cutaway: String, origin: Vector2i, size: Vector2i, door: Vector2i, enterable: bool, width_scale: float, max_height: float = 0.0) -> void:
	buildings.append({
		"id": id,
		"sprite": sprite,
		"cutaway": cutaway,
		"origin": origin,
		"size": size,
		"door": door,
		"width_scale": width_scale,
		"max_height": max_height,
		"open": false,
	})
	for y in range(origin.y, origin.y + size.y):
		for x in range(origin.x, origin.x + size.x):
			var tile := Vector2i(x, y)
			building_tiles[tile] = id
			var edge := x == origin.x or y == origin.y or x == origin.x + size.x - 1 or y == origin.y + size.y - 1
			if enterable and not edge:
				walkable[tile] = true
				walls.erase(tile)
				interiors[tile] = true
			elif enterable and tile == door:
				_door(tile, id)
				interiors.erase(tile)
			else:
				_set_wall(tile)


func _carve_tile(tile: Vector2i) -> void:
	if not in_bounds(tile):
		return
	walkable[tile] = true
	walls.erase(tile)


func _build_apartment() -> void:
	width = 32
	height = 20
	floor_kind = "interior_floor"
	wall_kind = "station_wall"
	interior_kind = "interior_floor"
	_fill_all_walls()
	_carve(2, 2, 29, 17, true)
	spawn = Vector2i(8, 16)
	_door(Vector2i(8, 17))
	portals[Vector2i(8, 17)] = {"zone": "station", "spawn": Vector2i(86, 44)}
	_npc("housing", Vector2i(6, 5))
	_prop("bunk_bed", Vector2i(4, 4), true)
	_prop("locked_footlocker", Vector2i(10, 4), true)
	_prop("tavern_table", Vector2i(16, 8), true)
	_prop("street_lantern", Vector2i(20, 5), true)
	_prop("potion_shelf", Vector2i(26, 4), true)
	_prop("control_console", Vector2i(24, 10), true)
	_light(Vector2i(20, 5), Color(1.0, 0.82, 0.45), 5.0)


func _build_frontier() -> void:
	width = 50
	height = 40
	floor_kind = "arid_frontier"
	wall_kind = "arid_wall"
	interior_kind = "interior_floor"
	_fill_all_walls()
	_carve(2, 2, 47, 37, false)
	for y in range(4, 28):
		roads[Vector2i(24, y)] = true
		roads[Vector2i(25, y)] = true
	for x in range(16, 36):
		roads[Vector2i(x, 18)] = true
	# Rock outcrops
	for tile in [Vector2i(12, 10), Vector2i(13, 10), Vector2i(12, 11), Vector2i(28, 8), Vector2i(29, 8), Vector2i(29, 9), Vector2i(8, 24), Vector2i(9, 24), Vector2i(9, 25), Vector2i(34, 26), Vector2i(35, 26), Vector2i(35, 27)]:
		_set_wall(tile)
	# Outpost interior
	_carve(18, 28, 30, 36, true)
	_wall_rect_border(18, 28, 30, 36)
	_door(Vector2i(24, 28))
	_carve(24, 27, 24, 28, false)
	spawn = Vector2i(24, 34)
	portals[Vector2i(24, 36)] = {"zone": "station", "spawn": Vector2i(52, 61), "shuttle": true}
	_npc("buyer", Vector2i(21, 32))
	_npc("settler", Vector2i(27, 32))
	_node("salvage_a", Vector2i(8, 16))
	_node("salvage_b", Vector2i(11, 20))
	_node("mine_a", Vector2i(6, 22))
	_enemy("fauna_beetle", "armored_beetle", Vector2i(10, 8), "fauna")
	_enemy("fauna_reptile", "spiked_reptile", Vector2i(16, 12), "fauna")
	_enemy("fauna_hound", "feral_hound", Vector2i(32, 10), "fauna")
	_enemy("fauna_crab", "rock_crab", Vector2i(38, 18), "fauna")
	_enemy("fauna_spore", "spore_beast", Vector2i(14, 26), "fauna")
	_enemy("fauna_drone", "welding_drone", Vector2i(40, 12), "fauna")
	_enemy("frontier_pack_a", "brute_raider", Vector2i(20, 14), "bazaar_raiders")
	_enemy("frontier_pack_a2", "brute_raider", Vector2i(22, 15), "bazaar_raiders")
	_enemy("frontier_pack_b", "brute_raider", Vector2i(33, 20), "bazaar_raiders")
	_enemy("frontier_pack_b2", "brute_hexer", Vector2i(35, 21), "bazaar_raiders")
	_enemy("frontier_relay", "brute_raider", Vector2i(42, 6), "relay_sentinels")
	_enemy("frontier_relay2", "welding_drone", Vector2i(44, 8), "relay_sentinels")
	_prop("sandbag_barricade", Vector2i(20, 30), true)
	_prop("sandbag_barricade", Vector2i(28, 30), true)
	_prop("signpost", Vector2i(24, 26), false)
	_prop("street_lantern", Vector2i(22, 33), true)
	_prop("market_stall", Vector2i(26, 34), true)
	_prop("fuel_crate", Vector2i(11, 20), true)
	_prop("barrel_pallet", Vector2i(6, 22), true)
	_prop("arc_coil_tower", Vector2i(43, 5), true)
	_prop("control_console", Vector2i(41, 7), true)
	_prop("gothic_shrine", Vector2i(4, 6), true)
	_prop("arid_blast_gate", Vector2i(24, 28), false)
	_prop("arid_windbreak_tent", Vector2i(19, 33), true)
	_prop("arid_raided_cargo_spill", Vector2i(18, 16), false)
	_prop("arid_dust_devil", Vector2i(30, 12), false)
	_ship("hover_tank", Vector2i(30, 33))
	_container("canyon_cache", Vector2i(15, 18), ["energy_core", "bandage", "scavenger_harpoon_crossbow"])
	_light(Vector2i(22, 33), Color(1.0, 0.82, 0.45), 5.0)
	_light(Vector2i(43, 5), Color(0.35, 0.85, 1.0), 5.5)


func _build_zuno() -> void:
	width = 50
	height = 40
	floor_kind = "zuno_volcanic"
	wall_kind = "zuno_wall"
	interior_kind = "zuno_volcanic"
	_fill_all_walls()
	_carve(2, 2, 47, 37, false)
	# Lava fissures
	for y in range(8, 30):
		lava[Vector2i(16, y)] = true
		walkable.erase(Vector2i(16, y))
		lava[Vector2i(33, y)] = true
		walkable.erase(Vector2i(33, y))
	# Crossings
	for x in [16, 33]:
		lava.erase(Vector2i(x, 18))
		walkable[Vector2i(x, 18)] = true
		lava.erase(Vector2i(x, 19))
		walkable[Vector2i(x, 19)] = true
	# Citadel
	_carve(20, 3, 29, 10, true)
	_wall_rect_border(20, 3, 29, 10)
	_door(Vector2i(24, 10))
	_prop("zuno_citadel_gate", Vector2i(24, 10), false)
	_prop("zuno_obsidian_pillar", Vector2i(22, 4), true)
	_prop("zuno_obsidian_pillar", Vector2i(26, 4), true)
	spawn = Vector2i(24, 34)
	portals[Vector2i(24, 36)] = {"zone": "station", "spawn": Vector2i(52, 61), "shuttle": true}
	_npc("zuno_scout", Vector2i(22, 32))
	_enemy("zuno_raider_a", "brute_raider", Vector2i(10, 16), "zuno_patrol")
	_enemy("zuno_hexer_a", "brute_hexer", Vector2i(12, 20), "zuno_patrol")
	_enemy("zuno_mutant", "mutant_brute", Vector2i(38, 16), "zuno_patrol")
	_enemy("zuno_spider", "chitin_arachnid", Vector2i(40, 22), "zuno_patrol")
	_enemy("zuno_jelly", "arc_jellyfish", Vector2i(8, 28), "zuno_patrol")
	_enemy("zuno_jelly2", "arc_jellyfish", Vector2i(42, 28), "zuno_patrol")
	_enemy("zuno_grelok", "grelok", Vector2i(24, 6), "grelok_boss")
	_prop("zuno_obsidian_altar", Vector2i(24, 4), true)
	_prop("zuno_lava_bridge", Vector2i(16, 18), false)
	_prop("zuno_lava_bridge", Vector2i(33, 18), false)
	_prop("zuno_ash_fumarole", Vector2i(12, 12), false)
	_prop("zuno_ash_fumarole", Vector2i(38, 24), false)
	_prop("forge_brazier", Vector2i(21, 5), true)
	_prop("forge_brazier", Vector2i(28, 5), true)
	_prop("imperial_banner", Vector2i(22, 8), false)
	_prop("sandbag_barricade", Vector2i(24, 14), true)
	_prop("arc_coil_tower", Vector2i(6, 8), true)
	_prop("industrial_tank", Vector2i(44, 8), true)
	_prop("steam_grate", Vector2i(24, 22), false)
	_prop("signpost", Vector2i(24, 33), false)
	_container("citadel_vault", Vector2i(27, 5), ["scale_mail", "arc_staff", "zuno_slag_greatsword"])
	_light(Vector2i(21, 5), Color(1.0, 0.45, 0.18), 5.0)
	_light(Vector2i(28, 5), Color(1.0, 0.45, 0.18), 5.0)
	_light(Vector2i(16, 18), Color(1.0, 0.35, 0.1), 4.0)
	_light(Vector2i(33, 18), Color(1.0, 0.35, 0.1), 4.0)
	_light(Vector2i(6, 8), Color(0.35, 0.85, 1.0), 5.0)
