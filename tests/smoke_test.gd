extends SceneTree

var failures: PackedStringArray = []
var GameState: Node
var GameData: Node
var SaveManager: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	await process_frame
	GameState = root.get_node("GameState")
	GameData = root.get_node("GameData")
	SaveManager = root.get_node("SaveManager")
	_test_assets()
	_test_skill_curve()
	await _test_character_creation_and_roam()
	await _test_combat_injury_and_save()
	if failures.is_empty():
		print("SMOKE_OK")
		quit(0)
	else:
		for line in failures:
			printerr("SMOKE_FAIL: %s" % line)
		quit(1)


func _fail(text: String) -> void:
	failures.append(text)
	printerr(text)


func _test_assets() -> void:
	var missing: PackedStringArray = GameData.missing_assets()
	if missing.size() > 0:
		_fail("Missing assets: %s" % ", ".join(missing))
	var paths: PackedStringArray = GameData.collect_png_assets()
	if paths.size() != 132:
		_fail("Expected 132 concept assets, found %d" % paths.size())
	for path in paths:
		var tex: Texture2D = load(path)
		if tex == null:
			_fail("Could not load %s" % path)
	print("Asset pack 132 PNGs ok")


func _test_skill_curve() -> void:
	GameState.new_campaign("Curve", ["Electromancy", "Arc-Blades"])
	var low_chance: float = GameState.skill_gain_chance(10.0)
	var mid_chance: float = GameState.skill_gain_chance(60.0)
	var vet_chance: float = GameState.skill_gain_chance(85.0)
	var gm_chance: float = GameState.skill_gain_chance(95.0)
	if not (low_chance > mid_chance and mid_chance > vet_chance and vet_chance > gm_chance * 2.0):
		_fail("Skill chance curve is not steep enough: %.3f %.3f %.3f %.3f" % [low_chance, mid_chance, vet_chance, gm_chance])
	var low_gains := 0
	var gm_gains := 0
	GameState.skills["Electromancy"] = 12.0
	for i in 240:
		if GameState.try_gain_skill("Electromancy") > 0.0:
			low_gains += 1
	GameState.skills["Electromancy"] = 95.0
	for i in 240:
		if GameState.try_gain_skill("Electromancy") > 0.0:
			gm_gains += 1
	if gm_gains * 4 >= low_gains:
		_fail("90-100 grind is not drastically slower than 0-50 (%d vs %d)" % [gm_gains, low_gains])
	if GameState.skill_value("Electromancy") > 100.0:
		_fail("Skill cap broken")
	print("Skill curve procs 0-50=%d  90-100=%d" % [low_gains, gm_gains])


func _test_character_creation_and_roam() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.show_character_creation()
	await process_frame
	var creation: Node = main.current_screen
	if creation == null or not creation.has_method("debug_create"):
		_fail("Character creation screen missing")
		return
	creation.debug_create("SmokeSpacer", ["Electromancy", "Arc-Blades"])
	await process_frame
	await process_frame
	if not GameState.has_campaign or GameState.spacer_name != "SmokeSpacer":
		_fail("Character creation did not start a campaign")
	var roam: Node = main.current_screen
	if roam == null or not roam.has_method("debug_nudge"):
		_fail("Seamless tile world did not start after creation")
		return
	if roam.get_script() and str(roam.get_script().resource_path).find("combat") >= 0:
		_fail("Creation opened a separate combat screen")
	if GameState.world_zone != "station":
		_fail("Did not spawn into Imperial Station")
	var before: Vector2i = roam.debug_player_tile()
	roam.debug_nudge(Vector2(1, 0), 2)
	await process_frame
	var after: Vector2i = roam.debug_player_tile()
	if after == before:
		_fail("Tile movement did not change player tile")
	if roam.debug_path_to(Vector2i(25, 15)) < 0:
		_fail("Auto-path failed")
	if roam.debug_visible_count() <= 0:
		_fail("LOS / vision calculation produced no visible tiles")
	if not roam.debug_has_los(roam.debug_player_tile(), roam.debug_player_tile()):
		_fail("LOS self-check failed")
	if not roam.debug_interact("trainer"):
		_fail("NPC interaction with Skill Trainer failed")
	roam.dialogue.hide_dialogue()
	await process_frame
	if not roam.debug_interact("commander"):
		_fail("NPC interaction with Quest Commander failed")
	roam.dialogue.hide_dialogue()
	print("Station tile roam + NPC interaction ok")


func _reload_world(zone: String) -> Node:
	GameState.world_zone = zone
	GameState.location = zone if zone != "apartment" else "station"
	GameState.player_tx = 0
	GameState.player_ty = 0
	var main: Node = get_first_node_in_group("main")
	main.show_free_roam()
	return main.current_screen


func _test_combat_injury_and_save() -> void:
	var roam: Node = _reload_world("frontier")
	await process_frame
	await process_frame
	if roam == null or not roam.has_method("debug_melee_nearest"):
		_fail("Frontier world missing")
		return
	if not roam.debug_aggro_any():
		_fail("Frontier spawned no hostiles")
	if not roam.debug_melee_nearest():
		_fail("Same-grid melee / knockback failed on Arid Frontier")
	GameState.equipment["main_hand"] = "arc_wand"
	GameState.equipped_weapon = "arc_wand"
	if GameState.count_item("arc_wand") <= 0:
		GameState.add_item("arc_wand")
	if not GameState.has_wand():
		_fail("Arc wand did not equip for Electromancy")
	if not roam.debug_cast_wand():
		_fail("Electromancy wand cast failed on the frontier grid")
	var light_regen: float = GameState.mana_regen()
	GameState.equipment["chest"] = "scrap_plate"
	GameState.equipped_armor = "scrap_plate"
	if GameState.count_item("scrap_plate") <= 0:
		GameState.add_item("scrap_plate")
	var heavy_regen: float = GameState.mana_regen()
	if heavy_regen >= light_regen:
		_fail("Heavy armor did not penalize mana regen (%.2f vs %.2f)" % [heavy_regen, light_regen])
	print("Frontier same-grid combat ok  regen light=%.2f heavy=%.2f" % [light_regen, heavy_regen])

	var zuno: Node = _reload_world("zuno")
	await process_frame
	await process_frame
	if zuno == null or zuno.enemies.is_empty():
		_fail("Zuno same-grid hostiles missing")
	elif not zuno.debug_melee_nearest():
		_fail("Zuno same-grid melee failed")
	else:
		print("Zuno same-grid combat ok")

	GameState._reset_body()
	GameState.hp = GameState.max_hp()
	var hit: Dictionary = GameState.apply_hit(16.0, "left_leg", true)
	GameState.bleeding["left_leg"] = 3
	GameState.limb_injury["left_leg"] = true
	GameState.body["left_leg"] = 40.0
	if str(hit.get("part", "")) != "left_leg":
		_fail("Body-part hit did not land on left leg")
	var hp_before_bleed: float = GameState.hp
	GameState.tick_body()
	if GameState.hp >= hp_before_bleed:
		_fail("Bleeding did not tick HP")
	if GameState.count_item("bandage") <= 0:
		GameState.add_item("bandage")
	var band: String = GameState.treat_part("bandage", "left_leg")
	if int(GameState.bleeding.get("left_leg", 0)) != 0:
		_fail("Bandage did not stop bleeding: %s" % band)
	if GameState.count_item("splint") <= 0:
		GameState.add_item("splint")
	var spl: String = GameState.treat_part("splint", "left_leg")
	if bool(GameState.limb_injury.get("left_leg", true)):
		_fail("Splint did not heal limb injury: %s" % spl)
	print("Body-part injury, bleed, bandage, splint ok")

	if GameState.count_item("revolver_pistol") <= 0:
		GameState.add_item("revolver_pistol")
	GameState.equip_item("revolver_pistol")
	var swapped: String = GameState.swap_loadout()
	if swapped.is_empty():
		_fail("Loadout swap failed")
	GameState.credits = 77
	GameState.equipment["head"] = "goggled_hat"
	if GameState.count_item("goggled_hat") <= 0:
		GameState.add_item("goggled_hat")
		GameState.equip_item("goggled_hat")
	if not SaveManager.save_game():
		_fail("Save failed")
	GameState.credits = 3
	GameState.equipment["head"] = ""
	if not SaveManager.load_game():
		_fail("Load failed")
	if GameState.credits != 77 or GameState.spacer_name != "SmokeSpacer":
		_fail("Save/Load did not restore campaign state")
	if str(GameState.equipment.get("head", "")) != "goggled_hat":
		_fail("Save/Load did not restore paperdoll equipment")
	print("Inventory swap + save/load ok")
