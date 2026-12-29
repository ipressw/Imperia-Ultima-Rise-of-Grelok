class_name Grid
extends RefCounted

const TILE := 64


static func tile_to_world(tile: Vector2i) -> Vector2:
	return Vector2(tile.x * TILE + TILE * 0.5, tile.y * TILE + TILE * 0.5)


static func world_to_tile(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / TILE)), int(floor(pos.y / TILE)))


static func chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func neighbors8(tile: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(-1, 2):
		for x in range(-1, 2):
			if x == 0 and y == 0:
				continue
			out.append(tile + Vector2i(x, y))
	return out


static func dir_from_keys() -> Vector2i:
	var x := 0
	var y := 0
	if Input.is_action_pressed("move_left"):
		x -= 1
	if Input.is_action_pressed("move_right"):
		x += 1
	if Input.is_action_pressed("move_up"):
		y -= 1
	if Input.is_action_pressed("move_down"):
		y += 1
	if Input.is_action_pressed("diag_nw"):
		return Vector2i(-1, -1)
	if Input.is_action_pressed("diag_ne"):
		return Vector2i(1, -1)
	if Input.is_action_pressed("diag_sw"):
		return Vector2i(-1, 1)
	if Input.is_action_pressed("diag_se"):
		return Vector2i(1, 1)
	return Vector2i(x, y)


static func bresenham(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	var x0 := a.x
	var y0 := a.y
	var x1 := b.x
	var y1 := b.y
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	while true:
		points.append(Vector2i(x0, y0))
		if x0 == x1 and y0 == y1:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
	return points


static func has_los(a: Vector2i, b: Vector2i, blocks: Callable) -> bool:
	var line := bresenham(a, b)
	for i in range(1, line.size() - 1):
		if bool(blocks.call(line[i])):
			return false
	return true


static func astar(start: Vector2i, goal: Vector2i, walkable: Callable, limit: int = 4000) -> Array[Vector2i]:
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
			var f := int(gscore.get(node, 9999)) + chebyshev(node, goal)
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
		for nxt in neighbors8(current):
			if not bool(walkable.call(nxt)):
				continue
			var step := 1
			var tentative := int(gscore.get(current, 9999)) + step
			if tentative < int(gscore.get(nxt, 9999)):
				came[nxt] = current
				gscore[nxt] = tentative
				if not open.has(nxt):
					open.append(nxt)
	return path
