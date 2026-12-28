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
	_test_skill_curve()
	await _test_character_creation_and_roam()
	await _test_combat_and_save()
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
		_fail("Free roam did not start after creation")
		return
	var before: Vector2 = roam.debug_player_pos()
	roam.debug_nudge(Vector2(1, 0), 10)
	await process_frame
	var after: Vector2 = roam.debug_player_pos()
	if after.distance_to(before) < 4.0:
		_fail("Free roam movement did not change player position")
	if not roam.debug_interact("trainer"):
		_fail("NPC interaction with Skill Trainer failed")
	roam.dialogue.hide_dialogue()
	await process_frame
	if not roam.debug_interact("commander"):
		_fail("NPC interaction with Quest Commander failed")
	roam.dialogue.hide_dialogue()
	print("Free roam move+NPC interaction ok")


func _test_combat_and_save() -> void:
	GameState.start_encounter({
		"id": "bazaar_raiders",
		"title": "Brute Raiders",
		"enemies": ["frontier_raider"],
		"backdrop": "arid_frontier",
		"can_retreat": true,
		"arena": false,
		"wager": 0,
		"world_key": "smoke_pack",
	}, "frontier")
	var main: Node = get_first_node_in_group("main")
	if main == null:
		_fail("Main missing for combat")
		return
	main.show_combat()
	await process_frame
	await process_frame
	var combat: Node = main.current_screen
	if combat == null or not combat.has_method("debug_move_and_attack"):
		_fail("FFT combat screen missing")
		return
	var hp_before: float = GameState.hp
	var foe_hit: bool = combat.debug_move_and_attack()
	if not foe_hit:
		_fail("FFT move+attack/electromancy did not damage the hostile")
	if GameState.has_wand() and GameState.skill_value("Electromancy") < 50.0:
		_fail("Electromancy skill dropped unexpectedly")
	GameState.credits = 77
	if not SaveManager.save_game():
		_fail("Save failed")
	GameState.credits = 3
	if not SaveManager.load_game():
		_fail("Load failed")
	if GameState.credits != 77 or GameState.spacer_name != "SmokeSpacer":
		_fail("Save/Load did not restore campaign state")
	print("Combat+save/load ok  hp_before=%.0f" % hp_before)
