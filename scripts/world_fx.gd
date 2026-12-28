class_name WorldFx
extends Node2D

var kind: String = "banner"
var _t: float = 0.0
var body: Polygon2D
var glow: Polygon2D
var particles: CPUParticles2D


func setup(p_kind: String) -> void:
	kind = p_kind
	body = Polygon2D.new()
	glow = Polygon2D.new()
	add_child(glow)
	add_child(body)
	particles = CPUParticles2D.new()
	add_child(particles)
	_configure()


func _configure() -> void:
	particles.emitting = false
	match kind:
		"banner":
			body.polygon = PackedVector2Array([Vector2(-6, -28), Vector2(6, -28), Vector2(5, 2), Vector2(-5, 2)])
			body.color = Color("8a1f2a")
			glow.polygon = PackedVector2Array([Vector2(-2, -30), Vector2(2, -30), Vector2(2, -26), Vector2(-2, -26)])
			glow.color = Color("f0b429")
		"terminal":
			body.polygon = PackedVector2Array([Vector2(-10, -18), Vector2(10, -18), Vector2(10, 2), Vector2(-10, 2)])
			body.color = Color("16324c")
			glow.polygon = PackedVector2Array([Vector2(-7, -15), Vector2(7, -15), Vector2(7, -4), Vector2(-7, -4)])
			glow.color = Color(0.24, 0.78, 1.0, 0.7)
		"torch":
			body.polygon = PackedVector2Array([Vector2(-3, -16), Vector2(3, -16), Vector2(3, 2), Vector2(-3, 2)])
			body.color = Color("3a2a1c")
			glow.polygon = PackedVector2Array([Vector2(-5, -24), Vector2(5, -24), Vector2(3, -14), Vector2(-3, -14)])
			glow.color = Color(1.0, 0.55, 0.18, 0.85)
			_sparks(Color(1.0, 0.62, 0.2, 0.8), Vector2(0, -1), 10)
		"beacon":
			body.polygon = PackedVector2Array([Vector2(-4, -20), Vector2(4, -20), Vector2(5, 2), Vector2(-5, 2)])
			body.color = Color("243044")
			glow.polygon = PackedVector2Array([Vector2(-6, -26), Vector2(6, -26), Vector2(4, -18), Vector2(-4, -18)])
			glow.color = Color(0.3, 0.85, 1.0, 0.9)
		"radar":
			body.polygon = PackedVector2Array([Vector2(-12, -8), Vector2(12, -8), Vector2(12, 4), Vector2(-12, 4)])
			body.color = Color("1a2c40")
			glow.polygon = PackedVector2Array([Vector2(0, -6), Vector2(10, -2), Vector2(0, 2)])
			glow.color = Color(0.3, 0.9, 1.0, 0.8)
		"thruster":
			body.polygon = PackedVector2Array([Vector2(-14, -10), Vector2(14, -10), Vector2(10, 6), Vector2(-10, 6)])
			body.color = Color("2a3344")
			glow.polygon = PackedVector2Array([Vector2(-6, 4), Vector2(6, 4), Vector2(3, 14), Vector2(-3, 14)])
			glow.color = Color(0.4, 0.8, 1.0, 0.75)
			_sparks(Color(0.5, 0.85, 1.0, 0.7), Vector2(0, 1), 12)
		"dust":
			body.polygon = PackedVector2Array()
			_sparks(Color(0.78, 0.66, 0.42, 0.45), Vector2(1, -0.2), 18)
			particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			particles.emission_rect_extents = Vector2(80, 30)
		"ember":
			body.polygon = PackedVector2Array()
			_sparks(Color(1.0, 0.42, 0.12, 0.8), Vector2(0, -1), 16)
			particles.gravity = Vector2(0, -12)
		"lava":
			body.polygon = PackedVector2Array([Vector2(-18, -6), Vector2(18, -6), Vector2(14, 8), Vector2(-14, 8)])
			body.color = Color("c2410c")
			glow.polygon = PackedVector2Array([Vector2(-12, -3), Vector2(12, -3), Vector2(8, 5), Vector2(-8, 5)])
			glow.color = Color(1.0, 0.7, 0.2, 0.7)
		"salvage":
			body.polygon = PackedVector2Array([Vector2(-10, -8), Vector2(10, -10), Vector2(12, 4), Vector2(-8, 6)])
			body.color = Color("6b5a3a")
			glow.polygon = PackedVector2Array([Vector2(-3, -4), Vector2(3, -4), Vector2(3, 1), Vector2(-3, 1)])
			glow.color = Color("3ec6ff")
		"portal":
			body.polygon = PackedVector2Array([Vector2(-14, -4), Vector2(14, -4), Vector2(10, 8), Vector2(-10, 8)])
			body.color = Color("1d4f78")
			glow.polygon = PackedVector2Array([Vector2(-8, -2), Vector2(8, -2), Vector2(6, 5), Vector2(-6, 5)])
			glow.color = Color(0.3, 0.85, 1.0, 0.8)
		_:
			body.polygon = PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)])
			body.color = Color("334155")


func _sparks(color: Color, dir: Vector2, amount: int) -> void:
	particles.emitting = true
	particles.amount = amount
	particles.lifetime = 0.8
	particles.direction = dir
	particles.spread = 28
	particles.gravity = Vector2(0, 8)
	particles.initial_velocity_min = 10
	particles.initial_velocity_max = 22
	particles.color = color
	particles.scale_amount_min = 1.0
	particles.scale_amount_max = 2.0


func _process(delta: float) -> void:
	if body == null:
		return
	_t += delta
	match kind:
		"banner":
			body.rotation = deg_to_rad(sin(_t * 2.4) * 8.0)
		"terminal", "beacon", "portal":
			glow.modulate.a = 0.55 + 0.45 * (0.5 + 0.5 * sin(_t * 4.2))
		"torch":
			glow.scale = Vector2.ONE * (0.9 + 0.15 * sin(_t * 11.0))
			glow.modulate = Color(1, 0.8, 0.5, 0.7 + 0.3 * sin(_t * 13.0))
		"radar":
			glow.rotation += delta * 2.4
		"thruster":
			glow.scale.y = 0.85 + 0.25 * sin(_t * 9.0)
		"lava":
			body.modulate = Color(1.0, 0.7 + 0.2 * sin(_t * 3.0), 0.4, 1)
			glow.modulate.a = 0.5 + 0.4 * (0.5 + 0.5 * sin(_t * 5.0))
		"salvage":
			glow.modulate.a = 0.4 + 0.6 * (0.5 + 0.5 * sin(_t * 3.5))
		_:
			pass
