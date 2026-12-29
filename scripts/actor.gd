class_name ActorSprite
extends Node2D

var sprite_key: String = "imperial_knight"
var body: Sprite2D
var anim: AnimatedSprite2D
var shadow: Sprite2D
var alert_label: Label
var flash_rect: ColorRect
var height_px: float = 88.0
var facing: int = 1
var _idle_t: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var _foot_y: float = 24.0
var alive: bool = true
var awareness: String = "none"
var talking: bool = false
var _anim_busy: bool = false


func setup(p_key: String, p_height: float = 88.0) -> void:
	sprite_key = p_key
	height_px = p_height
	_foot_y = Grid.TILE * 0.38
	shadow = Sprite2D.new()
	shadow.texture = load(GameData.vfx_path("contact_shadow"))
	shadow.centered = true
	shadow.position = Vector2(0, _foot_y)
	shadow.z_index = -1
	if shadow.texture:
		var sw := 46.0 / float(shadow.texture.get_width())
		shadow.scale = Vector2(sw, sw * 0.85)
	add_child(shadow)
	var frames_path := GameData.spriteframes_path(sprite_key)
	if frames_path != "" and ResourceLoader.exists(frames_path):
		anim = AnimatedSprite2D.new()
		anim.sprite_frames = load(frames_path)
		anim.centered = true
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim.offset = Vector2(0, -124)
		add_child(anim)
		_place_anim()
		_play_anim("idle")
	else:
		body = Sprite2D.new()
		body.texture = load(GameData.sprite_path(sprite_key))
		body.centered = false
		body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(body)
		_place_body()
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.size = Vector2(height_px * 0.7, height_px)
	flash_rect.position = Vector2(-height_px * 0.35, _foot_y - height_px)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)
	alert_label = Label.new()
	alert_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alert_label.position = Vector2(-10, _foot_y - height_px - 16)
	alert_label.add_theme_font_size_override("font_size", 18)
	alert_label.add_theme_color_override("font_color", Color("f2d27a"))
	alert_label.visible = false
	add_child(alert_label)
	_base_pos = position


func _scale_for_height() -> float:
	return height_px / 256.0


func _place_anim() -> void:
	if anim == null:
		return
	var s := _scale_for_height()
	anim.scale = Vector2(s * float(facing), s)
	anim.position = Vector2(0, _foot_y)
	anim.offset = Vector2(0, -124)


func _place_body() -> void:
	if body == null or body.texture == null:
		return
	var tex_h := float(body.texture.get_height())
	var tex_w := float(body.texture.get_width())
	var s := height_px / maxf(tex_h, 1.0)
	body.scale = Vector2(s * float(facing), s)
	var foot := Vector2(tex_w * 0.5, tex_h - 4.0)
	body.position = Vector2(-foot.x * s if facing > 0 else foot.x * s, _foot_y - foot.y * s)


func set_alert(state: String) -> void:
	set_awareness(state)


func set_awareness(state: String) -> void:
	awareness = state
	if alert_label == null:
		return
	match state:
		"alert":
			alert_label.text = "?"
			alert_label.visible = true
			alert_label.add_theme_color_override("font_color", Color("f2d27a"))
		"hostile":
			alert_label.text = "!"
			alert_label.visible = true
			alert_label.add_theme_color_override("font_color", Color("e25b4a"))
		_:
			alert_label.visible = false


func set_talking(on: bool) -> void:
	talking = on
	if not alive or _anim_busy:
		return
	if talking and anim and anim.sprite_frames and anim.sprite_frames.has_animation("talk"):
		_play_anim("talk")
	else:
		_play_anim("idle")


func _process(delta: float) -> void:
	if not alive:
		return
	_idle_t += delta
	if anim:
		_place_anim()
	elif body and body.texture:
		var breath := 1.0 + sin(_idle_t * 2.2) * 0.02
		var sway := sin(_idle_t * 1.35) * 0.7
		var s := height_px / maxf(float(body.texture.get_height()), 1.0)
		body.scale = Vector2(s * float(facing), s * breath)
		var foot := Vector2(float(body.texture.get_width()) * 0.5, float(body.texture.get_height()) - 4.0)
		body.position = Vector2(-foot.x * s if facing > 0 else foot.x * s, _foot_y - foot.y * s * breath)
		body.position.x += sway * 0.2
	if alert_label and alert_label.visible:
		alert_label.position.y = _foot_y - height_px - 16 + sin(_idle_t * 6.0) * 2.0
		alert_label.scale = Vector2.ONE * (1.0 + sin(_idle_t * 7.0) * 0.08)


func face_toward(delta: Vector2) -> void:
	if absf(delta.x) > 0.1:
		facing = -1 if delta.x < 0.0 else 1
		_place_anim()
		_place_body()


func play_walk_to(world_pos: Vector2, duration: float = 0.16) -> void:
	await walk_to(world_pos, duration)


func walk_to(world_pos: Vector2, duration: float = 0.16) -> void:
	face_toward(world_pos - position)
	_play_anim("walk")
	var hop := create_tween()
	hop.tween_property(self, "position:y", position.y - 7.0, duration * 0.45).set_trans(Tween.TRANS_SINE)
	hop.tween_property(self, "position:y", world_pos.y, duration * 0.55).set_trans(Tween.TRANS_SINE)
	var slide := create_tween()
	slide.tween_property(self, "position:x", world_pos.x, duration)
	await slide.finished
	position = world_pos
	_base_pos = world_pos
	_play_anim("talk" if talking else "idle")


func play_attack(target: Vector2) -> void:
	face_toward(target - position)
	var swing := "attack"
	if anim and anim.sprite_frames and not anim.sprite_frames.has_animation("attack") and anim.sprite_frames.has_animation("cast"):
		swing = "cast"
	await _play_once(swing)
	var dir := (target - position).normalized()
	var start := position
	var tw := create_tween()
	tw.tween_property(self, "position", start + dir * 14.0, 0.08)
	tw.tween_property(self, "position", start, 0.1)
	await tw.finished
	position = start
	_play_anim("idle")


func play_cast() -> void:
	await _play_once("cast" if anim and anim.sprite_frames and anim.sprite_frames.has_animation("cast") else "attack")
	var target_node: CanvasItem = anim if anim else body
	if target_node:
		var tw := create_tween()
		tw.tween_property(target_node, "modulate", Color(0.55, 0.9, 1.2), 0.08)
		tw.tween_property(target_node, "modulate", Color.WHITE, 0.16)
		await tw.finished
	_play_anim("idle")


func play_hit(from: Vector2) -> void:
	var dir := (position - from).normalized()
	var start := position
	flash_rect.color = Color(1, 1, 1, 0.55)
	_play_once("hit")
	var tw := create_tween()
	tw.tween_property(self, "position", start + dir * 8.0, 0.06)
	tw.parallel().tween_property(flash_rect, "color:a", 0.0, 0.14)
	tw.tween_property(self, "position", start, 0.08)
	await tw.finished
	position = start
	if alive:
		_play_anim("idle")


func play_death() -> void:
	alive = false
	if alert_label:
		alert_label.visible = false
	await _play_once("death")
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	await tw.finished
	visible = false


func show_damage(amount: int, crit: bool = false) -> void:
	var label := Label.new()
	label.text = str(amount)
	label.position = Vector2(-8, _foot_y - height_px - 8)
	label.add_theme_font_size_override("font_size", 16 if not crit else 20)
	label.add_theme_color_override("font_color", Color("f0d48a") if not crit else Color("ff7a4a"))
	add_child(label)
	var tw := create_tween()
	tw.tween_property(label, "position:y", label.position.y - 22.0, 0.55)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.55)
	tw.tween_callback(label.queue_free)


func play_dazed() -> void:
	_play_anim("dazed" if anim and anim.sprite_frames and anim.sprite_frames.has_animation("dazed") else "idle")


func _play_anim(anim_name: String) -> void:
	if anim == null or anim.sprite_frames == null:
		return
	if not anim.sprite_frames.has_animation(anim_name):
		anim_name = "idle" if anim.sprite_frames.has_animation("idle") else "default"
	if anim.sprite_frames.has_animation(anim_name):
		anim.play(anim_name)


func _play_once(anim_name: String) -> void:
	if anim == null or anim.sprite_frames == null or not anim.sprite_frames.has_animation(anim_name):
		return
	_anim_busy = true
	anim.play(anim_name)
	await anim.animation_finished
	_anim_busy = false
