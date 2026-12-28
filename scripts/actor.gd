class_name ActorSprite
extends Node2D

var sprite_key: String = "imperial_knight"
var facing_left: bool = false
var anim: String = "idle"
var body: Sprite2D
var shadow: Sprite2D
var aura: Sprite2D
var dust: CPUParticles2D
var alert_label: Label
var _t: float = 0.0
var _flash: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _busy_anim: bool = false


func setup(p_key: String, p_height: float = 56.0) -> void:
	sprite_key = p_key
	shadow = Sprite2D.new()
	shadow.texture = _blob_tex(Color(0, 0, 0, 0.45), 28, 12)
	shadow.position = Vector2(0, 10)
	shadow.z_index = -1
	add_child(shadow)
	aura = Sprite2D.new()
	aura.texture = _blob_tex(Color(0.35, 0.75, 1.0, 0.0), 36, 36)
	aura.position = Vector2(0, -8)
	add_child(aura)
	body = Sprite2D.new()
	var tex: Texture2D = load(GameData.sprite_path(sprite_key))
	body.texture = tex
	if tex:
		var h := float(tex.get_height())
		var s := p_height / maxf(h, 1.0)
		_base_scale = Vector2(s, s)
		body.scale = _base_scale
	body.centered = true
	body.offset = Vector2(0, -p_height * 0.35)
	add_child(body)
	dust = CPUParticles2D.new()
	dust.emitting = false
	dust.one_shot = true
	dust.amount = 10
	dust.lifetime = 0.35
	dust.explosiveness = 0.9
	dust.direction = Vector2(0, -1)
	dust.spread = 50.0
	dust.initial_velocity_min = 12.0
	dust.initial_velocity_max = 28.0
	dust.gravity = Vector2(0, 40)
	dust.scale_amount_min = 1.5
	dust.scale_amount_max = 3.0
	dust.color = Color(0.72, 0.62, 0.42, 0.7)
	dust.position = Vector2(0, 8)
	add_child(dust)
	alert_label = Label.new()
	alert_label.position = Vector2(-8, -p_height - 6)
	alert_label.add_theme_font_size_override("font_size", 16)
	alert_label.add_theme_color_override("font_color", Color("f0b429"))
	alert_label.visible = false
	add_child(alert_label)
	play("idle")


func set_alert(state: String) -> void:
	match state:
		"alert":
			alert_label.text = "?"
			alert_label.visible = true
			alert_label.add_theme_color_override("font_color", Color("f0b429"))
		"hostile":
			alert_label.text = "!"
			alert_label.visible = true
			alert_label.add_theme_color_override("font_color", Color("e05a4f"))
		_:
			alert_label.visible = false


func face_toward(delta: Vector2) -> void:
	if absf(delta.x) > 0.1:
		facing_left = delta.x < 0.0
		if body:
			body.flip_h = facing_left


func play(name: String) -> void:
	anim = name


func play_walk_to(dest: Vector2) -> void:
	_busy_anim = true
	play("walk")
	var start := position
	face_toward(dest - start)
	dust.restart()
	dust.emitting = true
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", dest, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(_walk_pose, 0.0, 1.0, 0.12)
	await tween.finished
	body.scale = _base_scale
	body.rotation = 0.0
	body.offset = Vector2(0, -absf(_base_scale.y) * 20.0)
	_busy_anim = false
	play("idle")


func play_attack(toward: Vector2) -> void:
	_busy_anim = true
	play("attack")
	face_toward(toward - position)
	var dir := (toward - position).normalized()
	var origin := position
	var tween := create_tween()
	tween.tween_property(self, "position", origin - dir * 6.0, 0.05)
	tween.tween_property(self, "position", origin + dir * 14.0, 0.06)
	tween.tween_property(self, "position", origin, 0.07)
	await tween.finished
	_busy_anim = false
	play("idle")


func play_cast() -> void:
	_busy_anim = true
	play("cast")
	aura.modulate = Color(0.45, 0.85, 1.0, 0.85)
	var tween := create_tween()
	tween.tween_property(aura, "scale", Vector2(1.6, 1.6), 0.12)
	tween.tween_property(aura, "modulate:a", 0.0, 0.16)
	tween.parallel().tween_property(aura, "scale", Vector2.ONE, 0.16)
	await tween.finished
	_busy_anim = false
	play("idle")


func play_hit(from: Vector2) -> void:
	_flash = 0.18
	var dir := (position - from).normalized()
	var origin := position
	var tween := create_tween()
	tween.tween_property(self, "position", origin + dir * 8.0, 0.05)
	tween.tween_property(self, "position", origin, 0.07)
	_spawn_burst(Color(0.85, 0.15, 0.12), origin)


func play_death() -> void:
	play("death")
	_spawn_burst(Color(1.0, 0.55, 0.15), position)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(0.2, 0.2), 0.28)
	tween.tween_property(self, "modulate:a", 0.0, 0.28)
	await tween.finished


func _walk_pose(t: float) -> void:
	var hop := sin(t * PI) * 7.0
	var squash := 1.0 + sin(t * PI) * 0.08
	var stretch := 1.0 - sin(t * PI) * 0.06
	body.scale = Vector2(_base_scale.x * squash, _base_scale.y * stretch)
	body.position = Vector2(0, -hop)
	body.rotation = (-0.08 if facing_left else 0.08) * sin(t * PI)


func _process(delta: float) -> void:
	_t += delta
	if _flash > 0.0:
		_flash -= delta
		body.modulate = Color(1.6, 1.4, 1.4) if int(_flash * 30.0) % 2 == 0 else Color(1.4, 0.4, 0.4)
	elif not _busy_anim:
		body.modulate = Color.WHITE
	if anim == "idle" and not _busy_anim:
		var breath := 1.0 + sin(_t * 2.4) * 0.025
		var sway := sin(_t * 1.3) * 0.03
		body.scale = Vector2(_base_scale.x * breath, _base_scale.y * (2.0 - breath))
		body.rotation = sway
		body.position = Vector2(sin(_t * 1.1) * 0.6, 0)


func _spawn_burst(color: Color, at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = 14
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.gravity = Vector2(0, 60)
	p.color = color
	p.position = Vector2.ZERO
	add_child(p)
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)


func _blob_tex(color: Color, w: int, h: int) -> Texture2D:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx := w * 0.5
	var cy := h * 0.5
	for y in h:
		for x in w:
			var nx := (x - cx) / cx
			var ny := (y - cy) / cy
			var d := nx * nx + ny * ny
			if d <= 1.0:
				var a := color.a * (1.0 - d)
				img.set_pixel(x, y, Color(color.r, color.g, color.b, a))
	return ImageTexture.create_from_image(img)
