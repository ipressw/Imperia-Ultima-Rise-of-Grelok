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
	width = 52
	height = 36
	floor_kind = "station_deck"
	wall_kind = "station_wall"
	interior_kind = "interior_floor"
	_fill_all_walls()
	# Center Plaza
	_carve(20, 13, 31, 22, true)
	# Trade Market
	_carve(2, 2, 17, 14, true)
	# Hangar Bay
	_carve(34, 2, 49, 14, false)
	# Housing
	_carve(2, 21, 17, 33, true)
	# Medbay / Cantina / Arena
	_carve(34, 21, 49, 33, true)
	# Corridors
	_carve(17, 7, 20, 9, false)
	_carve(31, 7, 34, 9, false)
	_carve(17, 26, 20, 28, false)
	_carve(31, 26, 34, 28, false)
	_carve(24, 22, 27, 26, false)
	_carve(8, 14, 10, 21, false)
	_carve(41, 14, 43, 21, false)
	_door(Vector2i(17, 8))
	_door(Vector2i(34, 8))
	_door(Vector2i(17, 27))
	_door(Vector2i(34, 27))
	_door(Vector2i(9, 14))
	_door(Vector2i(42, 14))
	_door(Vector2i(25, 22))
	spawn = Vector2i(25, 18)
	_npc("commander", Vector2i(25, 15))
	_npc("trainer", Vector2i(22, 17))
	_npc("bank", Vector2i(28, 17))
	_npc("weapons", Vector2i(5, 5))
	_npc("armor", Vector2i(9, 5))
	_npc("electromancy", Vector2i(5, 10))
	_npc("supplies", Vector2i(9, 10))
	_npc("shuttle", Vector2i(41, 5))
	_npc("shipwright", Vector2i(46, 8))
	_npc("hangar_clerk", Vector2i(37, 8))
	_npc("housing", Vector2i(5, 24))
	_npc("apartment_door", Vector2i(8, 30))
	_npc("arena", Vector2i(44, 24))
	_npc("lounge", Vector2i(38, 30))
	_prop("imperial_banner", Vector2i(22, 13), false)
	_prop("imperial_banner", Vector2i(29, 13), false)
	_prop("holo_pedestal", Vector2i(25, 19), true)
	_prop("street_lantern", Vector2i(21, 16), true)
	_prop("street_lantern", Vector2i(30, 16), true)
	_prop("station_wall_sconce", Vector2i(20, 14), false)
	_prop("station_wall_sconce", Vector2i(31, 14), false)
	_prop("station_sparking_conduit", Vector2i(31, 20), false)
	_prop("station_bulkhead_door", Vector2i(25, 22), false)
	_prop("station_bulkhead_door", Vector2i(17, 8), false)
	_prop("control_console", Vector2i(27, 14), true)
	_prop("brass_orrery", Vector2i(23, 20), true)
	_prop("market_stall", Vector2i(4, 7), true)
	_prop("market_stall", Vector2i(12, 7), true)
	_prop("potion_shelf", Vector2i(14, 11), true)
	_prop("iron_crate", Vector2i(15, 4), true)
	_prop("barrel_pallet", Vector2i(3, 12), true)
	_prop("signpost", Vector2i(16, 8), false)
	_prop("vault_door", Vector2i(29, 14), true)
	_prop("mechanic_workbench", Vector2i(45, 11), true)
	_prop("fuel_crate", Vector2i(36, 12), true)
	_prop("industrial_tank", Vector2i(48, 4), true)
	_prop("steam_grate", Vector2i(40, 12), false)
	_prop("arc_coil_tower", Vector2i(47, 12), true)
	_prop("crystal_cryotank", Vector2i(35, 4), true)
	_prop("bunk_bed", Vector2i(4, 28), true)
	_prop("locked_footlocker", Vector2i(6, 31), true)
	_prop("tavern_table", Vector2i(40, 29), true)
	_prop("forge_brazier", Vector2i(46, 31), true)
	_prop("gothic_shrine", Vector2i(48, 23), true)
	_prop("medbay_cryopod", Vector2i(35, 23), true)
	_prop("sandbag_barricade", Vector2i(43, 27), true)
	_ship("frontier_gunship", Vector2i(38, 4))
	_ship("starfighter_interceptor", Vector2i(43, 4))
	_ship("cargo_hauler", Vector2i(38, 10))
	_ship("rescue_dropship", Vector2i(43, 10))
	_ship("salvage_tug", Vector2i(46, 6))
	_ship("hover_tank", Vector2i(36, 7))
	_container("plaza_locker", Vector2i(30, 20), ["bandage", "scrap_metal", "heavy_arc_hammer"])
	_container("market_crate", Vector2i(3, 4), ["painkillers", "crossbow", "frontier_boarding_axe"])
	_light(Vector2i(21, 16), Color(1.0, 0.82, 0.45), 5.0)
	_light(Vector2i(30, 16), Color(1.0, 0.82, 0.45), 5.0)
	_light(Vector2i(47, 12), Color(0.35, 0.85, 1.0), 5.5)
	_light(Vector2i(46, 31), Color(1.0, 0.55, 0.22), 4.5)
	_light(Vector2i(25, 19), Color(0.45, 0.8, 1.0), 4.0)
	portals[Vector2i(8, 30)] = {"zone": "apartment", "spawn": Vector2i(8, 16), "need_apartment": true}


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
	portals[Vector2i(8, 17)] = {"zone": "station", "spawn": Vector2i(8, 29)}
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
	portals[Vector2i(24, 36)] = {"zone": "station", "spawn": Vector2i(41, 6), "shuttle": true}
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
	portals[Vector2i(24, 36)] = {"zone": "station", "spawn": Vector2i(41, 6), "shuttle": true}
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
