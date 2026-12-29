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
var floor_zone: Dictionary = {}
var street_tiles: Dictionary = {}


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
	floor_zone.clear()
	street_tiles.clear()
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
	_carve(2, 2, 93, 69, false)
	_build_city_wall()
	_mark_station_streets()
	# Landmarks and shops face the streets. Their lots stay reserved while hab rows pack in.
	_stamp_building("chapel", "res://assets/environments/station/buildings/chapel_spire.png", "res://assets/environments/station/buildings/chapel_cutaway.png", Vector2i(41, 3), Vector2i(12, 11), Vector2i(47, 13), true, 1.05, 380.0)
	_stamp_building("bank", "res://assets/environments/station/buildings/bank_vault.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(74, 3), Vector2i(10, 9), Vector2i(79, 11), true, 1.04, 350.0)
	_stamp_building("weapons_shop", "res://assets/environments/station/buildings/hab_rust.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(3, 20), Vector2i(8, 7), Vector2i(7, 26), true, 1.08)
	_stamp_building("armor_shop", "res://assets/environments/station/buildings/hab_slate.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(3, 28), Vector2i(8, 6), Vector2i(7, 33), true, 1.08)
	_stamp_building("electro_shop", "res://assets/environments/station/buildings/hab_bronze.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(3, 39), Vector2i(8, 6), Vector2i(7, 44), true, 1.08)
	_stamp_building("supply_shop", "res://assets/environments/station/buildings/hab_rust.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(15, 39), Vector2i(8, 6), Vector2i(19, 44), true, 1.08)
	_stamp_building("lounge", "res://assets/environments/station/buildings/hab_slate.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(70, 39), Vector2i(9, 6), Vector2i(74, 44), true, 1.06)
	_stamp_building("apartment", "res://assets/environments/station/buildings/hab_bronze.png", "res://assets/environments/station/buildings/hab_cutaway.png", Vector2i(82, 33), Vector2i(9, 10), Vector2i(86, 42), true, 1.04)
	_pack_street_rows()
	_fill_leftover_lots()
	for y in range(54, 69):
		for x in range(6, 90):
			hangar[Vector2i(x, y)] = true
			floor_zone[Vector2i(x, y)] = "hangar"
	buildings.append({
		"id": "hangar_shed",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(8, 54),
		"size": Vector2i(10, 3),
		"width_scale": 1.12,
		"max_height": 220.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed", Vector2i(8, 54), Vector2i(10, 3))
	buildings.append({
		"id": "hangar_shed_east",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(76, 54),
		"size": Vector2i(11, 3),
		"width_scale": 1.12,
		"max_height": 220.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed_east", Vector2i(76, 54), Vector2i(11, 3))
	buildings.append({
		"id": "hangar_shed_south",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(20, 66),
		"size": Vector2i(12, 3),
		"width_scale": 1.08,
		"max_height": 200.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed_south", Vector2i(20, 66), Vector2i(12, 3))
	buildings.append({
		"id": "hangar_shed_south_east",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(62, 66),
		"size": Vector2i(12, 3),
		"width_scale": 1.08,
		"max_height": 200.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed_south_east", Vector2i(62, 66), Vector2i(12, 3))
	buildings.append({
		"id": "hangar_shed_west_mid",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(7, 61),
		"size": Vector2i(8, 3),
		"width_scale": 1.05,
		"max_height": 180.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed_west_mid", Vector2i(7, 61), Vector2i(8, 3))
	buildings.append({
		"id": "hangar_shed_east_mid",
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": Vector2i(80, 57),
		"size": Vector2i(9, 3),
		"width_scale": 1.05,
		"max_height": 180.0,
		"open": true,
	})
	_block_building_footprint("hangar_shed_east_mid", Vector2i(80, 57), Vector2i(9, 3))
	# Extra sheds and parked hulls close the empty bay so the overview reads as a working dock.
	_stamp_hangar_shed("hangar_shed_south_mid", Vector2i(34, 66), Vector2i(8, 3))
	_stamp_hangar_shed("hangar_shed_east_south", Vector2i(78, 66), Vector2i(10, 3))
	_stamp_hangar_shed("hangar_shed_west_north", Vector2i(8, 57), Vector2i(8, 3))
	# Both sit on the north hangar lip, and spawn is just south of the ramp, so the beam and hull fit the first screen.
	_stamp_gantry(Vector2i(22, 54), Vector2i(21, 5))
	_stamp_hull("docked_shuttle", "res://assets/environments/station/props/docked_shuttle.png", Vector2i(28, 54), Vector2i(12, 5), 1.08, 275.0)
	plaza_mark = Vector2i(23, 26)
	spawn = Vector2i(34, 60)
	_npc("hangar_clerk", Vector2i(38, 62))
	_npc("shuttle", Vector2i(31, 61))
	_npc("shipwright", Vector2i(41, 62))
	_npc("weapons", Vector2i(6, 23))
	_npc("armor", Vector2i(6, 30))
	_npc("electromancy", Vector2i(6, 41))
	_npc("supplies", Vector2i(18, 41))
	_npc("bank", Vector2i(78, 7))
	_npc("commander", Vector2i(47, 16))
	_npc("trainer", Vector2i(42, 18))
	_npc("lounge", Vector2i(74, 41))
	_npc("housing", Vector2i(84, 44))
	_npc("apartment_door", Vector2i(86, 42))
	_npc("gate_guard", Vector2i(44, 52))
	_npc("gate_guard_east", Vector2i(51, 52))
	_place_market()
	_place_hangar_dressing()
	_place_street_lights()
	_place_ambient_life()
	_prop("control_console", Vector2i(44, 8), true)
	_prop("gothic_shrine", Vector2i(50, 8), true)
	_prop("vault_door", Vector2i(81, 8), true)
	_prop("bunk_bed", Vector2i(84, 36), true)
	_prop("locked_footlocker", Vector2i(88, 36), true)
	_prop("potion_shelf", Vector2i(5, 22), true)
	_prop("iron_crate", Vector2i(8, 22), true)
	_prop("tavern_table", Vector2i(5, 24), false)
	_prop("tavern_table", Vector2i(73, 41), true)
	_prop("forge_brazier", Vector2i(76, 41), true)
	_prop("medbay_cryopod", Vector2i(17, 41), true)
	_prop("potion_shelf", Vector2i(20, 41), true)
	_prop("bulkhead_gate", Vector2i(47, 53), false)
	_prop("station_bulkhead_door", Vector2i(47, 13), false)
	_prop("station_bulkhead_door", Vector2i(79, 11), false)
	_prop("station_bulkhead_door", Vector2i(7, 26), false)
	_prop("station_bulkhead_door", Vector2i(7, 33), false)
	_prop("station_bulkhead_door", Vector2i(7, 44), false)
	_prop("station_bulkhead_door", Vector2i(19, 44), false)
	_prop("station_bulkhead_door", Vector2i(74, 44), false)
	_ship("frontier_gunship", Vector2i(18, 62))
	_ship("starfighter_interceptor", Vector2i(24, 64))
	_ship("cargo_hauler", Vector2i(70, 62))
	_ship("salvage_tug", Vector2i(16, 65))
	_ship("hover_tank", Vector2i(86, 62))
	_ship("starfighter_interceptor", Vector2i(58, 62))
	_ship("frontier_gunship", Vector2i(54, 64))
	_ship("cargo_hauler", Vector2i(64, 64))
	_ship("salvage_tug", Vector2i(74, 58))
	_ship("cargo_hauler", Vector2i(40, 58))
	_container("plaza_locker", Vector2i(29, 30), ["bandage", "scrap_metal", "heavy_arc_hammer"])
	_container("market_crate", Vector2i(18, 22), ["painkillers", "crossbow", "frontier_boarding_axe"])
	portals[Vector2i(86, 42)] = {"zone": "apartment", "spawn": Vector2i(8, 16), "need_apartment": true}


func _mark_station_streets() -> void:
	# Main streets are 5 tiles, lanes 3, alleys 2, market square 12x12.
	_reserve_rect(45, 3, 49, 52, "street")
	_reserve_rect(3, 33, 81, 37, "street")
	_reserve_rect(3, 48, 92, 52, "street")
	for door_x in [7, 19, 74]:
		_reserve_rect(door_x, 45, door_x, 47, "street")
	_reserve_rect(86, 43, 86, 47, "street")
	_reserve_rect(3, 14, 92, 16, "alley")
	_reserve_rect(12, 3, 14, 52, "alley")
	_reserve_rect(32, 17, 34, 47, "alley")
	_reserve_rect(66, 17, 68, 47, "alley")
	_reserve_rect(18, 20, 29, 31, "plaza")
	_reserve_rect(40, 14, 53, 18, "street")
	_reserve_rect(74, 12, 84, 13, "street")
	for front in [Vector2i(7, 27), Vector2i(7, 34), Vector2i(19, 45), Vector2i(74, 45), Vector2i(79, 12), Vector2i(47, 14), Vector2i(86, 43), Vector2i(42, 18), Vector2i(6, 23), Vector2i(6, 30), Vector2i(6, 41), Vector2i(18, 41), Vector2i(78, 7), Vector2i(74, 41), Vector2i(84, 44)]:
		if is_walkable(front):
			street_tiles[front] = true
	# Poor quarter keeps the southwest lanes.
	for y in range(38, 45):
		for x in range(3, 20):
			var tile := Vector2i(x, y)
			if is_walkable(tile) and not street_tiles.has(tile):
				floor_zone[tile] = "poor"
	for y in range(3, 53):
		for x in range(3, 93):
			var tile := Vector2i(x, y)
			if is_walkable(tile) and not floor_zone.has(tile):
				floor_zone[tile] = "street"


func _reserve_rect(x0: int, y0: int, x1: int, y1: int, zone: String) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var tile := Vector2i(x, y)
			if not is_walkable(tile):
				continue
			street_tiles[tile] = true
			floor_zone[tile] = zone


func _pack_street_rows() -> void:
	var sprites: Array[String] = [
		"res://assets/environments/station/buildings/hab_rust.png",
		"res://assets/environments/station/buildings/hab_slate.png",
		"res://assets/environments/station/buildings/hab_bronze.png",
	]
	var n := 0
	# Place the largest free lot first so rows close around plazas, shops, and door fronts.
	for pass_i in 2:
		var widths: Array[int] = []
		var depths: Array[int] = []
		if pass_i == 0:
			widths = [8, 7, 6]
			depths = [6, 5, 4]
		else:
			widths = [5, 4, 3]
			depths = [5, 4, 3]
		for y in range(3, 48):
			for x in range(3, 89):
				for depth in depths:
					var placed := false
					for w in widths:
						if _lot_free(x, y, w, depth):
							var scale := 1.34 if pass_i == 0 else 1.28
							_stamp_building("hab_%d" % n, sprites[n % 3], "", Vector2i(x, y), Vector2i(w, depth), Vector2i(-1, -1), false, scale)
							n += 1
							placed = true
							break
					if placed:
						break


func _fill_leftover_lots() -> void:
	# Close 2- and 3-tile gaps so alleys stay narrow instead of opening into spare floor.
	var sprites: Array[String] = [
		"res://assets/environments/station/buildings/hab_rust.png",
		"res://assets/environments/station/buildings/hab_slate.png",
		"res://assets/environments/station/buildings/hab_bronze.png",
	]
	var n := buildings.size()
	for y in range(3, 52):
		for x in range(3, 91):
			for depth in [4, 3, 2]:
				var placed := false
				for w in [3, 2]:
					if _lot_free(x, y, w, depth):
						_stamp_building("fill_%d" % n, sprites[n % 3], "", Vector2i(x, y), Vector2i(w, depth), Vector2i(-1, -1), false, 1.22)
						n += 1
						placed = true
						break
				if placed:
					break


func _lot_free(x: int, y: int, w: int, h: int) -> bool:
	if x < 3 or y < 3 or x + w > 93 or y + h > 53:
		return false
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			var tile := Vector2i(xx, yy)
			if street_tiles.has(tile) or building_tiles.has(tile) or not is_walkable(tile):
				return false
	return true


func _stamp_hangar_shed(id: String, origin: Vector2i, size: Vector2i) -> void:
	buildings.append({
		"id": id,
		"sprite": "res://assets/environments/station/buildings/hangar_shed.png",
		"cutaway": "",
		"origin": origin,
		"size": size,
		"width_scale": 1.06,
		"max_height": 180.0,
		"open": true,
	})
	_block_building_footprint(id, origin, size)


func _block_building_footprint(id: String, origin: Vector2i, size: Vector2i) -> void:
	for y in range(origin.y, origin.y + size.y):
		for x in range(origin.x, origin.x + size.x):
			var tile := Vector2i(x, y)
			building_tiles[tile] = id
			_set_wall(tile)


func _stamp_gantry(origin: Vector2i, size: Vector2i) -> void:
	buildings.append({
		"id": "dock_gantry",
		"sprite": "res://assets/environments/station/props/dock_gantry.png",
		"cutaway": "",
		"origin": origin,
		"size": size,
		"width_scale": 1.2,
		"max_height": 310.0,
		"open": true,
	})
	# Only the legs block. The span stays open so the shuttle can sit under the gantry.
	for y in range(origin.y, origin.y + size.y):
		for x in [origin.x, origin.x + 1, origin.x + size.x - 2, origin.x + size.x - 1]:
			var tile := Vector2i(x, y)
			building_tiles[tile] = "dock_gantry"
			_set_wall(tile)


func _stamp_hull(id: String, sprite: String, origin: Vector2i, size: Vector2i, width_scale: float, max_height: float) -> void:
	buildings.append({
		"id": id,
		"sprite": sprite,
		"cutaway": "",
		"origin": origin,
		"size": size,
		"width_scale": width_scale,
		"max_height": max_height,
		"open": true,
	})
	for y in range(origin.y, origin.y + size.y):
		for x in range(origin.x, origin.x + size.x):
			var tile := Vector2i(x, y)
			building_tiles[tile] = id
			_set_wall(tile)


func _place_market() -> void:
	# Twelve stalls ring the statue. Goods spill in front and stay walkable so the square stays open.
	var stalls := [
		["kiosk_crimson", Vector2i(19, 21)],
		["market_stall", Vector2i(22, 21)],
		["kiosk_amber", Vector2i(25, 21)],
		["kiosk_green", Vector2i(28, 21)],
		["kiosk_cyan", Vector2i(19, 24)],
		["market_stall", Vector2i(19, 27)],
		["kiosk_amber", Vector2i(28, 24)],
		["kiosk_crimson", Vector2i(28, 27)],
		["market_stall", Vector2i(20, 30)],
		["kiosk_cyan", Vector2i(23, 30)],
		["kiosk_green", Vector2i(26, 30)],
		["market_stall", Vector2i(28, 30)],
	]
	for stall in stalls:
		_prop(str(stall[0]), stall[1], true)
	_prop("imperial_statue", Vector2i(23, 26), true)
	_light(Vector2i(23, 26), Color(0.45, 0.82, 1.0), 5.6)
	var goods := [
		["barrel_pallet", Vector2i(20, 22)],
		["iron_crate", Vector2i(21, 22)],
		["crate_stack", Vector2i(24, 22)],
		["fuel_crate", Vector2i(26, 22)],
		["potion_shelf", Vector2i(27, 22)],
		["barrel_pallet", Vector2i(20, 25)],
		["iron_crate", Vector2i(20, 26)],
		["crate_stack", Vector2i(27, 25)],
		["fuel_crate", Vector2i(27, 26)],
		["potion_shelf", Vector2i(21, 29)],
		["barrel_pallet", Vector2i(22, 29)],
		["iron_crate", Vector2i(24, 29)],
		["crate_stack", Vector2i(25, 29)],
		["fuel_crate", Vector2i(27, 29)],
		["barrel_pallet", Vector2i(18, 22)],
		["crate_stack", Vector2i(29, 22)],
		["iron_crate", Vector2i(21, 24)],
		["barrel_pallet", Vector2i(26, 24)],
		["crate_stack", Vector2i(21, 28)],
		["fuel_crate", Vector2i(26, 28)],
		["potion_shelf", Vector2i(24, 23)],
	]
	for item in goods:
		var tile: Vector2i = item[1]
		if is_walkable(tile):
			_prop(str(item[0]), tile, false)
	for banner in [Vector2i(18, 23), Vector2i(29, 23), Vector2i(18, 28), Vector2i(29, 28), Vector2i(21, 20), Vector2i(26, 20), Vector2i(18, 31), Vector2i(29, 31)]:
		if is_walkable(banner):
			_prop("imperial_banner", banner, false)
	_prop("holo_sign", Vector2i(23, 20), false)
	_light(Vector2i(23, 20), Color(0.4, 0.9, 1.0), 4.6)
	_light(Vector2i(20, 26), Color(1.0, 0.7, 0.32), 4.2)
	_light(Vector2i(27, 26), Color(1.0, 0.7, 0.32), 4.2)


func _place_hangar_dressing() -> void:
	var cargo := [
		["crate_stack", Vector2i(42, 58)],
		["iron_crate", Vector2i(42, 60)],
		["barrel_pallet", Vector2i(43, 61)],
		["crate_stack", Vector2i(22, 58)],
		["barrel_pallet", Vector2i(22, 60)],
		["iron_crate", Vector2i(21, 62)],
		["cargo_loader", Vector2i(40, 64)],
		["crate_stack", Vector2i(26, 62)],
		["barrel_pallet", Vector2i(28, 63)],
		["crate_stack", Vector2i(30, 64)],
		["iron_crate", Vector2i(27, 64)],
		["barrel_pallet", Vector2i(32, 63)],
		["crate_stack", Vector2i(37, 63)],
		["fuel_crate", Vector2i(39, 63)],
		["cargo_loader", Vector2i(36, 64)],
		["iron_crate", Vector2i(31, 65)],
		["barrel_pallet", Vector2i(29, 65)],
		["crate_stack", Vector2i(40, 64)],
		["fuel_crate", Vector2i(25, 63)],
		["crate_stack", Vector2i(24, 66)],
		["iron_crate", Vector2i(41, 66)],
		["industrial_tank", Vector2i(20, 58)],
		["industrial_tank", Vector2i(20, 60)],
		["cargo_loader", Vector2i(54, 60)],
		["crate_stack", Vector2i(50, 58)],
		["barrel_pallet", Vector2i(52, 60)],
		["crate_stack", Vector2i(56, 58)],
		["iron_crate", Vector2i(58, 60)],
		["barrel_pallet", Vector2i(60, 58)],
		["fuel_crate", Vector2i(62, 60)],
		["crate_stack", Vector2i(64, 58)],
		["iron_crate", Vector2i(66, 60)],
		["barrel_pallet", Vector2i(68, 58)],
		["crate_stack", Vector2i(70, 60)],
		["fuel_crate", Vector2i(76, 58)],
		["crate_stack", Vector2i(78, 60)],
		["cargo_loader", Vector2i(64, 64)],
		["crate_stack", Vector2i(52, 64)],
		["barrel_pallet", Vector2i(54, 66)],
		["iron_crate", Vector2i(60, 64)],
		["crate_stack", Vector2i(66, 66)],
		["barrel_pallet", Vector2i(74, 66)],
		["iron_crate", Vector2i(80, 62)],
		["crate_stack", Vector2i(86, 60)],
		["fuel_crate", Vector2i(88, 62)],
		["mechanic_workbench", Vector2i(46, 64)],
		["arc_coil_tower", Vector2i(88, 66)],
		["crystal_cryotank", Vector2i(8, 62)],
		["crate_stack", Vector2i(14, 60)],
		["barrel_pallet", Vector2i(16, 62)],
		["iron_crate", Vector2i(22, 66)],
		["crate_stack", Vector2i(44, 67)],
		["barrel_pallet", Vector2i(34, 67)],
	]
	for item in cargo:
		var tile: Vector2i = item[1]
		if is_walkable(tile):
			_prop(str(item[0]), tile, true)
	_prop("station_sparking_conduit", Vector2i(26, 62), false)
	_prop("station_sparking_conduit", Vector2i(39, 62), false)
	_prop("steam_grate", Vector2i(48, 62), false)
	# Fuel line and stacked cargo around the docked shuttle, clear of the spawn tile.
	for x in range(21, 28):
		var tile := Vector2i(x, 61)
		if is_walkable(tile):
			_prop("station_sparking_conduit", tile, false)
	for cluster in [
		["crate_stack", Vector2i(24, 62)], ["barrel_pallet", Vector2i(25, 63)], ["iron_crate", Vector2i(23, 64)],
		["cargo_loader", Vector2i(27, 65)], ["crate_stack", Vector2i(38, 61)], ["fuel_crate", Vector2i(39, 62)],
		["barrel_pallet", Vector2i(40, 63)], ["crate_stack", Vector2i(36, 65)], ["iron_crate", Vector2i(22, 65)],
		["cargo_loader", Vector2i(42, 65)], ["barrel_pallet", Vector2i(19, 63)], ["crate_stack", Vector2i(45, 61)],
	]:
		var spot: Vector2i = cluster[1]
		if is_walkable(spot) and spot != spawn:
			_prop(str(cluster[0]), spot, false)
	# Loose cargo keeps the bay from reading as empty deck, without sealing the gate lane.
	var bay_kinds := ["crate_stack", "barrel_pallet", "iron_crate", "fuel_crate", "cargo_loader"]
	var bay_i := 0
	for y in range(56, 69):
		for x in range(8, 89):
			if x >= 43 and x <= 52:
				continue
			if absi(x - spawn.x) <= 1 and absi(y - spawn.y) <= 1:
				continue
			var tile := Vector2i(x, y)
			var scatter := absi(x * 17 + y * 31 + x * y) % 3
			if scatter != 0:
				continue
			if is_walkable(tile) and not building_tiles.has(tile):
				_prop(bay_kinds[bay_i % bay_kinds.size()], tile, bay_i % 4 == 0)
				bay_i += 1
	_light(Vector2i(34, 57), Color(1.0, 0.72, 0.34), 6.2)
	_light(Vector2i(30, 55), Color(1.0, 0.78, 0.4), 5.6)
	_light(Vector2i(42, 60), Color(1.0, 0.66, 0.3), 5.2)
	_light(Vector2i(54, 62), Color(1.0, 0.68, 0.3), 4.8)
	_light(Vector2i(74, 60), Color(1.0, 0.68, 0.3), 4.8)


func _place_street_lights() -> void:
	# Lamps sit on street edges, about every five tiles, so the lanes keep dusk between warm pools.
	for y in range(4, 68):
		for x in range(4, 92):
			var tile := Vector2i(x, y)
			if not is_walkable(tile):
				continue
			var zone := str(floor_zone.get(tile, ""))
			if zone != "street" and zone != "alley" and zone != "poor":
				continue
			if x % 5 != 0 or y % 5 != 2:
				continue
			if not _beside_building(tile):
				continue
			_prop("sodium_lamp", tile, false)
			_light(tile, Color(1.0, 0.68, 0.28), 4.4)
	for lamp_tile in [Vector2i(20, 58), Vector2i(42, 58), Vector2i(48, 62), Vector2i(74, 58), Vector2i(84, 64), Vector2i(20, 26), Vector2i(29, 26), Vector2i(33, 15), Vector2i(67, 28), Vector2i(13, 40)]:
		if is_walkable(lamp_tile):
			_prop("sodium_lamp", lamp_tile, false)
			_light(lamp_tile, Color(1.0, 0.7, 0.3), 4.6)
	# Shop glow and a holo sign over each street-facing door.
	for door in [Vector2i(7, 27), Vector2i(7, 34), Vector2i(7, 45), Vector2i(19, 45), Vector2i(74, 45), Vector2i(79, 12), Vector2i(47, 14), Vector2i(86, 43)]:
		if is_walkable(door):
			_prop("holo_sign", door, false)
			_light(door, Color(1.0, 0.74, 0.36), 4.2)
			_light(door, Color(0.38, 0.86, 1.0), 3.6)
	for brazier in [Vector2i(43, 15), Vector2i(51, 15), Vector2i(43, 18), Vector2i(51, 18)]:
		if is_walkable(brazier):
			_prop("forge_brazier", brazier, false)
			_light(brazier, Color(1.0, 0.48, 0.18), 4.8)
	_prop("station_wall_sconce", Vector2i(43, 6), false)
	_prop("station_wall_sconce", Vector2i(51, 6), false)
	_light(Vector2i(47, 8), Color(1.0, 0.68, 0.32), 5.2)
	_light(Vector2i(78, 7), Color(0.42, 0.84, 1.0), 4.4)


func _beside_building(tile: Vector2i) -> bool:
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if building_tiles.has(tile + offset):
			return true
	return false


func _place_ambient_life() -> void:
	var folk := [
		["Market shopper", "spacer_explorer", Vector2i(21, 23), true],
		["Market shopper", "field_medic", Vector2i(25, 23), true],
		["Market shopper", "arena_rookie", Vector2i(22, 27), true],
		["Market shopper", "blind_scribe", Vector2i(26, 27), true],
		["Stall vendor", "scrap_tinkerer", Vector2i(20, 21), false],
		["Stall vendor", "tavern_keeper", Vector2i(27, 21), false],
		["Stall vendor", "alien_mystic", Vector2i(20, 30), false],
		["Dockhand", "engineer_datapad", Vector2i(29, 62), false],
		["Dockhand", "shipwright_wrench", Vector2i(37, 63), true],
		["Dockhand", "scrap_tinkerer", Vector2i(55, 62), true],
		["Dockhand", "spacer_explorer", Vector2i(23, 63), true],
		["Dockhand", "engineer_datapad", Vector2i(70, 62), true],
		["Dockhand", "scrap_tinkerer", Vector2i(33, 64), false],
		["Dockhand", "shipwright_wrench", Vector2i(26, 64), true],
		["Chapel pilgrim", "blind_scribe", Vector2i(45, 17), false],
		["Chapel pilgrim", "alien_mystic", Vector2i(49, 17), false],
		["Chapel pilgrim", "field_medic", Vector2i(46, 18), true],
		["Alley beggar", "arena_rookie", Vector2i(13, 15), false],
		["Alley beggar", "sallet_duelist", Vector2i(32, 28), false],
		["Alley beggar", "nightport_ace", Vector2i(66, 28), false],
		["Alley beggar", "blind_scribe", Vector2i(66, 41), false],
		["Lane walker", "field_medic", Vector2i(68, 38), true],
		["Lane walker", "spacer_explorer", Vector2i(47, 28), true],
		["Lane walker", "arena_rookie", Vector2i(40, 35), true],
		["Lane walker", "nightport_ace", Vector2i(60, 35), true],
		["Lane walker", "sallet_duelist", Vector2i(20, 35), true],
		["Lane walker", "field_medic", Vector2i(67, 24), true],
		["Gate watch", "imperial_knight", Vector2i(46, 50), true],
		["Servitor", "engineer_datapad", Vector2i(33, 20), true],
		["Servitor", "engineer_datapad", Vector2i(67, 22), true],
		["Bank clerk", "blind_scribe", Vector2i(76, 13), true],
		["Hangar servitor", "engineer_datapad", Vector2i(48, 60), true],
		["Market shopper", "sallet_duelist", Vector2i(24, 24), true],
		["Market shopper", "nightport_ace", Vector2i(22, 28), true],
		["Stall vendor", "tavern_keeper", Vector2i(26, 21), false],
	]
	var i := 0
	for folk_row in folk:
		var tile: Vector2i = folk_row[2]
		if not is_walkable(tile):
			tile = _nearest_open(tile)
		if tile.x < 0:
			continue
		_ambient("ambient_%d" % i, str(folk_row[0]), str(folk_row[1]), tile, bool(folk_row[3]))
		i += 1


func _nearest_open(origin: Vector2i) -> Vector2i:
	for radius in range(1, 5):
		for y in range(origin.y - radius, origin.y + radius + 1):
			for x in range(origin.x - radius, origin.x + radius + 1):
				var tile := Vector2i(x, y)
				if is_walkable(tile) and not building_tiles.has(tile):
					return tile
	return Vector2i(-1, -1)


func _ambient(id: String, npc_name: String, sprite: String, tile: Vector2i, wander: bool) -> void:
	npcs.append({
		"id": id,
		"name": npc_name,
		"sprite": sprite,
		"tile": tile,
		"ambient": true,
		"wander": wander,
	})


func _build_city_wall() -> void:
	for x in range(2, 94):
		_set_wall(Vector2i(x, 2))
		if x < 44 or x > 51:
			_set_wall(Vector2i(x, 53))
		_set_wall(Vector2i(x, 69))
	for y in range(2, 70):
		_set_wall(Vector2i(2, y))
		_set_wall(Vector2i(93, y))
	for x in range(44, 52):
		_carve_tile(Vector2i(x, 53))
		_door(Vector2i(x, 53), "city_gate")
		street_tiles[Vector2i(x, 53)] = true
		floor_zone[Vector2i(x, 53)] = "street"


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
