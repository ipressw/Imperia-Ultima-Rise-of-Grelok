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
	var target_w := float(size.x * Grid.TILE) * float(data.get("width_scale", 1.18))
	var s := target_w / maxf(float(tex.get_width()), 1.0)
	var max_h := float(data.get("max_height", 0.0))
	if max_h > 0.0:
		s = minf(s, max_h / maxf(float(tex.get_height()), 1.0))
	sprite.scale = Vector2(s, s)
	sprite.position = Vector2(-float(tex.get_width()) * s * 0.5, -float(tex.get_height()) * s + 8.0)
