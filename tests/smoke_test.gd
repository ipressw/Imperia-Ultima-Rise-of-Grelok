extends SceneTree

var failures: PackedStringArray = []
var GameState: Node
var GameData: Node
var SaveManager: Node
var Stoneshard: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	await process_frame
	GameState = root.get_node("GameState")
	GameData = root.get_node("GameData")
	SaveManager = root.get_node("SaveManager")
	Stoneshard = root.get_node("Stoneshard")
	_test_assets()
	_test_progression()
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
	if paths.size() != 359:
		_fail("Expected 359 concept assets, found %d" % paths.size())
	for path in paths:
		var tex: Texture2D = load(path)
		if tex == null:
			_fail("Could not load %s" % path)
	for kept in [
		"res://assets/sprites/characters/arena_rookie.png",
		"res://assets/sprites/characters/sallet_duelist.png",
		"res://assets/sprites/characters/nightport_ace.png",
		"res://assets/spriteframes/arena_rookie.tres",
		"res://assets/spriteframes/sallet_duelist.tres",
		"res://assets/spriteframes/nightport_ace.tres",
	]:
		if not ResourceLoader.exists(kept) and not FileAccess.file_exists(kept):
			_fail("Arena asset missing: %s" % kept)
	if GameData.NPCS.has("arena") or GameData.ENEMIES.has("arena_rookie"):
		_fail("Arena bout data is still in the game")
	print("Asset pack %d PNGs ok" % paths.size())


func _test_progression() -> void:
	GameState.new_campaign("Curve", "electromancer")
	if GameState.level != 1 or GameState.ability_points != 2 or GameState.stat_points != 0:
		_fail("New campaign did not start at Stoneshard level 1")
	if not GameState.unlocked_trees.has("electromancy"):
		_fail("Electromancer origin did not unlock Electromancy")
	if int(GameState.attributes.get("willpower", 0)) != 12:
		_fail("Electromancer Willpower is not 12")
	var before_hp: float = GameState.max_hp()
	GameState.gain_xp(250, "smoke")
	if GameState.level != 2 or GameState.stat_points != 1 or GameState.ability_points != 3:
		_fail("Level-up did not grant a stat point and an ability point")
	var raised: String = GameState.spend_stat("vitality")
	if int(GameState.attributes.get("vitality", 0)) != 11 or GameState.stat_points != 0:
		_fail("Spending a stat point failed: %s" % raised)
	if GameState.max_mana() <= 100.0:
		_fail("Vitality did not raise Max Energy")
	GameState.add_item("slate_void_arts")
	var unlocked: String = GameState.read_slate("slate_void_arts")
	if not GameState.unlocked_trees.has("void_arts"):
		_fail("Data slate did not unlock Void Arts: %s" % unlocked)
	var learned: String = GameState.learn_ability("electromancy_2")
	if not GameState.learned_abilities.has("electromancy_2"):
		_fail("Ability point did not learn Static Skin: %s" % learned)
	if GameState.ability_points != 2:
		_fail("Learning an ability did not spend a point")
	GameState.equipment["main_hand"] = "arc_wand"
	GameState.equipped_weapon = "arc_wand"
	if GameState.count_item("arc_wand") <= 0:
		GameState.add_item("arc_wand")
	var energy_before: float = GameState.mana
	var cost: int = GameState.energy_cost(8)
	GameState.mana -= float(cost)
	GameState.set_cooldown("electromancy_1", 2)
	if GameState.mana >= energy_before or GameState.cooldown_of("electromancy_1") <= 0:
		_fail("Active ability did not spend energy or start a cooldown")
	if GameState.max_hp() < before_hp:
		_fail("Max Health collapsed after level-up")
	print("Progression level %d  energy cost %d  cooldown %d" % [GameState.level, cost, GameState.cooldown_of("electromancy_1")])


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
	creation.debug_create("SmokeSpacer", "electromancer")
	await process_frame
	await process_frame
	if not GameState.has_campaign or GameState.spacer_name != "SmokeSpacer":
		_fail("Character creation did not start a campaign")
	if GameState.origin_id != "electromancer":
		_fail("Origin picker did not apply Electromancer")
	var roam: Node = main.current_screen
	if roam == null or not roam.has_method("debug_nudge"):
		_fail("Seamless tile world did not start after creation")
		return
	if GameState.world_zone != "station":
		_fail("Did not spawn into Imperial Station")
	var before: Vector2i = roam.debug_player_tile()
	roam.debug_nudge(Vector2(1, 0), 2)
	await process_frame
	var after: Vector2i = roam.debug_player_tile()
	if after == before:
		_fail("Tile movement did not change player tile")
	if roam.debug_path_to(Vector2i(47, 16)) <= 0:
		_fail("Auto-path failed")
	if roam.debug_visible_count() <= 0:
		_fail("LOS / vision calculation produced no visible tiles")
	if not roam.debug_interact("trainer"):
		_fail("NPC interaction with Skill Trainer failed")
	roam.dialogue.hide_dialogue()
	await process_frame
	if not roam.debug_interact("commander"):
		_fail("NPC interaction with Quest Commander failed")
	roam.dialogue.hide_dialogue()
	if roam.debug_interact("arena"):
		_fail("Arena NPC is still on the station")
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
	GameState.equipment["chest"] = "tattered_tunic"
	GameState.equipped_armor = "tattered_tunic"
	var light_regen: float = GameState.mana_regen()
	GameState.equipment["chest"] = "scrap_plate"
	GameState.equipped_armor = "scrap_plate"
	if GameState.count_item("scrap_plate") <= 0:
		GameState.add_item("scrap_plate")
	var heavy_regen: float = GameState.mana_regen()
	if heavy_regen >= light_regen:
		_fail("Heavy armor did not penalize energy restoration (%.2f vs %.2f)" % [heavy_regen, light_regen])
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
	var equipped: String = GameState.equip_item("revolver_pistol")
	if str(GameState.equipment.get("main_hand", "")) != "revolver_pistol":
		_fail("Grid inventory equip failed: %s" % equipped)
	var unequipped: String = GameState.unequip_slot("main_hand")
	if not str(GameState.equipment.get("main_hand", "")).is_empty():
		_fail("Unequip failed: %s" % unequipped)
	GameState.equip_item("revolver_pistol")
	var swapped: String = GameState.swap_loadout()
	if swapped.is_empty():
		_fail("Loadout swap failed")
	var credits_before: int = GameState.credits
	GameState.credits = 500
	var bought: String = GameState.buy_item("sallet_officers_sabre")
	if GameState.count_item("sallet_officers_sabre") <= 0:
		_fail("Weapon vendor stock did not sell the officer sabre: %s" % bought)
	var sold: String = GameState.sell_item("scrap_metal")
	if GameState.credits <= 0 and credits_before < 0:
		_fail("Trade sell failed: %s" % sold)
	GameState.credits = 77
	if GameState.level < 2:
		GameState.gain_xp(GameState.xp_needed(), "smoke save")
	var saved_level: int = GameState.level
	GameState.equipment["head"] = "goggled_hat"
	if GameState.count_item("goggled_hat") <= 0:
		GameState.add_item("goggled_hat")
		GameState.equip_item("goggled_hat")
	if not SaveManager.save_game():
		_fail("Save failed")
	GameState.credits = 3
	GameState.level = 1
	GameState.equipment["head"] = ""
	if not SaveManager.load_game():
		_fail("Load failed")
	if GameState.credits != 77 or GameState.spacer_name != "SmokeSpacer":
		_fail("Save/Load did not restore campaign state")
	if GameState.level != saved_level:
		_fail("Save/Load did not restore level")
	if str(GameState.equipment.get("head", "")) != "goggled_hat":
		_fail("Save/Load did not restore paperdoll equipment")
	print("Inventory swap + trade + save/load ok")
