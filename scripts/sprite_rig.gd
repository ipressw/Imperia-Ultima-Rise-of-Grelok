class_name SpriteRig
extends Node2D

var kind: String = "player"
var facing: String = "south"
var anim: String = "idle"
var moving: bool = false
var _t: float = 0.0
var _flash: float = 0.0
var _slash: float = 0.0
var _cast: float = 0.0
var _recoil: float = 0.0
var _pose: float = 0.0

var shadow: Polygon2D
var cape: Polygon2D
var leg_l: Polygon2D
var leg_r: Polygon2D
var torso: Polygon2D
var arm_l: Polygon2D
var arm_r: Polygon2D
var head: Polygon2D
var visor: Polygon2D
var weapon: Polygon2D
var aura: Polygon2D
var dust: CPUParticles2D


func setup(p_kind: String) -> void:
	kind = p_kind
	_build()
	play("idle")


func play(name: String) -> void:
	anim = name
	match name:
		"attack":
			_slash = 0.28
		"cast":
			_cast = 0.42
		"hit":
			_recoil = 0.22
			_flash = 0.18
		"victory":
			_pose = 1.0
		"defeat":
			_pose = -1.0
		_:
			pass


func set_facing_from_vector(delta: Vector2) -> void:
	if delta.length() < 0.05:
		return
	facing = Iso.facing_from_delta(delta)
	scale.x = -1.0 if facing == "west" else 1.0


func _build() -> void:
	shadow = _poly(_shadow_pts(), Color(0, 0, 0, 0.35))
	cape = _poly(_cape_pts(), _cape_color())
	leg_l = _poly(_leg_pts(-5), _leg_color())
	leg_r = _poly(_leg_pts(5), _leg_color())
	torso = _poly(_torso_pts(), _torso_color())
	arm_l = _poly(_arm_pts(-9), _arm_color())
	arm_r = _poly(_arm_pts(9), _arm_color())
	head = _poly(_head_pts(), _head_color())
	visor = _poly(_visor_pts(), _visor_color())
	weapon = _poly(_weapon_pts(), _weapon_color())
	aura = _poly(_aura_pts(), Color(0.24, 0.78, 1.0, 0.0))
	dust = CPUParticles2D.new()
	dust.emitting = false
	dust.amount = 8
	dust.lifetime = 0.35
	dust.one_shot = false
	dust.explosiveness = 0.2
	dust.direction = Vector2(0, -1)
	dust.spread = 50
	dust.gravity = Vector2(0, 18)
	dust.initial_velocity_min = 8
	dust.initial_velocity_max = 18
	dust.scale_amount_min = 1.2
	dust.scale_amount_max = 2.2
	dust.color = Color(0.72, 0.62, 0.42, 0.55)
	add_child(dust)
	_apply_scale()


func _process(delta: float) -> void:
	if cape == null:
		return
	_t += delta
	_slash = maxf(0.0, _slash - delta)
	_cast = maxf(0.0, _cast - delta)
	_recoil = maxf(0.0, _recoil - delta)
	_flash = maxf(0.0, _flash - delta)
	var breath := sin(_t * 2.4) * 1.1
	var stride := sin(_t * 10.0) if moving or anim == "walk" else 0.0
	var sway := sin(_t * 3.1) * 3.0
	position.y = breath * 0.15 + (-4.0 if _pose > 0.0 else 0.0)
	if _pose < 0.0:
		rotation = 1.15
		modulate = Color(0.55, 0.55, 0.6, 0.9)
	else:
		rotation = 0.0
		modulate = Color(1.4, 1.4, 1.5, 1) if _flash > 0.0 else Color.WHITE
	cape.rotation = deg_to_rad(sway + stride * 4.0)
	cape.position.y = breath * 0.4
	leg_l.rotation = deg_to_rad(stride * 18.0)
	leg_r.rotation = deg_to_rad(-stride * 18.0)
	arm_l.rotation = deg_to_rad(-stride * 16.0 + breath)
	arm_r.rotation = deg_to_rad(stride * 16.0 - breath)
	torso.position.y = -18.0 + breath * 0.35
	head.position.y = -34.0 + breath * 0.45
	visor.position.y = head.position.y
	visor.modulate.a = 0.65 + 0.35 * (0.5 + 0.5 * sin(_t * 5.0))
	weapon.position = Vector2(12, -16 + breath * 0.3)
	weapon.rotation = deg_to_rad(-18.0 + sin(_t * 2.2) * 6.0)
	if _slash > 0.0:
		weapon.rotation = deg_to_rad(-80.0 + (0.28 - _slash) * 280.0)
		arm_r.rotation = deg_to_rad(-50.0)
		position.x = 6.0 * scale.x
	elif _cast > 0.0:
		weapon.modulate = Color(0.6, 0.9, 1.4, 1)
		aura.color.a = 0.18 + 0.22 * sin(_t * 22.0)
		aura.rotation += delta * 4.0
		arm_r.rotation = deg_to_rad(-70.0)
	else:
		weapon.modulate = Color.WHITE
		aura.color.a = 0.0
		position.x = 0.0
	if _recoil > 0.0:
		position.x = -7.0 * scale.x
	dust.emitting = moving and (kind == "player" or kind == "brute" or kind == "grelok")
	if _pose > 0.0:
		arm_l.rotation = deg_to_rad(-40.0)
		arm_r.rotation = deg_to_rad(40.0)


func _apply_scale() -> void:
	match kind:
		"grelok":
			scale = Vector2(1.35, 1.35)
		"brute":
			scale = Vector2(1.18, 1.18)
		"caster":
			scale = Vector2(1.12, 1.12)
		_:
			scale = Vector2(1.0, 1.0)


func _poly(pts: PackedVector2Array, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = color
	add_child(p)
	return p


func _shadow_pts() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-12, 2), Vector2(12, 2), Vector2(8, 7), Vector2(-8, 7)])


func _cape_pts() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-7, -26), Vector2(7, -26), Vector2(11, -4), Vector2(-10, -2)])


func _leg_pts(x: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x - 3, -12), Vector2(x + 3, -12), Vector2(x + 3, 1), Vector2(x - 3, 1)])


func _torso_pts() -> PackedVector2Array:
	var w := 9.0 if kind != "brute" and kind != "grelok" else 12.0
	return PackedVector2Array([Vector2(-w, -28), Vector2(w, -28), Vector2(w - 1, -12), Vector2(-w + 1, -12)])


func _arm_pts(x: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x - 2.4, -27), Vector2(x + 2.4, -27), Vector2(x + 2.2, -12), Vector2(x - 2.2, -12)])


func _head_pts() -> PackedVector2Array:
	var r := 7.0 if kind != "grelok" else 8.5
	return PackedVector2Array([Vector2(-r, -42), Vector2(r, -42), Vector2(r, -30), Vector2(-r, -30)])


func _visor_pts() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-5, -38), Vector2(6, -38), Vector2(6, -34), Vector2(-5, -34)])


func _weapon_pts() -> PackedVector2Array:
	if kind == "grelok" or kind == "caster":
		return PackedVector2Array([Vector2(0, -28), Vector2(3, -28), Vector2(3, 6), Vector2(0, 6)])
	if kind == "brute":
		return PackedVector2Array([Vector2(0, -8), Vector2(10, -10), Vector2(11, -4), Vector2(1, -2)])
	return PackedVector2Array([Vector2(0, -18), Vector2(3, -18), Vector2(4, 8), Vector2(-1, 8)])


func _aura_pts() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-16, -40), Vector2(16, -40), Vector2(18, -6), Vector2(-18, -6)])


func _cape_color() -> Color:
	match kind:
		"player":
			return Color("6b4a2a")
		"imperial":
			return Color("1d4f78")
		"vendor":
			return Color("5a3a28")
		"brute", "caster":
			return Color("3a2a22")
		"grelok":
			return Color("2a1020")
		_:
			return Color("334155")


func _torso_color() -> Color:
	match kind:
		"player":
			return Color("8a6a3e")
		"imperial":
			return Color("2a6f9a")
		"vendor":
			return Color("7a5a32")
		"brute":
			return Color("6a5340")
		"caster":
			return Color("4a2a48")
		"grelok":
			return Color("3a1830")
		_:
			return Color("4b5d73")


func _leg_color() -> Color:
	return _torso_color().darkened(0.18)


func _arm_color() -> Color:
	return _torso_color().lightened(0.05)


func _head_color() -> Color:
	match kind:
		"brute", "caster":
			return Color("7a6248")
		"grelok":
			return Color("5a3040")
		"imperial":
			return Color("c9b08a")
		_:
			return Color("d2b48c")


func _visor_color() -> Color:
	match kind:
		"grelok", "caster":
			return Color("c44cff")
		"brute":
			return Color("e05a4f")
		"imperial":
			return Color("3ec6ff")
		_:
			return Color("3aa0e0")


func _weapon_color() -> Color:
	match kind:
		"grelok", "caster":
			return Color("b44cff")
		"brute":
			return Color("c4a070")
		_:
			return Color("9ad8ff")
