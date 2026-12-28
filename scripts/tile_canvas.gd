extends Node2D

var zone: ZoneMap


func setup(p_zone: ZoneMap) -> void:
	zone = p_zone
	queue_redraw()


func _draw() -> void:
	if zone == null:
		return
	for y in zone.height:
		for x in zone.width:
			var tile := Vector2i(x, y)
			var center := Iso.tile_to_world(tile)
			var pts := Iso.diamond(center)
			if zone.is_walkable(tile):
				var col := zone.floor_a if (x + y) % 2 == 0 else zone.floor_b
				if zone.portals.has(tile):
					col = zone.accent.darkened(0.35)
				draw_colored_polygon(pts, col)
				draw_polyline(pts + PackedVector2Array([pts[0]]), zone.accent.darkened(0.55), 1.0)
			else:
				draw_colored_polygon(pts, zone.wall)
