class_name BuildingNode
extends Node2D

var data: Dictionary = {}
var sprite: Sprite2D
var shadow: Sprite2D
var showing_cutaway: bool = false


func setup(p_data: Dictionary) -> void:
	data = p_data
	var origin: Vector2i = data.get("origin", Vector2i.ZERO)
	var size: Vector2i = data.get("size", Vector2i(4, 4))
	position = Vector2((float(origin.x) + float(size.x) * 0.5) * Grid.TILE, float(origin.y + size.y) * Grid.TILE)
	shadow = Sprite2D.new()
	shadow.texture = load(GameData.vfx_path("contact_shadow"))
	shadow.centered = true
	shadow.position = Vector2(0, -6)
	shadow.z_index = -1
	if shadow.texture:
		var sw := float(size.x * Grid.TILE) * 0.55 / float(shadow.texture.get_width())
		shadow.scale = Vector2(sw, sw * 0.28)
		shadow.modulate = Color(1, 1, 1, 0.45)
	if bool(data.get("hull_fit", false)):
		shadow.visible = false
	add_child(shadow)
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	_apply_texture(false)


func set_cutaway(on: bool) -> void:
	if on == showing_cutaway:
		return
	if on and str(data.get("cutaway", "")) == "":
		return
	_apply_texture(on)


func contains_tile(tile: Vector2i) -> bool:
	var origin: Vector2i = data.get("origin", Vector2i.ZERO)
	var size: Vector2i = data.get("size", Vector2i.ZERO)
	return tile.x >= origin.x and tile.y >= origin.y and tile.x < origin.x + size.x and tile.y < origin.y + size.y


func _apply_texture(cutaway: bool) -> void:
	showing_cutaway = cutaway
	var path := str(data.get("cutaway", "")) if cutaway else str(data.get("sprite", ""))
	if path == "":
		path = str(data.get("sprite", ""))
	var tex: Texture2D = load(path)
	sprite.texture = tex
	if tex == null:
		return
	var size: Vector2i = data.get("size", Vector2i(4, 4))
	if bool(data.get("hull_fit", false)):
		_fit_hull_viewport(tex, size)
		return
	var target_w := float(size.x * Grid.TILE) * float(data.get("width_scale", 1.18))
	var s := target_w / maxf(float(tex.get_width()), 1.0)
	var max_h := float(data.get("max_height", 0.0))
	if max_h > 0.0:
		s = minf(s, max_h / maxf(float(tex.get_height()), 1.0))
	sprite.scale = Vector2(s, s)
	sprite.position = Vector2(-float(tex.get_width()) * s * 0.5, -float(tex.get_height()) * s + 8.0)


func _fit_hull_viewport(tex: Texture2D, size: Vector2i) -> void:
	# Keep the window inside the hull band: plating on both sides, nothing on the floor or past the outer edge.
	var hull_left := float(data.get("hull_left", 0.0))
	var hull_right := float(data.get("hull_right", hull_left + float(Grid.TILE)))
	var pad := float(data.get("hull_pad", 12.0))
	var max_w := maxf(8.0, hull_right - hull_left - pad * 2.0)
	var max_h := float(data.get("max_height", 140.0))
	var s := max_w / maxf(float(tex.get_width()), 1.0)
	if max_h > 0.0:
		s = minf(s, max_h / maxf(float(tex.get_height()), 1.0))
	sprite.scale = Vector2(s, s)
	var drawn_w := float(tex.get_width()) * s
	var drawn_h := float(tex.get_height()) * s
	var world_left := hull_left + pad + (max_w - drawn_w) * 0.5
	var world_top := position.y - float(size.y * Grid.TILE) * 0.5 - drawn_h * 0.5
	sprite.position = Vector2(world_left - position.x, world_top - position.y)
