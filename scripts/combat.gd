extends Node2D

const GRID_W := 10
const GRID_H := 8

var encounter: Dictionary
var units: Array = []
var tiles: Node2D
var actors: Node2D
var camera: Camera2D
var hud_layer: CanvasLayer
var ct_label: Label
var log_label: Label
var vitals_label: Label
var menu_box: VBoxContainer
var submenu: String = "root"
var selected_tile: Vector2i = Vector2i(-1, -1)
var hover_tile: Vector2i = Vector2i(0, 0)
var mode: String = "idle"
var move_tiles: Array[Vector2i] = []
var attack_tiles: Array[Vector2i] = []
var active_index: int = -1
var busy: bool = false
var combat_over: bool = false
var moved_this_turn: bool = false
var acted_this_turn: bool = false
var player_guarding: bool = false
var static_shield: bool = false
var overcharge: bool = false
var first_player_turn: bool = true
var pending_skill: String = ""
var loot_lines: Array[String] = []
var floaters: Array = []


func _ready() -> void:
	encounter = GameState.pending_encounter.duplicate(true)
	if encounter.is_empty():
		encounter = {
			"id": "bazaar_raiders",
			"title": "Brute Raiders",
			"enemies": ["frontier_raider"],
			"backdrop": "arid_frontier",
			"can_retreat": true,
			"arena": false,
			"wager": 0,
		}
	_spawn_units()
	_build_world()
	_build_ui()
	_log("Tactical contact: %s" % str(encounter.get("title", "Encounter")))
	_advance_until_player()


func _spawn_units() -> void:
	units.clear()
	var scale := 1.0 + GameState.total_skills() / 900.0
	units.append({
		"uid": "player",
		"name": GameState.spacer_name,
		"team": "player",
		"hp": int(round(GameState.hp)),
		"max_hp": int(round(GameState.max_hp())),
		"speed": 10 + int(GameState.skill_value("Tactics & Defense") / 25.0),
		"ct": 40.0,
		"tile": Vector2i(1, 4),
		"facing": "east",
		"rig": "player",
		"move": 3 + int(GameState.skill_value("Tactics & Defense") / 40.0),
		"attack_range": _player_range(),
		"alive": true,
	})
	var slot := 0
	for enemy_id in encounter.get("enemies", []):
		var base: Dictionary = GameData.ENEMIES.get(str(enemy_id), GameData.ENEMIES["frontier_raider"]).duplicate(true)
		var hp := int(round(float(base.get("hp", 40)) * scale))
		units.append({
			"uid": "e%d" % slot,
			"id": str(enemy_id),
			"name": str(base.get("name", "Foe")),
			"team": "enemy",
			"hp": hp,
			"max_hp": hp,
			"damage": int(round(float(base.get("damage", 8)) * (0.9 + scale * 0.15))),
			"speed": int(base.get("speed", 10)),
			"ct": 10.0 + slot * 8.0,
			"tile": Vector2i(8, 2 + slot * 2),
			"facing": "west",
			"rig": str(base.get("rig", "brute")),
			"move": int(base.get("move", 3)),
			"attack_range": int(base.get("attack_range", 1)),
			"caster": bool(base.get("caster", false)),
			"credits": int(base.get("credits", 0)),
			"xp_skill": str(base.get("xp_skill", "Tactics & Defense")),
			"boss": bool(base.get("boss", false)),
			"alive": true,
		})
		slot += 1


func _player_range() -> int:
	match GameState.weapon_class():
		"blaster":
			return 4
		"wand":
			return 3
		_:
			return 1


func _build_world() -> void:
	var bg := Sprite2D.new()
	bg.texture = load(GameData.art_path(str(encounter.get("backdrop", "arid_frontier"))))
	bg.centered = true
	bg.z_index = -20
	bg.modulate = Color(0.5, 0.55, 0.62, 1)
	var tex_size := bg.texture.get_size()
	bg.scale = Vector2.ONE * (1200.0 / maxf(tex_size.x, 1.0))
	bg.position = Iso.tile_to_world(Vector2i(5, 4))
	add_child(bg)
	var tw := create_tween().set_loops()
	tw.tween_property(bg, "modulate", Color(0.58, 0.64, 0.74, 1), 1.7)
	tw.tween_property(bg, "modulate", Color(0.46, 0.5, 0.58, 1), 1.7)

	tiles = Node2D.new()
	tiles.z_index = -5
	add_child(tiles)
	tiles.draw.connect(_draw_grid)

	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	for unit in units:
		var node := Node2D.new()
		node.position = Iso.tile_to_world(unit["tile"])
		actors.add_child(node)
		var rig := SpriteRig.new()
		node.add_child(rig)
		rig.setup(str(unit.get("rig", "brute")))
		rig.scale.x = -1.0 if str(unit.get("facing", "east")) == "west" else 1.0
		unit["node"] = node
		unit["sprite"] = rig
		var tag := Label.new()
		tag.text = str(unit.get("name", ""))
		tag.position = Vector2(-34, -56)
		tag.add_theme_font_size_override("font_size", 11)
		tag.add_theme_color_override("font_color", UIKit.COBALT if unit["team"] == "player" else UIKit.DANGER)
		node.add_child(tag)
		unit["tag"] = tag

	camera = Camera2D.new()
	camera.position = Iso.tile_to_world(Vector2i(5, 4))
	camera.zoom = Vector2(1.2, 1.2)
	add_child(camera)
	camera.make_current()


func _build_ui() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var root := Control.new()
	UIKit.full_rect(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	UIKit.apply_theme(root)

	var ct := UIKit.panel()
	ct.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ct.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ct.offset_left = -300
	ct.offset_right = 300
	ct.offset_top = 6
	ct.offset_bottom = 32
	root.add_child(ct)
	ct_label = UIKit.label("CT", 12, UIKit.COBALT, HORIZONTAL_ALIGNMENT_CENTER)
	ct_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	ct_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ct.add_child(ct_label)

	var vitals := UIKit.panel()
	vitals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals.position = Vector2(8, 8)
	vitals.custom_minimum_size = Vector2(210, 0)
	root.add_child(vitals)
	vitals_label = UIKit.label("", 12, UIKit.TEXT)
	vitals_label.custom_minimum_size = Vector2(194, 0)
	vitals.add_child(vitals_label)

	var log_panel := UIKit.panel()
	log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	log_panel.offset_left = 8
	log_panel.offset_top = -78
	log_panel.offset_right = 360
	log_panel.offset_bottom = -8
	root.add_child(log_panel)
	log_label = UIKit.label("", 12, UIKit.TEXT)
	log_label.custom_minimum_size = Vector2(330, 0)
	log_panel.add_child(log_label)

	var menu := UIKit.panel()
	menu.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	menu.offset_left = -168
	menu.offset_top = -210
	menu.offset_right = -8
	menu.offset_bottom = -8
	root.add_child(menu)
	menu_box = UIKit.vbox(4)
	menu.add_child(menu_box)
	_refresh_ui()


func _draw_grid() -> void:
	for y in GRID_H:
		for x in GRID_W:
			var tile := Vector2i(x, y)
			var center := Iso.tile_to_world(tile)
			var pts := Iso.diamond(center)
			var col := Color("243044") if (x + y) % 2 == 0 else Color("1c2838")
			if move_tiles.has(tile):
				col = Color(0.18, 0.42, 0.78, 0.95)
			elif attack_tiles.has(tile):
				col = Color(0.72, 0.22, 0.28, 0.95) if pending_skill != "Electromancy" else Color(0.18, 0.72, 0.82, 0.95)
			if tile == hover_tile:
				col = col.lightened(0.18)
			tiles.draw_colored_polygon(pts, col)
			tiles.draw_polyline(pts + PackedVector2Array([pts[0]]), Color("3ec6ff").darkened(0.4), 1.0)


func _process(delta: float) -> void:
	hover_tile = Iso.world_to_tile(get_global_mouse_position())
	tiles.queue_redraw()
	_sync_vitals()
	for floater in floaters:
		floater["t"] = float(floater.get("t", 0.0)) + delta
		var lab: Label = floater["node"]
		lab.position.y -= 18.0 * delta
		lab.modulate.a = 1.0 - float(floater["t"]) / 0.9
	floaters = floaters.filter(func(f): return float(f.get("t", 0.0)) < 0.9)
	for floater in floaters:
		pass
	for child in actors.get_children():
		if child is Label and child.modulate.a <= 0.02:
			child.queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if busy or combat_over:
		return
	if event.is_action_pressed("cancel_action"):
		mode = "idle"
		pending_skill = ""
		_clear_ranges()
		_refresh_menu()
		return
	var click := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click = true
	elif event is InputEventScreenTouch and event.pressed:
		click = true
	if not click:
		return
	var tile := Iso.world_to_tile(get_global_mouse_position())
	_on_tile(tile)


func _on_tile(tile: Vector2i) -> void:
	if not _in_grid(tile):
		return
	selected_tile = tile
	if mode == "move" and move_tiles.has(tile):
		_player_move(tile)
	elif mode == "target" and attack_tiles.has(tile):
		_player_target(tile)


func _advance_until_player() -> void:
	if combat_over:
		return
	if _living("enemy").is_empty():
		_victory()
		return
	if _player_unit().is_empty() or not bool(_player_unit().get("alive", false)):
		_defeat()
		return
	var guard := 0
	while guard < 80:
		guard += 1
		for unit in units:
			if bool(unit.get("alive", false)):
				unit["ct"] = float(unit.get("ct", 0.0)) + float(unit.get("speed", 10))
		var ready: Dictionary = {}
		var best := -1.0
		for i in units.size():
			var unit: Dictionary = units[i]
			if bool(unit.get("alive", false)) and float(unit.get("ct", 0.0)) >= 100.0 and float(unit.get("ct", 0.0)) > best:
				best = float(unit.get("ct", 0.0))
				ready = unit
				active_index = i
		if ready.is_empty():
			continue
		ready["ct"] = float(ready.get("ct", 0.0)) - 100.0
		_refresh_ui()
		if str(ready.get("team", "")) == "player":
			_begin_player_turn()
			return
		_enemy_act(ready)
		if combat_over:
			return
		if _living("enemy").is_empty():
			_victory()
			return
		if not bool(_player_unit().get("alive", false)):
			_defeat()
			return
	_begin_player_turn()


func _begin_player_turn() -> void:
	moved_this_turn = false
	acted_this_turn = false
	mode = "idle"
	pending_skill = ""
	_clear_ranges()
	GameState.mana = minf(GameState.max_mana(), GameState.mana + GameState.mana_regen())
	GameState.stamina = minf(GameState.max_stamina(), GameState.stamina + 8.0 + GameState.skill_value("Resilience") * 0.05)
	player_guarding = false
	static_shield = false
	_log("Your turn. Mana regen %.1f%s" % [GameState.mana_regen(), "  ·  heavy armor choke" if GameState.armor_weight() == "heavy" else ""])
	_refresh_ui()


func _refresh_ui() -> void:
	_sync_vitals()
	_refresh_ct()
	_refresh_menu()
	_refresh_tags()


func _sync_vitals() -> void:
	var p := _player_unit()
	if not p.is_empty():
		p["hp"] = int(round(GameState.hp))
		p["max_hp"] = int(round(GameState.max_hp()))
	if vitals_label:
		vitals_label.text = "%s\nHP %.0f/%.0f  MP %.0f/%.0f\n%s  ·  %s (%s)\nRegen %.1f" % [
			GameState.spacer_name, GameState.hp, GameState.max_hp(), GameState.mana, GameState.max_mana(),
			GameData.item_name(GameState.equipped_weapon) if GameState.equipped_weapon else "Unarmed",
			GameData.item_name(GameState.equipped_armor) if GameState.equipped_armor else "None",
			GameState.armor_weight(), GameState.mana_regen(),
		]


func _refresh_ct() -> void:
	var forecast: Array = []
	var snapshot: Array = []
	for unit in units:
		if bool(unit.get("alive", false)):
			snapshot.append({"name": unit["name"], "ct": float(unit["ct"]), "speed": float(unit["speed"]), "team": unit["team"]})
	for _i in 6:
		var best_i := -1
		var best_wait := 9999.0
		for i in snapshot.size():
			var need := maxf(0.0, 100.0 - float(snapshot[i]["ct"]))
			var wait := need / maxf(1.0, float(snapshot[i]["speed"]))
			if wait < best_wait:
				best_wait = wait
				best_i = i
		if best_i < 0:
			break
		forecast.append(str(snapshot[best_i]["name"]))
		snapshot[best_i]["ct"] = float(snapshot[best_i]["ct"]) + float(snapshot[best_i]["speed"]) * best_wait - 100.0
		for j in snapshot.size():
			if j != best_i:
				snapshot[j]["ct"] = float(snapshot[j]["ct"]) + float(snapshot[j]["speed"]) * best_wait
	if ct_label:
		ct_label.text = "CT  " + "  →  ".join(forecast)


func _refresh_tags() -> void:
	for unit in units:
		var tag: Label = unit.get("tag")
		if tag:
			tag.text = "%s  %d" % [unit.get("name", ""), max(int(unit.get("hp", 0)), 0)]


func _refresh_menu() -> void:
	for child in menu_box.get_children():
		child.queue_free()
	if combat_over:
		_menu_btn("Continue", _leave)
		UIKit.focus_first(menu_box)
		return
	if busy:
		menu_box.add_child(UIKit.label("Acting...", 12, UIKit.MUTED))
		return
	match submenu:
		"action":
			_menu_btn("Attack", _choose_attack)
			_menu_btn("Electromancy", _open_electro)
			_menu_btn("Skills", _open_skills)
			_menu_btn("Items", _open_items)
			_menu_btn("Back", _root_menu)
		"electro":
			menu_box.add_child(UIKit.label("Wand/staff required", 11, UIKit.COBALT))
			_menu_btn("Spark Bolt 8", _prep_spark)
			_menu_btn("Chain Arc 14", _prep_chain)
			_menu_btn("Static Shield 10", _static_shield)
			_menu_btn("Overcharge 12", _overcharge)
			_menu_btn("Back", _open_action)
		"skills":
			_menu_btn("Cleave 6", _prep_cleave)
			_menu_btn("Focused Shot 5", _prep_shot)
			_menu_btn("Triage 8", _triage)
			_menu_btn("Ambush 7", _prep_ambush)
			_menu_btn("Guard", _guard)
			_menu_btn("Back", _open_action)
		"items":
			_menu_btn("Med-Stim %d" % GameState.count_item("med_stim"), _use_stim)
			_menu_btn("Trauma %d" % GameState.count_item("trauma_kit"), _use_trauma)
			_menu_btn("Mana Cell %d" % GameState.count_item("mana_cell"), _use_cell)
			_menu_btn("Back", _open_action)
		_:
			_menu_btn("Move", _choose_move)
			_menu_btn("Action", _open_action)
			_menu_btn("Wait", _end_player_turn)
			if bool(encounter.get("can_retreat", true)):
				_menu_btn("Retreat", _retreat)
	UIKit.focus_first(menu_box)


func _menu_btn(text: String, cb: Callable) -> void:
	var b := UIKit.wide_button(text, 30)
	b.pressed.connect(cb)
	menu_box.add_child(b)


func _root_menu() -> void:
	submenu = "root"
	mode = "idle"
	_clear_ranges()
	_refresh_menu()


func _open_action() -> void:
	submenu = "action"
	_refresh_menu()


func _open_electro() -> void:
	submenu = "electro"
	_refresh_menu()


func _open_skills() -> void:
	submenu = "skills"
	_refresh_menu()


func _open_items() -> void:
	submenu = "items"
	_refresh_menu()


func _choose_move() -> void:
	if moved_this_turn:
		_log("Already moved.")
		return
	mode = "move"
	move_tiles = _reachable(_player_unit()["tile"], int(_player_unit().get("move", 3)))
	attack_tiles.clear()
	tiles.queue_redraw()
	_log("Select a blue tile.")


func _choose_attack() -> void:
	if acted_this_turn:
		_log("Already acted.")
		return
	pending_skill = "Attack"
	mode = "target"
	attack_tiles = _range_tiles(_player_unit()["tile"], _player_range())
	move_tiles.clear()
	tiles.queue_redraw()
	_log("Select a red target tile.")


func _prep_spark() -> void:
	_prep_spell("Spark Bolt", 3)


func _prep_chain() -> void:
	_prep_spell("Chain Arc", 3)


func _prep_spell(skill_name: String, rng: int) -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	pending_skill = skill_name
	mode = "target"
	attack_tiles = _range_tiles(_player_unit()["tile"], rng)
	move_tiles.clear()
	tiles.queue_redraw()


func _prep_cleave() -> void:
	if GameState.weapon_class() != "blade":
		_log("Arc-Blade Cleave needs a blade equipped.")
		return
	pending_skill = "Cleave"
	mode = "target"
	attack_tiles = _range_tiles(_player_unit()["tile"], 1)
	_refresh_ranges()


func _prep_shot() -> void:
	if GameState.weapon_class() != "blaster":
		_log("Focused Shot needs a blaster equipped.")
		return
	pending_skill = "Focused Shot"
	mode = "target"
	attack_tiles = _range_tiles(_player_unit()["tile"], 4)
	_refresh_ranges()


func _prep_ambush() -> void:
	pending_skill = "Ambush"
	mode = "target"
	attack_tiles = _range_tiles(_player_unit()["tile"], max(1, _player_range()))
	_refresh_ranges()


func _refresh_ranges() -> void:
	move_tiles.clear()
	tiles.queue_redraw()


func _player_move(tile: Vector2i) -> void:
	busy = true
	_refresh_menu()
	var unit := _player_unit()
	var path := Iso.astar(unit["tile"], tile, func(t: Vector2i) -> bool: return _in_grid(t) and (_unit_at(t).is_empty() or t == unit["tile"] or t == tile))
	await _animate_path(unit, path)
	unit["tile"] = tile
	moved_this_turn = true
	mode = "idle"
	_clear_ranges()
	busy = false
	if acted_this_turn:
		_end_player_turn()
	else:
		_refresh_ui()


func _player_target(tile: Vector2i) -> void:
	var target := _unit_at(tile)
	if target.is_empty() or str(target.get("team", "")) != "enemy":
		_log("No hostile on that tile.")
		return
	busy = true
	_refresh_menu()
	await _resolve_player_skill(target)
	acted_this_turn = true
	first_player_turn = false
	mode = "idle"
	pending_skill = ""
	_clear_ranges()
	busy = false
	if _living("enemy").is_empty():
		_victory()
		return
	if moved_this_turn:
		_end_player_turn()
	else:
		submenu = "root"
		_refresh_ui()


func _resolve_player_skill(target: Dictionary) -> void:
	var p := _player_unit()
	_face(p, target["tile"])
	match pending_skill:
		"Attack":
			if not _spend(0.0, 8.0):
				return
			await _animate_attack(p, target, false)
			var skill := _attack_skill()
			var power := 6.0 + GameState.weapon_damage() + GameState.skill_value(skill) * 0.12
			_deal(target, power, skill, p)
		"Spark Bolt":
			if not _spend(8.0, 2.0):
				return
			await _animate_attack(p, target, true)
			var power := 10.0 + GameState.weapon_damage() * 0.6 + GameState.skill_value("Electromancy") * 0.22
			_deal(target, power, "Electromancy", p)
		"Chain Arc":
			if not _spend(14.0, 3.0):
				return
			await _animate_attack(p, target, true)
			var power := 8.0 + GameState.skill_value("Electromancy") * 0.18
			for enemy in _living("enemy"):
				_deal(enemy, power, "Electromancy", p)
		"Cleave":
			if not _spend(6.0, 10.0):
				return
			await _animate_attack(p, target, false)
			var power := 12.0 + GameState.weapon_damage() + GameState.skill_value("Arc-Blades") * 0.2
			_deal(target, power, "Arc-Blades", p)
		"Focused Shot":
			if not _spend(5.0, 8.0):
				return
			await _animate_attack(p, target, false)
			var power := 12.0 + GameState.weapon_damage() + GameState.skill_value("Marksmanship") * 0.22
			_deal(target, power, "Marksmanship", p)
		"Ambush":
			if not _spend(7.0, 9.0):
				return
			await _animate_attack(p, target, false)
			var power := 10.0 + GameState.weapon_damage() * 0.8 + GameState.skill_value("Stealth & Recon") * 0.24
			if first_player_turn:
				power *= 1.45
			_deal(target, power, "Stealth & Recon", p)
		_:
			pass


func _static_shield() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(10.0, 2.0):
		return
	static_shield = true
	_player_rig().play("cast")
	GameState.try_gain_skill("Electromancy")
	_float(player_node(), "Shield", UIKit.COBALT)
	acted_this_turn = true
	_after_self_action()


func _overcharge() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(12.0, 2.0):
		return
	overcharge = true
	_player_rig().play("cast")
	GameState.try_gain_skill("Electromancy")
	acted_this_turn = true
	_after_self_action()


func _triage() -> void:
	if not _spend(8.0, 4.0):
		return
	var heal := 16.0 + GameState.skill_value("Med-Tech") * 0.35
	GameState.hp = minf(GameState.max_hp(), GameState.hp + heal)
	GameState.try_gain_skill("Med-Tech")
	_float(player_node(), "+%.0f" % heal, UIKit.OK)
	acted_this_turn = true
	_after_self_action()


func _guard() -> void:
	player_guarding = true
	GameState.stamina = minf(GameState.max_stamina(), GameState.stamina + 12.0)
	GameState.try_gain_skill("Tactics & Defense")
	acted_this_turn = true
	_after_self_action()


func _use_stim() -> void:
	_use_item("med_stim")


func _use_trauma() -> void:
	_use_item("trauma_kit")


func _use_cell() -> void:
	_use_item("mana_cell")


func _use_item(item_id: String) -> void:
	if GameState.count_item(item_id) <= 0:
		_log("None left.")
		return
	_log(GameState.use_consumable(item_id))
	acted_this_turn = true
	_after_self_action()


func _after_self_action() -> void:
	submenu = "root"
	if moved_this_turn:
		_end_player_turn()
	else:
		_refresh_ui()


func _end_player_turn() -> void:
	submenu = "root"
	mode = "idle"
	_clear_ranges()
	_advance_until_player()


func _enemy_act(unit: Dictionary) -> void:
	var player := _player_unit()
	if player.is_empty():
		return
	var dist := Iso.manhattan(unit["tile"], player["tile"])
	if dist > int(unit.get("attack_range", 1)):
		var dest := _best_step_toward(unit, player["tile"])
		if dest != unit["tile"]:
			var path := Iso.astar(unit["tile"], dest, func(t: Vector2i) -> bool: return _in_grid(t) and (_unit_at(t).is_empty() or t == unit["tile"]))
			_animate_path_nowait(unit, path)
			unit["tile"] = dest
			unit["node"].position = Iso.tile_to_world(dest)
	dist = Iso.manhattan(unit["tile"], player["tile"])
	if dist <= int(unit.get("attack_range", 1)):
		_face(unit, player["tile"])
		var rig: SpriteRig = unit["sprite"]
		rig.play("cast" if bool(unit.get("caster", false)) else "attack")
		_hurt_player(unit)
	_refresh_ui()


func _hurt_player(enemy: Dictionary) -> void:
	var dmg := float(enemy.get("damage", 8))
	if bool(enemy.get("boss", false)):
		var ratio := float(enemy.get("hp", 0)) / float(enemy.get("max_hp", 1))
		if ratio <= 0.5:
			dmg *= 1.25
		if ratio <= 0.25:
			dmg *= 1.2
			_log("Citadel Overcharge arcs across the floor.")
			GameState.try_gain_skill("Resilience")
	var mitigated := dmg - GameState.armor_defense() * 0.35 - GameState.skill_value("Tactics & Defense") * 0.04
	if _is_flanking(enemy, _player_unit()):
		mitigated *= 1.15
	if player_guarding:
		mitigated *= 0.5
	if static_shield:
		mitigated *= 0.55
	mitigated = maxf(1.0, mitigated)
	GameState.hp -= mitigated
	_player_unit()["hp"] = int(round(GameState.hp))
	_player_rig().play("hit")
	_float(player_node(), "-%.0f" % mitigated, UIKit.DANGER)
	_log("%s hits you for %.0f." % [enemy.get("name", "Foe"), mitigated])
	GameState.try_gain_skill("Tactics & Defense")
	if GameState.hp <= 0.0:
		_player_unit()["alive"] = false
		_player_rig().play("defeat")


func _deal(enemy: Dictionary, amount: float, skill: String, attacker: Dictionary) -> void:
	if enemy.is_empty() or not bool(enemy.get("alive", false)):
		return
	var dmg := int(round(amount * GameState.damage_multiplier()))
	if overcharge and skill == "Electromancy":
		dmg = int(round(dmg * 1.5))
		overcharge = false
	if _is_flanking(attacker, enemy):
		dmg = int(round(dmg * 1.2))
		_log("Flanking bonus.")
	enemy["hp"] = int(enemy.get("hp", 0)) - dmg
	var rig: SpriteRig = enemy["sprite"]
	rig.play("hit")
	_float(enemy["node"], "-%d" % dmg, UIKit.AMBER)
	_log("Hit %s for %d." % [enemy.get("name", "foe"), dmg])
	var gained := GameState.try_gain_skill(skill)
	if gained > 0.0:
		_float(player_node(), "+%.1f %s" % [gained, skill], UIKit.OK)
	if int(enemy.get("hp", 0)) <= 0:
		enemy["alive"] = false
		rig.play("defeat")
		_log("%s falls." % enemy.get("name", "Foe"))
		var pay := int(round(float(enemy.get("credits", 0)) * GameState.credit_multiplier()))
		if pay > 0:
			GameState.credits += pay
			loot_lines.append("+%d CR" % pay)
			_log("+%d Imperial Credits." % pay)


func _spend(mana_cost: float, stam_cost: float) -> bool:
	if GameState.mana < mana_cost:
		_log("Not enough mana.")
		return false
	if GameState.stamina < stam_cost:
		_log("Not enough stamina.")
		return false
	GameState.mana -= mana_cost
	GameState.stamina -= stam_cost
	return true


func _attack_skill() -> String:
	match GameState.weapon_class():
		"wand":
			return "Electromancy"
		"blade":
			return "Arc-Blades"
		"blaster":
			return "Marksmanship"
		_:
			return "Resilience"


func _animate_path(unit: Dictionary, path: Array[Vector2i]) -> void:
	var rig: SpriteRig = unit["sprite"]
	rig.moving = true
	rig.play("walk")
	for tile in path:
		var dest := Iso.tile_to_world(tile)
		rig.set_facing_from_vector(dest - unit["node"].position)
		var tw := create_tween()
		tw.tween_property(unit["node"], "position", dest, 0.12)
		await tw.finished
		unit["tile"] = tile
	rig.moving = false
	rig.play("idle")


func _animate_path_nowait(unit: Dictionary, path: Array[Vector2i]) -> void:
	if path.is_empty():
		return
	unit["node"].position = Iso.tile_to_world(path[path.size() - 1])


func _animate_attack(attacker: Dictionary, target: Dictionary, cast: bool) -> void:
	var rig: SpriteRig = attacker["sprite"]
	rig.play("cast" if cast else "attack")
	if cast:
		await _lightning(attacker["node"].position, target["node"].position)
	else:
		var origin: Vector2 = attacker["node"].position
		var tw := create_tween()
		tw.tween_property(attacker["node"], "position", origin + (target["node"].position - origin) * 0.25, 0.08)
		tw.tween_property(attacker["node"], "position", origin, 0.08)
		await tw.finished
	await get_tree().create_timer(0.08).timeout


func _lightning(from: Vector2, to: Vector2) -> void:
	var line := Line2D.new()
	line.width = 2.5
	line.default_color = Color("9ae8ff")
	var pts := PackedVector2Array()
	for i in 7:
		var t := float(i) / 6.0
		var p := from.lerp(to, t)
		if i > 0 and i < 6:
			p += Vector2(randf_range(-8, 8), randf_range(-8, 8))
		pts.append(p)
	line.points = pts
	actors.add_child(line)
	await get_tree().create_timer(0.16).timeout
	line.queue_free()


func _victory() -> void:
	combat_over = true
	_player_rig().play("victory")
	_log("Victory.")
	var encounter_id := str(encounter.get("id", ""))
	var world_key := str(encounter.get("world_key", ""))
	if not world_key.is_empty():
		GameState.mark_enemy_defeated(world_key)
	if bool(encounter.get("arena", false)):
		var pot := int(encounter.get("wager", 0)) * 2
		GameState.credits += pot
		loot_lines.append("Arena purse %d CR" % pot)
		GameState.try_gain_skill("Tactics & Defense")
	else:
		GameState.note_combat_victory(encounter_id)
		if randf() < 0.45:
			GameState.add_item("scrap_metal")
			loot_lines.append("Scrap Metal")
		if encounter_id == "dune_stalkers" and randf() < 0.4:
			GameState.add_item("med_stim")
			loot_lines.append("Med-Stim")
	if not loot_lines.is_empty():
		_log("Loot: %s" % ", ".join(loot_lines))
	GameState.pending_encounter.clear()
	SaveManager.autosave()
	_refresh_ui()


func _defeat() -> void:
	combat_over = true
	GameState.hp = 0.0
	_log("You collapse.")
	if bool(encounter.get("arena", false)):
		_log("Arena wager lost.")
		GameState.location = "station"
		GameState.world_zone = "station"
		GameState.recalc_vitals(true)
	else:
		GameState.defeat_penalty()
	GameState.pending_encounter.clear()
	SaveManager.autosave()
	_refresh_ui()


func _retreat() -> void:
	GameState.try_gain_skill("Stealth & Recon")
	_log("You break contact and retreat.")
	combat_over = true
	if bool(encounter.get("arena", false)):
		_log("Arena wager forfeited.")
	SaveManager.autosave()
	_refresh_ui()


func _leave() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if GameState.world_zone == "station" or GameState.combat_return == "station":
		GameState.world_zone = "station" if GameState.location == "station" else GameState.world_zone
	main.show_free_roam()


func _log(text: String) -> void:
	var existing := log_label.text if log_label else ""
	var lines := existing.split("\n")
	lines.append(text)
	if lines.size() > 5:
		lines = lines.slice(lines.size() - 5, lines.size())
	if log_label:
		log_label.text = "\n".join(lines)
	GameState.push_log(text)


func _float(host: Node2D, text: String, color: Color) -> void:
	if host == null:
		return
	var lab := Label.new()
	lab.text = text
	lab.position = host.position + Vector2(-10, -60)
	lab.add_theme_font_size_override("font_size", 13)
	lab.add_theme_color_override("font_color", color)
	actors.add_child(lab)
	floaters.append({"node": lab, "t": 0.0})
	var gained := GameState.last_skill_gain
	if text.begins_with("-") and not gained.is_empty():
		pass


func _clear_ranges() -> void:
	move_tiles.clear()
	attack_tiles.clear()
	if tiles:
		tiles.queue_redraw()


func _reachable(start: Vector2i, move: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var frontier: Array[Vector2i] = [start]
	var dist := {start: 0}
	while not frontier.is_empty():
		var cur: Vector2i = frontier.pop_front()
		for nxt in Iso.neighbors(cur):
			if not _in_grid(nxt) or dist.has(nxt):
				continue
			if not _unit_at(nxt).is_empty():
				continue
			var d := int(dist[cur]) + 1
			if d > move:
				continue
			dist[nxt] = d
			frontier.append(nxt)
			out.append(nxt)
	return out


func _range_tiles(start: Vector2i, rng: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in GRID_H:
		for x in GRID_W:
			var t := Vector2i(x, y)
			if t != start and Iso.manhattan(t, start) <= rng:
				out.append(t)
	return out


func _best_step_toward(unit: Dictionary, goal: Vector2i) -> Vector2i:
	var options := _reachable(unit["tile"], int(unit.get("move", 3)))
	var best: Vector2i = unit["tile"]
	var best_d := Iso.manhattan(unit["tile"], goal)
	for tile in options:
		var d := Iso.manhattan(tile, goal)
		if d < best_d:
			best_d = d
			best = tile
	return best


func _in_grid(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < GRID_W and tile.y < GRID_H


func _unit_at(tile: Vector2i) -> Dictionary:
	for unit in units:
		if bool(unit.get("alive", false)) and unit["tile"] == tile:
			return unit
	return {}


func _living(team: String) -> Array:
	var out: Array = []
	for unit in units:
		if bool(unit.get("alive", false)) and str(unit.get("team", "")) == team:
			out.append(unit)
	return out


func _player_unit() -> Dictionary:
	for unit in units:
		if str(unit.get("uid", "")) == "player":
			return unit
	return {}


func player_node() -> Node2D:
	var p := _player_unit()
	return p.get("node")


func _player_rig() -> SpriteRig:
	return _player_unit().get("sprite")


func _face(unit: Dictionary, target: Vector2i) -> void:
	var from: Vector2i = unit["tile"]
	var facing := "east"
	if target.x < from.x:
		facing = "west"
	elif target.y > from.y:
		facing = "south"
	elif target.y < from.y:
		facing = "north"
	unit["facing"] = facing
	var rig: SpriteRig = unit["sprite"]
	rig.scale.x = -1.0 if facing == "west" else absf(rig.scale.x)


func _is_flanking(attacker: Dictionary, defender: Dictionary) -> bool:
	var face := str(defender.get("facing", "south"))
	var a: Vector2i = attacker["tile"]
	var d: Vector2i = defender["tile"]
	match face:
		"east":
			return a.x < d.x
		"west":
			return a.x > d.x
		"south":
			return a.y < d.y
		_:
			return a.y > d.y


func debug_force_player_turn() -> void:
	_begin_player_turn()


func debug_move_and_attack() -> bool:
	_begin_player_turn()
	var player := _player_unit()
	var enemies := _living("enemy")
	if enemies.is_empty():
		return false
	var foe: Dictionary = enemies[0]
	var foe_tile: Vector2i = foe["tile"]
	var dest: Vector2i = foe_tile + Vector2i(-1, 0)
	if not _in_grid(dest) or not _unit_at(dest).is_empty():
		dest = foe_tile + Vector2i(0, 1)
	var player_tile: Vector2i = player["tile"]
	if _in_grid(dest) and _unit_at(dest).is_empty() and Iso.manhattan(player_tile, dest) <= int(player.get("move", 3)) + 4:
		player["tile"] = dest
		player["node"].position = Iso.tile_to_world(dest)
		moved_this_turn = true
	pending_skill = "Attack"
	if GameState.has_wand():
		pending_skill = "Spark Bolt"
		if GameState.mana < 8.0:
			GameState.mana = 20.0
	_resolve_player_skill_nowait(foe)
	return int(foe.get("hp", 0)) < int(foe.get("max_hp", 1)) or not bool(foe.get("alive", true))


func _resolve_player_skill_nowait(target: Dictionary) -> void:
	var p := _player_unit()
	match pending_skill:
		"Spark Bolt":
			if GameState.has_wand() and _spend(8.0, 2.0):
				var power := 10.0 + GameState.weapon_damage() * 0.6 + GameState.skill_value("Electromancy") * 0.22
				_deal(target, power, "Electromancy", p)
		_:
			if _spend(0.0, 8.0):
				var skill := _attack_skill()
				var power := 6.0 + GameState.weapon_damage() + GameState.skill_value(skill) * 0.12
				_deal(target, power, skill, p)
	acted_this_turn = true
