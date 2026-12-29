class_name PropNode
extends Node2D

var kind: String = "iron_crate"
var sprite: Sprite2D
var anim: AnimatedSprite2D
var shadow: Sprite2D
var glow: Sprite2D
var light: PointLight2D
var particles: CPUParticles2D
var _t: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _foot_y: float = 24.0
var _sprite_y: float = 0.0
var is_ship: bool = false


func setup(p_kind: String, ship: bool = false) -> void:
	kind = p_kind
	is_ship = ship
	_foot_y = Grid.TILE * 0.38
	shadow = Sprite2D.new()
	shadow.texture = load(GameData.vfx_path("contact_shadow"))
	shadow.centered = true
	shadow.position = Vector2(0, _foot_y)
	shadow.z_index = -1
	if shadow.texture:
		var sw := (148.0 if ship else 42.0) / float(shadow.texture.get_width())
		shadow.scale = Vector2(sw, sw * 0.8)
	add_child(shadow)
	var target_h := 96.0 if not ship else 196.0
	if kind in ["iron_crate", "fuel_crate", "locked_footlocker", "barrel_pallet", "tavern_table", "sandbag_barricade", "steam_grate", "zuno_lava_bridge", "arid_dust_devil", "crate_stack"]:
		target_h = 70.0
	elif kind in ["kiosk_crimson", "kiosk_cyan", "kiosk_amber", "kiosk_green", "market_stall"]:
		target_h = 148.0
	elif kind in ["sodium_lamp", "holo_sign"]:
		target_h = 112.0
	elif kind == "cargo_loader":
		target_h = 86.0
	elif kind == "bulkhead_gate":
		target_h = 132.0
	elif kind == "imperial_statue":
		target_h = 168.0
	elif kind == "atmosphere_scrubber" or kind == "coolant_pipes":
		target_h = 118.0
	elif kind == "docking_clamp":
		target_h = 118.0
	elif kind == "air_vent":
		target_h = 52.0
	var frames_path := GameData.spriteframes_path(kind)
	if frames_path != "" and ResourceLoader.exists(frames_path):
		anim = AnimatedSprite2D.new()
		anim.sprite_frames = load(frames_path)
		anim.centered = true
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var frame_h := 256.0
		var start_anim := _first_anim()
		if anim.sprite_frames and start_anim != "":
			var frame_tex: Texture2D = anim.sprite_frames.get_frame_texture(start_anim, 0)
			if frame_tex:
				frame_h = float(frame_tex.get_height())
		if kind == "zuno_citadel_gate":
			target_h = 96.0
		var s := target_h / maxf(frame_h, 1.0)
		_base_scale = Vector2(s, s)
		anim.scale = _base_scale
		var baseline := 188.0 if kind == "zuno_citadel_gate" else frame_h - 4.0
		anim.offset = Vector2(0, frame_h * 0.5 - baseline)
		anim.position = Vector2(0, _foot_y)
		add_child(anim)
		if kind == "zuno_citadel_gate":
			anim.animation = "open"
			anim.frame = 0
			anim.stop()
		elif start_anim != "":
			anim.play(start_anim)
		sprite = null
	else:
		sprite = Sprite2D.new()
		var path := GameData.sprite_path(kind)
		var tex: Texture2D = load(path)
		sprite.texture = tex
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if tex:
			var s := target_h / maxf(float(tex.get_height()), 1.0)
			_base_scale = Vector2(s, s)
			sprite.scale = _base_scale
			var foot := Vector2(float(tex.get_width()) * 0.5, float(tex.get_height()) - 4.0)
			sprite.position = Vector2(-foot.x * s, _foot_y - foot.y * s)
			_sprite_y = sprite.position.y
		add_child(sprite)
	glow = Sprite2D.new()
	glow.texture = load(GameData.vfx_path("light_glow_warm"))
	glow.modulate = Color(1, 1, 1, 0)
	glow.z_index = -1
	glow.position = Vector2(0, -8)
	if glow.texture:
		var gs := 90.0 / float(glow.texture.get_width())
		glow.scale = Vector2(gs, gs)
	add_child(glow)
	particles = CPUParticles2D.new()
	particles.emitting = false
	add_child(particles)
	_configure()


func _first_anim() -> String:
	if anim == null or anim.sprite_frames == null:
		return ""
	for anim_name in ["default", "burn", "pulse", "open"]:
		if anim.sprite_frames.has_animation(anim_name):
			return anim_name
	return ""


func play_gate(opening: bool) -> void:
	if anim == null or kind != "zuno_citadel_gate":
		return
	anim.play("open" if opening else "close")


func _configure() -> void:
	match kind:
		"street_lantern", "forge_brazier", "station_wall_sconce", "sodium_lamp":
			_add_light(GameData.vfx_path("light_glow_warm"), Color(1.0, 0.78, 0.42), 1.15)
			glow.texture = load(GameData.vfx_path("light_glow_warm"))
			glow.modulate = Color(1.0, 0.78, 0.4, 0.35)
			_embers(Color(1.0, 0.55, 0.18, 0.8), 8)
		"arc_coil_tower", "control_console", "holo_pedestal", "crystal_cryotank", "medbay_cryopod", "arid_energy_core_node", "station_sparking_conduit", "holo_sign":
			_add_light(GameData.vfx_path("light_glow_cyan"), Color(0.45, 0.9, 1.0), 1.05)
			glow.texture = load(GameData.vfx_path("light_glow_cyan"))
			glow.modulate = Color(0.4, 0.85, 1.0, 0.4)
			_embers(Color(0.45, 0.9, 1.0, 0.9), 8)
		"steam_grate", "air_vent", "atmosphere_scrubber":
			_steam()
		"brass_orrery":
			glow.modulate = Color(1.0, 0.85, 0.4, 0.22)
		_:
			if is_ship:
				_add_light(GameData.vfx_path("light_glow_warm"), Color(1.0, 0.55, 0.25), 0.7)
				glow.modulate = Color(1.0, 0.55, 0.2, 0.28)
				_embers(Color(1.0, 0.6, 0.25, 0.55), 6)


func _add_light(path: String, color: Color, energy: float) -> void:
	light = PointLight2D.new()
	light.texture = load(path)
	light.color = color
	light.energy = energy
	light.texture_scale = 1.35
	light.position = Vector2(0, -6)
	add_child(light)


func _process(delta: float) -> void:
	_t += delta
	match kind:
		"street_lantern", "forge_brazier", "station_wall_sconce", "sodium_lamp":
			var flicker := 0.95 + sin(_t * 11.0) * 0.08 + sin(_t * 17.0) * 0.05
			if light:
				light.energy = flicker
			glow.modulate.a = 0.28 + sin(_t * 9.0) * 0.06
		"arc_coil_tower":
			if light:
				light.energy = 0.85 + absf(sin(_t * 14.0)) * 0.4
			if sprite:
				sprite.modulate = Color(0.85 + absf(sin(_t * 18.0)) * 0.3, 0.95, 1.15)
		"crystal_cryotank", "medbay_cryopod", "holo_pedestal", "control_console":
			if light:
				light.energy = 0.9 + sin(_t * 2.4) * 0.12
			if sprite:
				sprite.position.y = _sprite_y + sin(_t * 1.6) * 1.2
		"imperial_banner":
			if sprite:
				sprite.rotation = sin(_t * 2.0) * 0.08
				sprite.skew = sin(_t * 2.6) * 0.06
		"brass_orrery":
			if sprite:
				sprite.rotation = sin(_t * 0.8) * 0.12
				sprite.modulate = Color(1.05, 1.0, 0.85 + sin(_t * 3.0) * 0.1)
		_:
			if is_ship:
				if sprite:
					sprite.position.y = _sprite_y + sin(_t * 2.2) * 2.4
				if light:
					light.energy = 0.55 + sin(_t * 6.0) * 0.12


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
