class_name CombatFx
extends Node2D

var kind: String = ""
var _t: float = 0.0
var _life: float = 0.4
var from_pos: Vector2 = Vector2.ZERO
var to_pos: Vector2 = Vector2.ZERO
var particles: CPUParticles2D


func burst(p_kind: String, origin: Vector2, target: Vector2) -> void:
	kind = p_kind
	from_pos = origin
	to_pos = target
	position = origin
	_t = 0.0
	_life = 0.45
	particles = CPUParticles2D.new()
	particles.one_shot = true
	particles.emitting = true
	particles.amount = 18
	particles.lifetime = 0.4
	particles.explosiveness = 0.95
	particles.spread = 180.0
	particles.gravity = Vector2(0, 20)
	add_child(particles)
	var vfx_path := "res://assets/spriteframes/vfx_%s.tres" % kind
	if ResourceLoader.exists(vfx_path):
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = load(vfx_path)
		anim.centered = true
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var ground := kind in ["frost_spikes", "shadow_cloak"]
		anim.offset = Vector2(0, -119) if ground else Vector2.ZERO
		var place := target if kind not in ["energy_shield", "shadow_cloak"] else origin
		anim.position = to_local(place) if place != Vector2.ZERO else Vector2.ZERO
		if ground:
			anim.position.y += 24.0
		var dir := target - origin
		if dir.length() > 0.1 and kind in ["arc_beam", "flame_jet", "chain_lightning", "grelok_dark_bolt"]:
			anim.rotation = dir.angle()
			anim.position = to_local(origin.lerp(target, 0.55))
		add_child(anim)
		anim.play("default")
		_life = 0.7 if kind == "acid_cloud" else 0.45
	if kind in ["slash", "chain_lightning", "arc_beam", "electromancy"]:
		var sprite := Sprite2D.new()
		sprite.texture = load(GameData.vfx_path("slash_arc" if kind == "slash" else "electro_bolt"))
		sprite.centered = true
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if sprite.texture:
			var s := 72.0 / float(sprite.texture.get_width())
			sprite.scale = Vector2(s, s)
		var dir := (target - origin)
		if dir.length() > 0.1:
			sprite.rotation = dir.angle()
			sprite.position = dir * 0.45
		add_child(sprite)
	match kind:
		"chain_lightning", "arc_beam", "electromancy":
			particles.color = Color(0.45, 0.85, 1.0)
			particles.initial_velocity_min = 30.0
			particles.initial_velocity_max = 70.0
		"flame_jet", "solar_burst":
			particles.color = Color(1.0, 0.5, 0.15)
			particles.initial_velocity_min = 24.0
			particles.initial_velocity_max = 60.0
		"acid_cloud":
			particles.color = Color(0.45, 0.9, 0.25)
			particles.lifetime = 0.7
			_life = 0.7
		"void_vortex":
			particles.color = Color(0.65, 0.3, 0.95)
		"frost_spikes":
			particles.color = Color(0.7, 0.9, 1.0)
		"energy_shield":
			particles.color = Color(0.4, 0.8, 1.0)
		"shockwave_ring", "knockback", "cleave":
			particles.color = Color(1.0, 0.82, 0.3)
		"auto_turret":
			particles.color = Color(1.0, 0.75, 0.3)
		"shadow_cloak":
			particles.color = Color(0.25, 0.2, 0.35)
		"medkit_heal":
			particles.color = Color(0.4, 0.95, 0.55)
		_:
			particles.color = Color(1, 1, 1)
	queue_redraw()
	get_tree().create_timer(_life + 0.05).timeout.connect(queue_free)


func _process(delta: float) -> void:
	_t += delta
	var a := clampf(1.0 - _t / _life, 0.0, 1.0)
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.modulate.a = a if kind != "acid_cloud" else 1.0
	queue_redraw()


func _draw() -> void:
	var a := clampf(1.0 - _t / _life, 0.0, 1.0)
	var local_to := to_local(to_pos) if to_pos != Vector2.ZERO else Vector2.ZERO
	match kind:
		"slash":
			pass
		"chain_lightning":
			_jagged(Vector2.ZERO, local_to, Color(0.55, 0.9, 1.0, a), 7)
		"arc_beam", "electromancy":
			draw_line(Vector2.ZERO, local_to, Color(0.4, 0.85, 1.0, a), 4.0)
			draw_line(Vector2.ZERO, local_to, Color(1, 1, 1, a), 1.5)
		"flame_jet":
			var dir := local_to.normalized()
			var side := Vector2(-dir.y, dir.x)
			var tip := dir * 90.0
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, tip + side * 28.0, tip - side * 28.0]), Color(1.0, 0.4, 0.1, a * 0.55))
		"acid_cloud":
			draw_circle(local_to, 22.0 + sin(_t * 10.0) * 3.0, Color(0.4, 0.85, 0.2, a * 0.4))
		"energy_shield":
			_hex(Vector2.ZERO, 26.0 + sin(_t * 8.0) * 2.0, Color(0.4, 0.85, 1.0, a))
		"void_vortex":
			draw_arc(local_to, 18.0 + _t * 20.0, _t * 8.0, _t * 8.0 + TAU * 0.8, 24, Color(0.7, 0.35, 1.0, a), 3.0)
		"shockwave_ring", "solar_burst":
			draw_arc(Vector2.ZERO, 10.0 + _t * 90.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.35, a), 3.0)
		"frost_spikes":
			for i in 6:
				var ang := float(i) / 6.0 * TAU + _t
				var p := local_to + Vector2(cos(ang), sin(ang)) * 16.0
				draw_line(local_to, p, Color(0.75, 0.92, 1.0, a), 2.0)
		"auto_turret":
			draw_circle(Vector2.ZERO, 6.0, Color(1.0, 0.8, 0.3, a))
			draw_line(Vector2.ZERO, local_to, Color(1.0, 0.7, 0.2, a), 2.0)
		_:
			draw_circle(local_to, 8.0, Color(1, 1, 1, a * 0.4))


func _jagged(a: Vector2, b: Vector2, color: Color, segs: int) -> void:
	var prev := a
	for i in range(1, segs + 1):
		var t := float(i) / float(segs)
		var p := a.lerp(b, t)
		if i < segs:
			p += Vector2(randf_range(-7, 7), randf_range(-7, 7))
		draw_line(prev, p, color, 2.0)
		prev = p


func _hex(center: Vector2, radius: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 6:
		var ang := float(i) / 6.0 * TAU - PI * 0.5
		pts.append(center + Vector2(cos(ang), sin(ang)) * radius)
	pts.append(pts[0])
	draw_polyline(pts, color, 2.0)
