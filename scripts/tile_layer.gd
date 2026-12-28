class_name TileLayer
extends Node2D

var game_map: GameMap
var sprites: Dictionary = {}
var explored: Dictionary = {}
var visible_tiles: Dictionary = {}
var hover: Vector2i = Vector2i(-1, -1)
var hover_rect: ColorRect


func setup(p_map: GameMap) -> void:
	game_map = p_map
	for child in get_children():
		child.queue_free()
	sprites.clear()
	var cache: Dictionary = {}
	for y in game_map.height:
		for x in game_map.width:
			var tile := Vector2i(x, y)
			var kind := game_map.tile_kind(tile)
			if not cache.has(kind):
				cache[kind] = load(GameData.tile_path(kind))
			var spr := Sprite2D.new()
			spr.texture = cache[kind]
			spr.centered = false
			spr.position = Vector2(x * Grid.TILE, y * Grid.TILE)
			if spr.texture:
				var sz := spr.texture.get_size()
				spr.scale = Vector2(float(Grid.TILE) / sz.x, float(Grid.TILE) / sz.y)
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(spr)
			sprites[tile] = spr
	hover_rect = ColorRect.new()
	hover_rect.size = Vector2(Grid.TILE, Grid.TILE)
	hover_rect.color = Color(1, 0.9, 0.4, 0.18)
	hover_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_rect.visible = false
	add_child(hover_rect)
	refresh_fow()


func set_hover(tile: Vector2i) -> void:
	hover = tile
	if hover_rect == null:
		return
	if game_map != null and game_map.in_bounds(tile):
		hover_rect.visible = true
		hover_rect.position = Vector2(tile.x * Grid.TILE, tile.y * Grid.TILE)
	else:
		hover_rect.visible = false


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


func is_visible_tile(tile: Vector2i) -> bool:
	return bool(visible_tiles.get(tile, false))


func is_explored(tile: Vector2i) -> bool:
	return bool(explored.get(tile, false))


func refresh_fow() -> void:
	for tile in sprites.keys():
		var spr: Sprite2D = sprites[tile]
		if bool(visible_tiles.get(tile, false)):
			var warm := Color(1.12, 1.06, 0.96)
			for light in game_map.lights:
				var lt: Vector2i = light["tile"]
				var dist := float(Grid.chebyshev(tile, lt))
				var rad := float(light.get("radius", 4.0))
				if dist <= rad:
					var glow: Color = light.get("color", Color.WHITE)
					warm = warm.lerp(glow, 0.22 * (1.0 - dist / maxf(rad, 1.0)))
			spr.modulate = warm
		elif bool(explored.get(tile, false)):
			spr.modulate = Color(0.62, 0.58, 0.52)
		else:
			spr.modulate = Color(0.40, 0.36, 0.32)
		if game_map.zone_id == "zuno":
			spr.modulate = spr.modulate.lightened(0.12)
