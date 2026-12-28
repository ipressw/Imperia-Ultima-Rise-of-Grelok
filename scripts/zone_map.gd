class_name ZoneMap
extends RefCounted

var zone_id: String = "station"
var width: int = 28
var height: int = 28
var walkable: Dictionary = {}
var portals: Dictionary = {}
var npcs: Array = []
var enemies: Array = []
var props: Array = []
var nodes: Array = []
var spawn: Vector2i = Vector2i(14, 14)
var backdrop: String = "space_station_hub"
var floor_a: Color = Color("1a2433")
var floor_b: Color = Color("223044")
var wall: Color = Color("0d1520")
var accent: Color = Color("3ec6ff")


func build(p_zone: String) -> void:
	zone_id = p_zone
	walkable.clear()
	portals.clear()
	npcs.clear()
	enemies.clear()
	props.clear()
	nodes.clear()
	match p_zone:
		"apartment":
			_build_apartment()
		"frontier":
			_build_frontier()
		"zuno":
			_build_zuno()
		_:
			_build_station()


func is_walkable(tile: Vector2i) -> bool:
	return bool(walkable.get(tile, false))


func in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < width and tile.y < height


func _fill_rect(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if x >= 0 and y >= 0 and x < width and y < height:
				walkable[Vector2i(x, y)] = true


func _block_rect(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			walkable.erase(Vector2i(x, y))


func _npc(id: String, tile: Vector2i, kind: String = "") -> void:
	var data: Dictionary = GameData.NPCS.get(id, {"name": id, "rig": "imperial"})
	npcs.append({
		"id": id,
		"name": str(data.get("name", id)),
		"rig": kind if not kind.is_empty() else str(data.get("rig", "imperial")),
		"tile": tile,
	})


func _enemy(key: String, enemy_id: String, tile: Vector2i, encounter: String, extras: Array = []) -> void:
	enemies.append({
		"key": key,
		"id": enemy_id,
		"tile": tile,
		"encounter": encounter,
		"pack": extras,
	})


func _prop(kind: String, tile: Vector2i) -> void:
	props.append({"kind": kind, "tile": tile})


func _node(id: String, tile: Vector2i) -> void:
	nodes.append({"id": id, "tile": tile})


func _build_station() -> void:
	width = 30
	height = 30
	backdrop = "space_station_hub"
	floor_a = Color("1b2738")
	floor_b = Color("24364c")
	wall = Color("0b121c")
	accent = Color("3ec6ff")
	_fill_rect(11, 11, 18, 18)
	_fill_rect(2, 2, 10, 10)
	_fill_rect(19, 2, 27, 10)
	_fill_rect(2, 19, 10, 27)
	_fill_rect(19, 19, 27, 27)
	_fill_rect(8, 8, 12, 12)
	_fill_rect(17, 8, 21, 12)
	_fill_rect(8, 17, 12, 21)
	_fill_rect(17, 17, 21, 21)
	_block_rect(5, 5, 6, 6)
	_block_rect(23, 5, 24, 6)
	spawn = Vector2i(14, 16)
	_npc("trainer", Vector2i(12, 13))
	_npc("bank", Vector2i(16, 13))
	_npc("commander", Vector2i(14, 12))
	_npc("weapons", Vector2i(4, 4))
	_npc("armor", Vector2i(7, 4))
	_npc("electromancy", Vector2i(4, 7))
	_npc("supplies", Vector2i(7, 7))
	_npc("shuttle", Vector2i(23, 4))
	_npc("shipwright", Vector2i(25, 7))
	_npc("hangar_clerk", Vector2i(21, 7))
	_npc("housing", Vector2i(4, 22))
	_npc("apartment_door", Vector2i(7, 24), "prop")
	_npc("arena", Vector2i(23, 22))
	_npc("lounge", Vector2i(25, 24))
	_prop("banner", Vector2i(13, 11))
	_prop("banner", Vector2i(16, 11))
	_prop("terminal", Vector2i(14, 14))
	_prop("torch", Vector2i(11, 15))
	_prop("torch", Vector2i(18, 15))
	_prop("beacon", Vector2i(3, 3))
	_prop("radar", Vector2i(26, 3))
	_prop("thruster", Vector2i(24, 8))
	_prop("terminal", Vector2i(5, 21))
	_prop("beacon", Vector2i(22, 21))
	_prop("portal", Vector2i(14, 18))


func _build_apartment() -> void:
	width = 12
	height = 12
	backdrop = "night_spaceport"
	floor_a = Color("2a241c")
	floor_b = Color("342c22")
	wall = Color("16120e")
	accent = Color("f0b429")
	_fill_rect(2, 2, 9, 9)
	spawn = Vector2i(5, 8)
	portals[Vector2i(5, 9)] = {"zone": "station", "spawn": Vector2i(7, 24)}
	_npc("housing", Vector2i(4, 4), "vendor")
	_prop("terminal", Vector2i(7, 4))
	_prop("torch", Vector2i(3, 5))
	_prop("portal", Vector2i(5, 9))


func _build_frontier() -> void:
	width = 32
	height = 32
	backdrop = "arid_frontier"
	floor_a = Color("8a6a3c")
	floor_b = Color("9a7844")
	wall = Color("5a4328")
	accent = Color("f0b429")
	_fill_rect(2, 2, 29, 29)
	_block_rect(8, 8, 10, 11)
	_block_rect(20, 6, 23, 9)
	_block_rect(6, 20, 9, 23)
	_block_rect(22, 21, 26, 24)
	spawn = Vector2i(16, 27)
	portals[Vector2i(16, 29)] = {"zone": "station", "spawn": Vector2i(23, 5), "shuttle": true}
	_npc("buyer", Vector2i(14, 16))
	_npc("settler", Vector2i(18, 15))
	_node("salvage_a", Vector2i(5, 14))
	_node("salvage_b", Vector2i(7, 17))
	_node("mine_a", Vector2i(4, 18))
	_enemy("frontier_pack_a", "frontier_raider", Vector2i(12, 12), "bazaar_raiders", ["frontier_raider"])
	_enemy("frontier_pack_b", "frontier_raider", Vector2i(20, 14), "bazaar_raiders", ["dune_stalker"])
	_enemy("frontier_stalker", "dune_stalker", Vector2i(9, 22), "dune_stalkers", ["dune_stalker"])
	_enemy("frontier_relay", "rogue_sentinel", Vector2i(24, 8), "relay_sentinels", ["rogue_sentinel"])
	_prop("dust", Vector2i(16, 16))
	_prop("dust", Vector2i(8, 10))
	_prop("torch", Vector2i(15, 18))
	_prop("beacon", Vector2i(16, 28))
	_prop("salvage", Vector2i(5, 14))
	_prop("salvage", Vector2i(7, 17))
	_prop("salvage", Vector2i(4, 18))
	_prop("portal", Vector2i(16, 29))
	_prop("banner", Vector2i(17, 16))


func _build_zuno() -> void:
	width = 30
	height = 30
	backdrop = "grelok_boss"
	floor_a = Color("3a2420")
	floor_b = Color("4a2c24")
	wall = Color("1a0e0c")
	accent = Color("e05a4f")
	_fill_rect(3, 3, 26, 26)
	_block_rect(8, 10, 11, 18)
	_block_rect(18, 10, 21, 18)
	_block_rect(13, 8, 16, 9)
	spawn = Vector2i(15, 24)
	portals[Vector2i(15, 26)] = {"zone": "station", "spawn": Vector2i(23, 5), "shuttle": true}
	_npc("zuno_scout", Vector2i(13, 22))
	_enemy("zuno_patrol_a", "zuno_brute", Vector2i(10, 16), "zuno_patrol", ["zuno_caster"])
	_enemy("zuno_patrol_b", "zuno_brute", Vector2i(20, 15), "zuno_patrol", ["zuno_brute"])
	_enemy("zuno_grelok", "grelok", Vector2i(15, 6), "grelok_boss", [])
	_prop("lava", Vector2i(9, 14))
	_prop("lava", Vector2i(20, 14))
	_prop("ember", Vector2i(15, 12))
	_prop("ember", Vector2i(12, 20))
	_prop("torch", Vector2i(14, 8))
	_prop("torch", Vector2i(16, 8))
	_prop("beacon", Vector2i(15, 25))
	_prop("portal", Vector2i(15, 26))
