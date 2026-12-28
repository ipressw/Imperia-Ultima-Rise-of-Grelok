class_name PropNode
extends Node2D

var kind: String = "iron_crate"
var sprite: Sprite2D
var glow: Sprite2D
var particles: CPUParticles2D
var _t: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var is_ship: bool = false


func setup(p_kind: String, ship: bool = false) -> void:
	kind = p_kind
	is_ship = ship
	sprite = Sprite2D.new()
	var path := GameData.sprite_path(kind)
	var tex: Texture2D = load(path)
	sprite.texture = tex
	var target_h := 52.0 if not ship else 46.0
	if tex:
		var s := target_h / maxf(float(tex.get_height()), 1.0)
		_base_scale = Vector2(s, s)
		sprite.scale = _base_scale
	sprite.centered = true
	sprite.offset = Vector2(0, -target_h * 0.28)
	add_child(sprite)
	glow = Sprite2D.new()
	glow.texture = _glow_tex()
	glow.modulate = Color(1, 1, 1, 0)
	glow.z_index = -1
	add_child(glow)
	particles = CPUParticles2D.new()
	particles.emitting = false
	add_child(particles)
	_configure()


func _configure() -> void:
	match kind:
		"street_lantern", "forge_brazier":
			glow.modulate = Color(1.0, 0.72, 0.28, 0.55)
			_embers(Color(1.0, 0.55, 0.18, 0.8), 8)
		"arc_coil_tower":
			glow.modulate = Color(0.3, 0.85, 1.0, 0.55)
			_embers(Color(0.45, 0.9, 1.0, 0.9), 12)
		"steam_grate":
			_steam()
		"crystal_cryotank", "medbay_cryopod", "holo_pedestal":
			glow.modulate = Color(0.4, 0.85, 1.0, 0.45)
			_embers(Color(0.55, 0.9, 1.0, 0.7), 7)
		"imperial_banner":
			pass
		"brass_orrery":
			glow.modulate = Color(1.0, 0.85, 0.4, 0.28)
		_:
			if is_ship:
				glow.modulate = Color(1.0, 0.55, 0.2, 0.35)
				_embers(Color(1.0, 0.6, 0.25, 0.55), 6)


func _process(delta: float) -> void:
	_t += delta
	match kind:
		"street_lantern", "forge_brazier":
			var flicker := 0.45 + sin(_t * 11.0) * 0.08 + sin(_t * 17.0) * 0.05
			glow.modulate.a = flicker
			glow.scale = Vector2.ONE * (1.4 + sin(_t * 9.0) * 0.08)
		"arc_coil_tower":
			glow.modulate.a = 0.4 + absf(sin(_t * 14.0)) * 0.35
			sprite.modulate = Color(0.85 + absf(sin(_t * 18.0)) * 0.3, 0.95, 1.15)
		"crystal_cryotank", "medbay_cryopod", "holo_pedestal":
			glow.modulate.a = 0.3 + sin(_t * 2.4) * 0.15
			sprite.position.y = sin(_t * 1.6) * 1.2
		"imperial_banner":
			sprite.rotation = sin(_t * 2.0) * 0.08
			sprite.skew = sin(_t * 2.6) * 0.06
		"brass_orrery":
			sprite.rotation = sin(_t * 0.8) * 0.12
			sprite.modulate = Color(1.05, 1.0, 0.85 + sin(_t * 3.0) * 0.1)
		_:
			if is_ship:
				sprite.position.y = sin(_t * 2.2) * 2.4
				glow.modulate.a = 0.25 + sin(_t * 6.0) * 0.12
				sprite.modulate = Color(1.0, 0.95 + sin(_t * 8.0) * 0.05, 0.9)


func _embers(color: Color, amount: int) -> void:
	particles.emitting = true
	particles.amount = amount
	particles.lifetime = 0.9
	particles.direction = Vector2(0, -1)
	particles.spread = 18.0
	particles.initial_velocity_min = 8.0
	particles.initial_velocity_max = 18.0
	particles.gravity = Vector2(0, -6)
	particles.color = color
	particles.position = Vector2(0, -18)


func _steam() -> void:
	particles.emitting = true
	particles.amount = 10
	particles.lifetime = 1.2
	particles.direction = Vector2(0, -1)
	particles.spread = 12.0
	particles.initial_velocity_min = 10.0
	particles.initial_velocity_max = 20.0
	particles.gravity = Vector2(0, -10)
	particles.color = Color(0.85, 0.9, 0.95, 0.35)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.position = Vector2(0, -8)


func _glow_tex() -> Texture2D:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 48:
		for x in 48:
			var nx := (x - 24) / 24.0
			var ny := (y - 24) / 24.0
			var d := nx * nx + ny * ny
			if d <= 1.0:
				img.set_pixel(x, y, Color(1, 1, 1, (1.0 - d) * 0.9))
	return ImageTexture.create_from_image(img)
