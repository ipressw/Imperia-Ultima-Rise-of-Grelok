class_name Iso
extends RefCounted

const TILE_W := 64.0
const TILE_H := 32.0


static func tile_to_world(tile: Vector2i) -> Vector2:
	return Vector2((tile.x - tile.y) * TILE_W * 0.5, (tile.x + tile.y) * TILE_H * 0.5)


static func world_to_tile(pos: Vector2) -> Vector2i:
	var x := pos.x / (TILE_W * 0.5)
	var y := pos.y / (TILE_H * 0.5)
	return Vector2i(int(round((x + y) * 0.5)), int(round((y - x) * 0.5)))


static func diamond(center: Vector2, w: float = TILE_W, h: float = TILE_H) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -h * 0.5),
		center + Vector2(w * 0.5, 0),
		center + Vector2(0, h * 0.5),
		center + Vector2(-w * 0.5, 0),
	])


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func neighbors(tile: Vector2i) -> Array[Vector2i]:
	return [
		tile + Vector2i(1, 0),
		tile + Vector2i(-1, 0),
		tile + Vector2i(0, 1),
		tile + Vector2i(0, -1),
	]


static func facing_from_delta(delta: Vector2) -> String:
	if absf(delta.x) > absf(delta.y):
		return "east" if delta.x >= 0.0 else "west"
	return "south" if delta.y >= 0.0 else "north"


static func astar(start: Vector2i, goal: Vector2i, walkable: Callable, limit: int = 240) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if start == goal:
		return path
	var open: Array[Vector2i] = [start]
	var came: Dictionary = {}
	var gscore: Dictionary = {start: 0}
	var seen := 0
	while not open.is_empty() and seen < limit:
		seen += 1
		var best_i := 0
		var best_f := 1_000_000
		for i in open.size():
			var node: Vector2i = open[i]
			var f := int(gscore.get(node, 9999)) + manhattan(node, goal)
			if f < best_f:
				best_f = f
				best_i = i
		var current: Vector2i = open[best_i]
		open.remove_at(best_i)
		if current == goal:
			var cursor := current
			while cursor != start:
				path.push_front(cursor)
				cursor = came[cursor]
			return path
		for nxt in neighbors(current):
			if not bool(walkable.call(nxt)):
				continue
			var tentative := int(gscore.get(current, 9999)) + 1
			if tentative < int(gscore.get(nxt, 9999)):
				came[nxt] = current
				gscore[nxt] = tentative
				if not open.has(nxt):
					open.append(nxt)
	return path
