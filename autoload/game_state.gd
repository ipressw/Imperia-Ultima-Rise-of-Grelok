extends Node

signal changed
signal message(text: String)
signal leveled_up(new_level: int)

var has_campaign: bool = false
var spacer_name: String = "Spacer"
var player_sprite: String = "imperial_knight"
var origin_id: String = "imperial_knight"
var level: int = 1
var xp: int = 0
var stat_points: int = 0
var ability_points: int = 2
var attributes: Dictionary = {}
var unlocked_trees: Array = []
var learned_abilities: Array = []
var discovered_zones: Array = []
var backfire: Dictionary = {}
var placements: Array = []
var belt: Array = ["", "", "", ""]
var hunger: float = 12.0
var thirst: float = 10.0
var fatigue: float = 8.0
var intoxication: float = 0.0
var morale: float = 70.0
var sanity: float = 80.0
var skills: Dictionary = {}
var hp: float = 100.0
var mana: float = 50.0
var stamina: float = 80.0
var credits: int = 50
var inventory: Array = []
var equipped_weapon: String = ""
var equipped_armor: String = ""
var equipment: Dictionary = {}
var loadout_i: Dictionary = {}
var loadout_ii: Dictionary = {}
var active_loadout: int = 0
var hotbar: Array = []
var cooldowns: Dictionary = {}
var body: Dictionary = {}
var bleeding: Dictionary = {}
var limb_injury: Dictionary = {}
var pain: float = 0.0
var shock: int = 0
var daze: int = 0
var shield_turns: int = 0
var cloak_turns: int = 0
var bank_credits: int = 0
var bank_items: Array = []
var bank_capacity: int = 12
var apartment_owned: bool = false
var apartment_items: Array = []
var owned_ships: Array = []
var active_ship: String = ""
var buffs: Array = []
var location: String = "station"
var world_zone: String = "station"
var player_x: float = 0.0
var player_y: float = 0.0
var player_tx: int = 0
var player_ty: int = 0
var frontier_node: String = "landing_pad"
var quest_step: int = 0
var raider_packs_cleared: int = 0
var cores_salvaged: int = 0
var sentinels_cleared: bool = false
var grelok_defeated: bool = false
var quest_complete: bool = false
var intro_seen: bool = false
var defeated_enemies: Array = []
var log_lines: Array = []
var pending_encounter: Dictionary = {}
var combat_return: String = "station"
var last_skill_gain: Dictionary = {}
var selected_part: String = "torso"
var world_turn: int = 0


func _ready() -> void:
	_reset_progression()
	_reset_body()
	_reset_equipment()


func _reset_progression() -> void:
	origin_id = "imperial_knight"
	level = 1
	xp = 0
	stat_points = 0
	ability_points = 2
	attributes = {"strength": 10, "agility": 10, "perception": 10, "vitality": 10, "willpower": 10}
	unlocked_trees.clear()
	learned_abilities.clear()
	discovered_zones.clear()
	backfire.clear()
	placements.clear()
	belt = ["", "", "", ""]
	hunger = 12.0
	thirst = 10.0
	fatigue = 8.0
	intoxication = 0.0
	morale = 70.0
	sanity = 80.0
	skills.clear()


func _reset_body() -> void:
	body.clear()
	bleeding.clear()
	limb_injury.clear()
	for part in GameData.BODY_PARTS:
		body[part] = 100.0
		bleeding[part] = 0
		limb_injury[part] = false
	pain = 0.0
	shock = 0
	daze = 0
	selected_part = "torso"


func _reset_equipment() -> void:
	equipment = {
		"head": "", "chest": "", "hands": "", "boots": "", "belt": "",
		"ring1": "", "ring2": "", "amulet": "", "backpack": "",
		"main_hand": "", "off_hand": "",
	}
	loadout_i = {"main_hand": "", "off_hand": ""}
	loadout_ii = {"main_hand": "", "off_hand": ""}
	active_loadout = 0
	equipped_weapon = ""
	equipped_armor = ""


func new_campaign(p_name: String, origin: Variant = "imperial_knight") -> void:
	has_campaign = true
	spacer_name = p_name.strip_edges()
	if spacer_name.is_empty():
		spacer_name = "Spacer"
	_reset_progression()
	_reset_body()
	_reset_equipment()
	var origin_key := "imperial_knight"
	if typeof(origin) == TYPE_STRING and Stoneshard.ORIGINS.has(str(origin)):
		origin_key = str(origin)
	elif typeof(origin) == TYPE_ARRAY:
		origin_key = "electromancer"
	origin_id = origin_key
	var data: Dictionary = Stoneshard.origin(origin_id)
	attributes = data.get("attributes", attributes).duplicate(true)
	player_sprite = str(data.get("sprite", "imperial_knight"))
	for tree_id in data.get("trees", []):
		unlocked_trees.append(str(tree_id))
	for ability_id in data.get("abilities", []):
		learned_abilities.append(str(ability_id))
	ability_points = 2
	credits = 50
	inventory.clear()
	bank_credits = 0
	bank_items.clear()
	bank_capacity = 12
	apartment_owned = false
	apartment_items.clear()
	owned_ships.clear()
	active_ship = ""
	buffs.clear()
	location = "station"
	world_zone = "station"
	player_x = 0.0
	player_y = 0.0
	player_tx = 0
	player_ty = 0
	frontier_node = "landing_pad"
	quest_step = 0
	raider_packs_cleared = 0
	cores_salvaged = 0
	sentinels_cleared = false
	grelok_defeated = false
	quest_complete = false
	intro_seen = false
	defeated_enemies.clear()
	log_lines.clear()
	pending_encounter.clear()
	last_skill_gain.clear()
	cooldowns.clear()
	shield_turns = 0
	cloak_turns = 0
	world_turn = 0
	hotbar = _hotbar_for_origin(origin_id)
	var kit: Array = data.get("kit", [])
	for item_id in kit:
		add_item(str(item_id), false)
	_auto_equip_from_inventory()
	_sync_legacy_equipment()
	rebuild_placements()
	_fill_belt()
	recalc_vitals(true)
	push_log("Welcome to the Imperial Space Station, %s. %s" % [spacer_name, GameData.CANON_INTRO])
	changed.emit()


func to_dict() -> Dictionary:
	return {
		"has_campaign": has_campaign,
		"spacer_name": spacer_name,
		"player_sprite": player_sprite,
		"origin_id": origin_id,
		"level": level,
		"xp": xp,
		"stat_points": stat_points,
		"ability_points": ability_points,
		"attributes": attributes.duplicate(true),
		"unlocked_trees": unlocked_trees.duplicate(true),
		"learned_abilities": learned_abilities.duplicate(true),
		"discovered_zones": discovered_zones.duplicate(true),
		"backfire": backfire.duplicate(true),
		"placements": placements.duplicate(true),
		"belt": belt.duplicate(true),
		"hunger": hunger,
		"thirst": thirst,
		"fatigue": fatigue,
		"intoxication": intoxication,
		"morale": morale,
		"sanity": sanity,
		"hp": hp,
		"mana": mana,
		"stamina": stamina,
		"credits": credits,
		"inventory": inventory.duplicate(true),
		"equipped_weapon": equipped_weapon,
		"equipped_armor": equipped_armor,
		"equipment": equipment.duplicate(true),
		"loadout_i": loadout_i.duplicate(true),
		"loadout_ii": loadout_ii.duplicate(true),
		"active_loadout": active_loadout,
		"hotbar": hotbar.duplicate(true),
		"cooldowns": cooldowns.duplicate(true),
		"body": body.duplicate(true),
		"bleeding": bleeding.duplicate(true),
		"limb_injury": limb_injury.duplicate(true),
		"pain": pain,
		"shock": shock,
		"daze": daze,
		"shield_turns": shield_turns,
		"cloak_turns": cloak_turns,
		"bank_credits": bank_credits,
		"bank_items": bank_items.duplicate(true),
		"bank_capacity": bank_capacity,
		"apartment_owned": apartment_owned,
		"apartment_items": apartment_items.duplicate(true),
		"owned_ships": owned_ships.duplicate(true),
		"active_ship": active_ship,
		"buffs": buffs.duplicate(true),
		"location": location,
		"world_zone": world_zone,
		"player_x": player_x,
		"player_y": player_y,
		"player_tx": player_tx,
		"player_ty": player_ty,
		"frontier_node": frontier_node,
		"quest_step": quest_step,
		"raider_packs_cleared": raider_packs_cleared,
		"cores_salvaged": cores_salvaged,
		"sentinels_cleared": sentinels_cleared,
		"grelok_defeated": grelok_defeated,
		"quest_complete": quest_complete,
		"intro_seen": intro_seen,
		"defeated_enemies": defeated_enemies.duplicate(true),
		"log_lines": log_lines.duplicate(true),
		"world_turn": world_turn,
		"selected_part": selected_part,
	}


func from_dict(data: Dictionary) -> void:
	has_campaign = bool(data.get("has_campaign", false))
	spacer_name = str(data.get("spacer_name", "Spacer"))
	player_sprite = str(data.get("player_sprite", ""))
	_reset_progression()
	origin_id = str(data.get("origin_id", "imperial_knight"))
	if not Stoneshard.ORIGINS.has(origin_id):
		origin_id = "imperial_knight"
	level = clampi(int(data.get("level", 1)), 1, Stoneshard.LEVEL_CAP)
	xp = maxi(0, int(data.get("xp", 0)))
	stat_points = maxi(0, int(data.get("stat_points", 0)))
	ability_points = maxi(0, int(data.get("ability_points", 0)))
	var saved_attrs: Dictionary = data.get("attributes", {})
	for attr in Stoneshard.ATTRIBUTES:
		attributes[attr] = clampi(int(saved_attrs.get(attr, attributes.get(attr, 10))), 1, Stoneshard.ATTR_CAP)
	unlocked_trees = _as_string_array(data.get("unlocked_trees", []))
	learned_abilities = _as_string_array(data.get("learned_abilities", []))
	discovered_zones = _as_string_array(data.get("discovered_zones", []))
	backfire = data.get("backfire", {})
	if typeof(backfire) != TYPE_DICTIONARY:
		backfire = {}
	placements = data.get("placements", [])
	if typeof(placements) != TYPE_ARRAY:
		placements = []
	belt = _as_string_array(data.get("belt", ["", "", "", ""]))
	while belt.size() < 4:
		belt.append("")
	hunger = float(data.get("hunger", 12.0))
	thirst = float(data.get("thirst", 10.0))
	fatigue = float(data.get("fatigue", 8.0))
	intoxication = float(data.get("intoxication", 0.0))
	morale = float(data.get("morale", 70.0))
	sanity = float(data.get("sanity", 80.0))
	if player_sprite.is_empty():
		player_sprite = str(Stoneshard.origin(origin_id).get("sprite", "imperial_knight"))
	if unlocked_trees.is_empty():
		for tree_id in Stoneshard.origin(origin_id).get("trees", []):
			unlocked_trees.append(str(tree_id))
	if learned_abilities.is_empty():
		for ability_id in Stoneshard.origin(origin_id).get("abilities", []):
			learned_abilities.append(str(ability_id))
	hp = float(data.get("hp", 100.0))
	mana = float(data.get("mana", 50.0))
	stamina = float(data.get("stamina", 80.0))
	credits = int(data.get("credits", 0))
	inventory = _as_item_array(data.get("inventory", []))
	_reset_equipment()
	var saved_eq: Dictionary = data.get("equipment", {})
	if saved_eq.is_empty():
		equipped_weapon = str(data.get("equipped_weapon", ""))
		equipped_armor = str(data.get("equipped_armor", ""))
		_migrate_legacy_equipment()
	else:
		for slot in equipment.keys():
			equipment[slot] = str(saved_eq.get(slot, ""))
	loadout_i = _as_loadout(data.get("loadout_i", {}), equipment)
	loadout_ii = _as_loadout(data.get("loadout_ii", {}), equipment)
	active_loadout = int(data.get("active_loadout", 0))
	hotbar = _as_string_array(data.get("hotbar", []))
	if hotbar.size() < 9:
		hotbar = _hotbar_for_origin(origin_id)
	cooldowns = data.get("cooldowns", {})
	if typeof(cooldowns) != TYPE_DICTIONARY:
		cooldowns = {}
	_reset_body()
	var saved_body: Dictionary = data.get("body", {})
	var saved_bleed: Dictionary = data.get("bleeding", {})
	var saved_limb: Dictionary = data.get("limb_injury", {})
	for part in GameData.BODY_PARTS:
		body[part] = clampf(float(saved_body.get(part, 100.0)), 0.0, 100.0)
		bleeding[part] = int(saved_bleed.get(part, 0))
		limb_injury[part] = bool(saved_limb.get(part, false))
	pain = float(data.get("pain", 0.0))
	shock = int(data.get("shock", 0))
	daze = int(data.get("daze", 0))
	shield_turns = int(data.get("shield_turns", 0))
	cloak_turns = int(data.get("cloak_turns", 0))
	bank_credits = int(data.get("bank_credits", 0))
	bank_items = _as_item_array(data.get("bank_items", []))
	bank_capacity = int(data.get("bank_capacity", 12))
	apartment_owned = bool(data.get("apartment_owned", false))
	apartment_items = _as_item_array(data.get("apartment_items", []))
	owned_ships = _as_string_array(data.get("owned_ships", []))
	active_ship = str(data.get("active_ship", ""))
	buffs = []
	for buff in data.get("buffs", []):
		if typeof(buff) == TYPE_DICTIONARY:
			buffs.append(buff)
	location = str(data.get("location", "station"))
	world_zone = str(data.get("world_zone", location))
	if world_zone.is_empty():
		world_zone = location
	player_x = float(data.get("player_x", 0.0))
	player_y = float(data.get("player_y", 0.0))
	player_tx = int(data.get("player_tx", 0))
	player_ty = int(data.get("player_ty", 0))
	frontier_node = str(data.get("frontier_node", "landing_pad"))
	quest_step = int(data.get("quest_step", 0))
	raider_packs_cleared = int(data.get("raider_packs_cleared", 0))
	cores_salvaged = int(data.get("cores_salvaged", 0))
	sentinels_cleared = bool(data.get("sentinels_cleared", false))
	grelok_defeated = bool(data.get("grelok_defeated", false))
	quest_complete = bool(data.get("quest_complete", false))
	intro_seen = bool(data.get("intro_seen", false))
	defeated_enemies = _as_string_array(data.get("defeated_enemies", []))
	log_lines = _as_string_array(data.get("log_lines", []))
	world_turn = int(data.get("world_turn", 0))
	selected_part = str(data.get("selected_part", "torso"))
	pending_encounter.clear()
	_sync_legacy_equipment()
	rebuild_placements()
	prune_buffs()
	recalc_vitals(false)
	changed.emit()


func _as_loadout(value: Variant, fallback: Dictionary) -> Dictionary:
	var out := {"main_hand": str(fallback.get("main_hand", "")), "off_hand": str(fallback.get("off_hand", ""))}
	if typeof(value) == TYPE_DICTIONARY:
		out["main_hand"] = str(value.get("main_hand", out["main_hand"]))
		out["off_hand"] = str(value.get("off_hand", out["off_hand"]))
	return out


func _migrate_legacy_equipment() -> void:
	if not equipped_weapon.is_empty():
		equipment["main_hand"] = equipped_weapon
	if not equipped_armor.is_empty():
		var slot := str(GameData.item(equipped_armor).get("equip", "chest"))
		if slot.is_empty():
			slot = "chest"
		equipment[slot] = equipped_armor
	loadout_i["main_hand"] = str(equipment.get("main_hand", ""))
	loadout_i["off_hand"] = str(equipment.get("off_hand", ""))


func _sync_legacy_equipment() -> void:
	equipped_weapon = str(equipment.get("main_hand", ""))
	equipped_armor = str(equipment.get("chest", ""))


func _as_item_array(value: Variant) -> Array:
	var out: Array = []
	if typeof(value) != TYPE_ARRAY:
		return out
	for entry in value:
		if typeof(entry) == TYPE_DICTIONARY:
			out.append({"id": str(entry.get("id", "")), "qty": int(entry.get("qty", 1))})
		elif typeof(entry) == TYPE_STRING:
			_stack_into(out, str(entry), 1)
	return out


func _as_string_array(value: Variant) -> Array:
	var out: Array = []
	if typeof(value) != TYPE_ARRAY:
		return out
	for entry in value:
		out.append(str(entry))
	return out


func skill_value(_skill: String) -> float:
	return 0.0


func derived_stats() -> Dictionary:
	return Stoneshard.derived(attributes, _gear_snapshot())


func _gear_snapshot() -> Dictionary:
	var protection := 0.0
	var shield_block := 0.0
	var shield_power := 0.0
	var has_shield := false
	var magic_power := 0.0
	var max_health := 0.0
	var max_energy := float(ship_data().get("mana_bonus", 0))
	var weapon_accuracy := 0.0
	for slot in equipment.keys():
		var item_id := str(equipment.get(slot, ""))
		if item_id.is_empty():
			continue
		var item: Dictionary = GameData.item(item_id)
		protection += float(item.get("defense", 0))
		magic_power += float(item.get("magic_power", 0))
		max_health += float(item.get("max_health", 0))
		if slot == "off_hand" and (item_id.find("buckler") >= 0 or str(item.get("equip", "")) == "off_hand"):
			has_shield = true
			shield_block = 12.0 + float(item.get("defense", 0))
			shield_power = 6.0 + float(item.get("defense", 0))
	var weapon: Dictionary = GameData.item(equipped_weapon)
	var wclass := str(weapon.get("weapon_class", ""))
	if wclass in ["rifle", "crossbow"]:
		weapon_accuracy = 8.0
	elif wclass in ["pistol"]:
		weapon_accuracy = 4.0
	elif wclass in ["heavy"]:
		weapon_accuracy = -4.0
	var other := 0
	for ability_id in learned_abilities:
		var ab: Dictionary = Stoneshard.ability(str(ability_id))
		if bool(ab.get("magic", false)) and str(ab.get("tree", "")) != "electromancy":
			other += 1
	return {
		"protection": protection,
		"shield_block": shield_block,
		"shield_power": shield_power,
		"has_shield": has_shield,
		"armor_weight": armor_weight(),
		"magic_power": magic_power,
		"max_health": max_health,
		"max_energy": max_energy,
		"weapon_accuracy": weapon_accuracy,
		"other_school_spells": other,
		"passives": Stoneshard.passive_bonuses(learned_abilities),
	}


func spend_stat(attr: String) -> String:
	if stat_points <= 0:
		return "No stat points to spend."
	if not attributes.has(attr):
		return "Unknown attribute."
	if int(attributes[attr]) >= Stoneshard.ATTR_CAP:
		return "%s is already at the cap of 30." % Stoneshard.ATTR_LABELS.get(attr, attr)
	attributes[attr] = int(attributes[attr]) + 1
	stat_points -= 1
	recalc_vitals(false)
	changed.emit()
	return "%s raised to %d." % [Stoneshard.ATTR_LABELS.get(attr, attr), int(attributes[attr])]


func gain_xp(amount: int, reason: String = "") -> void:
	if amount <= 0 or level >= Stoneshard.LEVEL_CAP:
		return
	xp += amount
	if not reason.is_empty():
		push_log("+%d XP  %s" % [amount, reason])
	while level < Stoneshard.LEVEL_CAP and xp >= Stoneshard.xp_to_next(level):
		xp -= Stoneshard.xp_to_next(level)
		level += 1
		stat_points += 1
		ability_points += 1
		push_log("Level %d. +1 Stat Point, +1 Ability Point." % level)
		leveled_up.emit(level)
	recalc_vitals(false)
	changed.emit()


func discover_zone(zone: String) -> void:
	if zone.is_empty() or discovered_zones.has(zone):
		return
	discovered_zones.append(zone)
	gain_xp(40, "Discovered %s" % str(GameData.ZONE_TITLES.get(zone, zone)))


func unlock_tree(tree_id: String) -> String:
	if not Stoneshard.TREES.has(tree_id):
		return "Unknown ability tree."
	if unlocked_trees.has(tree_id):
		return "%s is already unlocked." % str(Stoneshard.tree(tree_id).get("name", tree_id))
	unlocked_trees.append(tree_id)
	changed.emit()
	return "Unlocked %s." % str(Stoneshard.tree(tree_id).get("name", tree_id))


func read_slate(item_id: String) -> String:
	var item: Dictionary = GameData.item(item_id)
	var tree_id := str(item.get("tree", ""))
	if tree_id.is_empty():
		return "That is not a data slate."
	if count_item(item_id) <= 0:
		return "You do not have that slate."
	if unlocked_trees.has(tree_id):
		return "%s is already unlocked." % str(Stoneshard.tree(tree_id).get("name", tree_id))
	if not remove_item(item_id, 1):
		return "You do not have that slate."
	return unlock_tree(tree_id)


func can_learn(ability_id: String) -> String:
	var data: Dictionary = Stoneshard.ability(ability_id)
	if data.is_empty():
		return "Unknown ability."
	if learned_abilities.has(ability_id):
		return "Already learned."
	var tree_id := str(data.get("tree", ""))
	if not unlocked_trees.has(tree_id):
		return "Read the %s data slate first." % str(Stoneshard.tree(tree_id).get("name", tree_id))
	if ability_points <= 0:
		return "No ability points left."
	for req in data.get("requires", []):
		if not learned_abilities.has(str(req)):
			return "Learn the prerequisite ability first."
	return ""


func learn_ability(ability_id: String) -> String:
	var problem := can_learn(ability_id)
	if not problem.is_empty():
		return problem
	learned_abilities.append(ability_id)
	ability_points -= 1
	var data: Dictionary = Stoneshard.ability(ability_id)
	if str(data.get("kind", "")) == "active":
		_place_on_hotbar(ability_id)
	recalc_vitals(false)
	changed.emit()
	return "Learned %s." % str(data.get("name", ability_id))


func _place_on_hotbar(ability_id: String) -> void:
	if hotbar.has(ability_id):
		return
	for i in hotbar.size():
		if str(hotbar[i]).is_empty():
			hotbar[i] = ability_id
			return


func assign_hotbar(index: int, ability_id: String) -> void:
	if index < 0 or index >= hotbar.size():
		return
	if not ability_id.is_empty() and not learned_abilities.has(ability_id):
		return
	if not ability_id.is_empty() and str(Stoneshard.ability(ability_id).get("kind", "")) != "active":
		return
	hotbar[index] = ability_id
	changed.emit()


func _hotbar_for_origin(origin_key: String) -> Array:
	var bar: Array = []
	for ability_id in Stoneshard.origin(origin_key).get("abilities", []):
		bar.append(str(ability_id))
	while bar.size() < 9:
		bar.append("")
	return bar.slice(0, 9)


func xp_needed() -> int:
	return Stoneshard.xp_to_next(level)


func max_hp() -> float:
	var base := float(derived_stats().get("max_health", 100.0))
	base *= 1.0 - clampf(pain / 180.0, 0.0, 0.35)
	base *= 0.55 + 0.45 * (part_integrity("torso") / 100.0)
	return maxf(24.0, base)


func max_mana() -> float:
	return float(derived_stats().get("max_energy", 100.0))


func max_stamina() -> float:
	return max_mana()


func recalc_vitals(fill: bool) -> void:
	if fill:
		hp = max_hp()
		mana = max_mana()
		stamina = max_stamina()
	else:
		hp = clampf(hp, 0.0, max_hp())
		mana = clampf(mana, 0.0, max_mana())
		stamina = clampf(stamina, 0.0, max_stamina())


func armor_defense() -> float:
	var total := 0.0
	for slot in equipment.keys():
		var item_id := str(equipment.get(slot, ""))
		if item_id.is_empty():
			continue
		total += float(GameData.item(item_id).get("defense", 0))
	return total


func armor_weight() -> String:
	var chest := str(equipment.get("chest", equipped_armor))
	if chest.is_empty():
		return "light"
	return str(GameData.item(chest).get("weight", "light"))


func weapon_class() -> String:
	return str(GameData.item(equipped_weapon).get("weapon_class", ""))


func weapon_damage() -> float:
	var dmg := float(GameData.item(equipped_weapon).get("damage", 4))
	dmg *= float(derived_stats().get("weapon_damage", 100.0)) / 100.0
	dmg *= 0.65 + 0.35 * ((part_integrity("left_arm") + part_integrity("right_arm")) / 200.0)
	if bool(limb_injury.get("left_arm", false)) or bool(limb_injury.get("right_arm", false)):
		dmg *= 0.75
	return dmg


func weapon_range() -> int:
	return int(GameData.item(equipped_weapon).get("range", 1))


func accuracy() -> float:
	var acc := float(derived_stats().get("accuracy", 80.0)) / 100.0
	acc -= pain * 0.002
	if bool(limb_injury.get("left_arm", false)) or bool(limb_injury.get("right_arm", false)):
		acc -= 0.18
	if daze > 0:
		acc -= 0.2
	return clampf(acc, 0.25, 0.99)


func has_wand() -> bool:
	return weapon_class() == "wand" or equipped_weapon == "twin_coil_arc_pistol"


func mana_regen() -> float:
	var stats := derived_stats()
	var restoration := float(stats.get("energy_restoration", 100.0))
	var regen := max_mana() * 0.05 * (restoration / 100.0)
	return maxf(0.4, regen)


func energy_cost(base: int) -> int:
	var cost := float(base) * float(derived_stats().get("energy_cost", 100.0)) / 100.0
	if part_integrity("head") < 50.0:
		cost *= 1.35
	return maxi(0, int(ceil(cost)))


func cooldown_turns(base: int) -> int:
	var scaled := float(base) * float(derived_stats().get("cooldown_duration", 100.0)) / 100.0
	return maxi(0, int(ceil(scaled)))


func spell_damage(base: float, tree_id: String) -> float:
	var stats := derived_stats()
	var power := float(stats.get("magic_power", 100.0)) / 100.0
	var school := 1.0
	if tree_id == "electromancy":
		school += float(stats.get("electromantic_power", 0.0)) / 100.0
	return base * power * school


func roll_backfire(ability_id: String) -> bool:
	var data: Dictionary = Stoneshard.ability(ability_id)
	if not bool(data.get("magic", false)):
		return false
	var chance := float(derived_stats().get("backfire", 0.0)) + float(backfire.get(ability_id, 0.0))
	var failed := randf() * 100.0 < chance
	if failed:
		backfire[ability_id] = float(backfire.get(ability_id, 0.0)) + 30.0
	else:
		backfire[ability_id] = maxf(0.0, float(backfire.get(ability_id, 0.0)) - 10.0)
	return failed


func move_turn_cost() -> int:
	if bool(limb_injury.get("left_leg", false)) or bool(limb_injury.get("right_leg", false)):
		return 2
	if part_integrity("left_leg") < 40.0 or part_integrity("right_leg") < 40.0:
		return 2
	return 1


func part_integrity(part: String) -> float:
	return float(body.get(part, 100.0))


func is_bleeding() -> bool:
	for part in GameData.BODY_PARTS:
		if int(bleeding.get(part, 0)) > 0:
			return true
	return false


func ship_data() -> Dictionary:
	if active_ship.is_empty():
		return {}
	return GameData.SHIPS.get(active_ship, {})


func owns_ship() -> bool:
	return not owned_ships.is_empty()


func damage_multiplier() -> float:
	return 1.0 + float(ship_data().get("damage_bonus", 0.0))


func credit_multiplier() -> float:
	return 1.0 + float(ship_data().get("credit_bonus", 0.0))


func add_item(item_id: String, emit_change: bool = true) -> void:
	_stack_into(inventory, item_id, 1)
	rebuild_placements()
	if emit_change:
		changed.emit()


func remove_item(item_id: String, qty: int = 1) -> bool:
	return _unstack(inventory, item_id, qty)


func count_item(item_id: String, bag: Variant = null) -> int:
	var source: Array = inventory
	if bag is Array:
		source = bag
	for entry in source:
		if str(entry.get("id", "")) == item_id:
			return int(entry.get("qty", 0))
	return 0


func _stack_into(bag: Array, item_id: String, qty: int) -> void:
	for entry in bag:
		if str(entry.get("id", "")) == item_id:
			entry["qty"] = int(entry.get("qty", 0)) + qty
			return
	bag.append({"id": item_id, "qty": qty})


func _unstack(bag: Array, item_id: String, qty: int) -> bool:
	for i in bag.size():
		var entry: Dictionary = bag[i]
		if str(entry.get("id", "")) == item_id:
			var have := int(entry.get("qty", 0))
			if have < qty:
				return false
			have -= qty
			if have <= 0:
				bag.remove_at(i)
			else:
				entry["qty"] = have
			rebuild_placements()
			changed.emit()
			return true
	return false


func bag_slots(bag: Array) -> int:
	return bag.size()


func _auto_equip_from_inventory() -> void:
	var second_weapon := ""
	for entry in inventory:
		var item_id := str(entry.get("id", ""))
		var data: Dictionary = GameData.item(item_id)
		var slot := str(data.get("equip", ""))
		if slot.is_empty():
			continue
		if str(equipment.get(slot, "")).is_empty():
			equipment[slot] = item_id
		elif slot == "main_hand" and second_weapon.is_empty() and item_id != str(equipment.get("main_hand", "")):
			second_weapon = item_id
	loadout_i["main_hand"] = str(equipment.get("main_hand", ""))
	loadout_i["off_hand"] = str(equipment.get("off_hand", ""))
	loadout_ii["main_hand"] = second_weapon if not second_weapon.is_empty() else str(equipment.get("main_hand", ""))
	loadout_ii["off_hand"] = str(equipment.get("off_hand", ""))
	_sync_legacy_equipment()


func equipped_ids() -> Array:
	var ids: Array = []
	for slot in equipment.keys():
		var item_id := str(equipment.get(slot, ""))
		if not item_id.is_empty():
			ids.append(item_id)
	return ids


func is_equipped(item_id: String) -> bool:
	return equipped_ids().has(item_id)


func equip_item(item_id: String) -> String:
	var data: Dictionary = GameData.item(item_id)
	var slot := str(data.get("equip", ""))
	if slot.is_empty():
		return "That item cannot be equipped."
	if count_item(item_id) <= 0:
		return "You do not have that item."
	equipment[slot] = item_id
	if slot == "main_hand" or slot == "off_hand":
		if active_loadout == 0:
			loadout_i[slot] = item_id
		else:
			loadout_ii[slot] = item_id
	_sync_legacy_equipment()
	rebuild_placements()
	recalc_vitals(false)
	changed.emit()
	return "Equipped %s." % GameData.item_name(item_id)


func unequip_slot(slot: String) -> String:
	if not equipment.has(slot) or str(equipment.get(slot, "")).is_empty():
		return "Nothing equipped there."
	var item_id := str(equipment[slot])
	equipment[slot] = ""
	if slot == "main_hand" or slot == "off_hand":
		if active_loadout == 0:
			loadout_i[slot] = ""
		else:
			loadout_ii[slot] = ""
	_sync_legacy_equipment()
	rebuild_placements()
	recalc_vitals(false)
	changed.emit()
	return "Unequipped %s." % GameData.item_name(item_id)


func swap_loadout() -> String:
	if active_loadout == 0:
		loadout_i["main_hand"] = str(equipment.get("main_hand", ""))
		loadout_i["off_hand"] = str(equipment.get("off_hand", ""))
		active_loadout = 1
		equipment["main_hand"] = str(loadout_ii.get("main_hand", ""))
		equipment["off_hand"] = str(loadout_ii.get("off_hand", ""))
	else:
		loadout_ii["main_hand"] = str(equipment.get("main_hand", ""))
		loadout_ii["off_hand"] = str(equipment.get("off_hand", ""))
		active_loadout = 0
		equipment["main_hand"] = str(loadout_i.get("main_hand", ""))
		equipment["off_hand"] = str(loadout_i.get("off_hand", ""))
	_sync_legacy_equipment()
	changed.emit()
	return "Loadout %s  ·  %s" % ["II" if active_loadout == 1 else "I", GameData.item_name(equipped_weapon) if equipped_weapon else "Unarmed"]


func use_consumable(item_id: String, part: String = "") -> String:
	var data: Dictionary = GameData.item(item_id)
	if str(data.get("slot", "")) != "consumable":
		return "That item cannot be used."
	if count_item(item_id) <= 0:
		return "None left."
	var treat := str(data.get("treat", ""))
	var target := part if not part.is_empty() else selected_part
	if treat == "bandage":
		if int(bleeding.get(target, 0)) <= 0:
			return "No bleeding on %s." % target.replace("_", " ")
		if not remove_item(item_id, 1):
			return "None left."
		bleeding[target] = 0
		body[target] = minf(100.0, part_integrity(target) + 8.0)
		changed.emit()
		return "Bandaged %s. Bleeding stopped." % target.replace("_", " ")
	if treat == "splint":
		if target.find("arm") < 0 and target.find("leg") < 0:
			return "Splints treat arms and legs."
		if not bool(limb_injury.get(target, false)) and part_integrity(target) >= 80.0:
			return "No limb injury on %s." % target.replace("_", " ")
		if not remove_item(item_id, 1):
			return "None left."
		limb_injury[target] = false
		body[target] = minf(100.0, part_integrity(target) + 35.0)
		changed.emit()
		return "Splinted %s." % target.replace("_", " ")
	if treat == "pain":
		if not remove_item(item_id, 1):
			return "None left."
		pain = maxf(0.0, pain - 40.0)
		recalc_vitals(false)
		changed.emit()
		return "Painkillers dull the ache."
	if not remove_item(item_id, 1):
		return "None left."
	hp = minf(max_hp(), hp + float(data.get("heal", 0)))
	mana = minf(max_mana(), mana + float(data.get("mana", 0)))
	stamina = minf(max_stamina(), stamina + float(data.get("stamina", 0)))
	if item_id == "med_stim" or item_id == "trauma_kit":
		pain = maxf(0.0, pain - 8.0)
	changed.emit()
	return "Used %s." % GameData.item_name(item_id)


func apply_hit(raw_damage: float, part: String = "", slash: bool = true) -> Dictionary:
	var chosen := part
	if chosen.is_empty() or not body.has(chosen):
		chosen = GameData.BODY_PARTS[randi() % GameData.BODY_PARTS.size()]
	var mitigated := raw_damage
	if shield_turns > 0:
		mitigated *= 0.45
	mitigated = maxf(1.0, mitigated - armor_defense() * 0.35)
	hp = maxf(0.0, hp - mitigated)
	body[chosen] = maxf(0.0, part_integrity(chosen) - mitigated * 1.4)
	pain = minf(100.0, pain + mitigated * 0.45)
	var inflicted: PackedStringArray = []
	if slash and randf() < 0.38:
		bleeding[chosen] = int(bleeding.get(chosen, 0)) + 3
		inflicted.append("Bleed")
	if mitigated >= 10.0 and randf() < 0.28:
		shock = maxi(shock, 2)
		inflicted.append("Shock")
	if chosen == "head" and randf() < 0.4:
		daze = maxi(daze, 2)
		inflicted.append("Daze")
	if (chosen.find("arm") >= 0 or chosen.find("leg") >= 0) and part_integrity(chosen) < 55.0:
		limb_injury[chosen] = true
		inflicted.append("Limb Injury")
	if pain >= 25.0:
		inflicted.append("Pain")
	recalc_vitals(false)
	changed.emit()
	return {"damage": mitigated, "part": chosen, "effects": inflicted}


func tick_body() -> PackedStringArray:
	var notes: PackedStringArray = []
	var bleed_total := 0
	for part in GameData.BODY_PARTS:
		var ticks := int(bleeding.get(part, 0))
		if ticks > 0:
			bleed_total += 1
			bleeding[part] = ticks - 1
	if bleed_total > 0:
		hp = maxf(0.0, hp - float(bleed_total) * 3.0)
		notes.append("Bleed -%d" % (bleed_total * 3))
	if shock > 0:
		shock -= 1
		mana = maxf(0.0, mana - 2.0)
	if daze > 0:
		daze -= 1
	if pain > 0.0:
		pain = maxf(0.0, pain - 1.5)
	if shield_turns > 0:
		shield_turns -= 1
	if cloak_turns > 0:
		cloak_turns -= 1
	for ability_id in cooldowns.keys():
		cooldowns[ability_id] = maxi(0, int(cooldowns[ability_id]) - 1)
	mana = minf(max_mana(), mana + mana_regen())
	stamina = mana
	hunger = minf(100.0, hunger + 0.15)
	thirst = minf(100.0, thirst + 0.2)
	fatigue = minf(100.0, fatigue + 0.12)
	world_turn += 1
	recalc_vitals(false)
	changed.emit()
	return notes


func treat_part(item_id: String, part: String) -> String:
	selected_part = part
	return use_consumable(item_id, part)


func buy_item(item_id: String) -> String:
	var price := GameData.vendor_price(item_id, 0.0, true)
	if credits < price:
		return "Not enough Imperial Credits."
	credits -= price
	add_item(item_id, false)
	changed.emit()
	return "Purchased %s for %d CR." % [GameData.item_name(item_id), price]


func sell_item(item_id: String) -> String:
	if is_equipped(item_id) and count_item(item_id) <= 1:
		return "Unequip that item before selling your last one."
	if not remove_item(item_id, 1):
		return "You do not have that item."
	var price := GameData.vendor_price(item_id, 0.0, false)
	credits += price
	changed.emit()
	return "Sold %s for %d CR." % [GameData.item_name(item_id), price]


func buy_slate(tree_id: String) -> String:
	var slate := Stoneshard.slate_id(tree_id)
	if unlocked_trees.has(tree_id):
		return "%s is already unlocked." % str(Stoneshard.tree(tree_id).get("name", tree_id))
	var price := GameData.vendor_price(slate, 0.0, true)
	if credits < price:
		return "That data slate costs %d CR." % price
	credits -= price
	add_item(slate, false)
	changed.emit()
	return "Bought %s for %d CR. Read it from the inventory." % [GameData.item_name(slate), price]


func teach_tree(tree_id: String) -> String:
	if unlocked_trees.has(tree_id):
		return "%s is already unlocked." % str(Stoneshard.tree(tree_id).get("name", tree_id))
	var price := 60
	if credits < price:
		return "Instruction costs %d CR." % price
	credits -= price
	unlock_tree(tree_id)
	return "Venn unlocks %s for %d CR." % [str(Stoneshard.tree(tree_id).get("name", tree_id)), price]


func deposit_credits(amount: int) -> String:
	amount = clampi(amount, 0, credits)
	if amount <= 0:
		return "No credits to deposit."
	credits -= amount
	bank_credits += amount
	changed.emit()
	return "Deposited %d CR." % amount


func withdraw_credits(amount: int) -> String:
	amount = clampi(amount, 0, bank_credits)
	if amount <= 0:
		return "No banked credits to withdraw."
	bank_credits -= amount
	credits += amount
	changed.emit()
	return "Withdrew %d CR." % amount


func deposit_item(item_id: String) -> String:
	if bag_slots(bank_items) >= bank_capacity and count_item(item_id, bank_items) <= 0:
		return "Bank storage is full. Purchase a capacity upgrade."
	if is_equipped(item_id):
		return "Unequip that item before banking it."
	if not remove_item(item_id, 1):
		return "You do not have that item."
	_stack_into(bank_items, item_id, 1)
	changed.emit()
	return "Stored %s in the Imperium Bank." % GameData.item_name(item_id)


func withdraw_item(item_id: String) -> String:
	if not _unstack(bank_items, item_id, 1):
		return "That item is not in the bank."
	_stack_into(inventory, item_id, 1)
	changed.emit()
	return "Withdrew %s." % GameData.item_name(item_id)


func buy_bank_upgrade() -> String:
	for upgrade in GameData.BANK_UPGRADES:
		if bank_capacity < int(upgrade["capacity"]):
			var price := int(upgrade["price"])
			if credits < price:
				return "Upgrade costs %d CR." % price
			credits -= price
			bank_capacity = int(upgrade["capacity"])
			changed.emit()
			return "Bank capacity upgraded to %d stacks." % bank_capacity
	return "Bank is already at maximum capacity."


func buy_apartment() -> String:
	if apartment_owned:
		return "You already own a Personal Apartment."
	var price := 750
	if credits < price:
		return "A Personal Apartment costs %d CR." % price
	credits -= price
	apartment_owned = true
	changed.emit()
	return "Personal Apartment purchased. Rest here for full recovery and overflow storage."


func apartment_store(item_id: String) -> String:
	if not apartment_owned:
		return "Purchase an apartment first."
	if bag_slots(apartment_items) >= 20 and count_item(item_id, apartment_items) <= 0:
		return "Apartment storage is full."
	if is_equipped(item_id):
		return "Unequip that item first."
	if not remove_item(item_id, 1):
		return "You do not have that item."
	_stack_into(apartment_items, item_id, 1)
	changed.emit()
	return "Stored %s in apartment overflow." % GameData.item_name(item_id)


func apartment_take(item_id: String) -> String:
	if not _unstack(apartment_items, item_id, 1):
		return "That item is not in apartment storage."
	_stack_into(inventory, item_id, 1)
	changed.emit()
	return "Retrieved %s." % GameData.item_name(item_id)


func buy_ship(ship_id: String) -> String:
	if owned_ships.has(ship_id):
		active_ship = ship_id
		changed.emit()
		return "You already own the %s. It is now your active ship." % GameData.SHIPS[ship_id]["name"]
	var data: Dictionary = GameData.SHIPS.get(ship_id, {})
	if data.is_empty():
		return "Unknown ship."
	var price := int(data.get("price", 0))
	if credits < price:
		return "The %s costs %d CR." % [data.get("name", ship_id), price]
	credits -= price
	owned_ships.append(ship_id)
	active_ship = ship_id
	recalc_vitals(false)
	changed.emit()
	return "Purchased the %s. Shuttle fares are waived while you own a ship." % data.get("name", ship_id)


func shuttle_fare() -> int:
	return 0 if owns_ship() else 25


func zuno_unlocked() -> bool:
	return quest_step >= 3 or owns_ship() or grelok_defeated


func remember_world(zone: String, pos: Vector2, tile: Vector2i = Vector2i(-1, -1)) -> void:
	world_zone = zone
	location = "station" if zone == "station" or zone == "apartment" else zone
	player_x = pos.x
	player_y = pos.y
	if tile.x >= 0:
		player_tx = tile.x
		player_ty = tile.y


func mark_enemy_defeated(enemy_key: String) -> void:
	if enemy_key.is_empty() or defeated_enemies.has(enemy_key):
		return
	defeated_enemies.append(enemy_key)


func enemy_is_defeated(enemy_key: String) -> bool:
	return defeated_enemies.has(enemy_key)


func travel_to_zone(zone: String) -> String:
	if zone == "zuno" and not zuno_unlocked():
		return "Zuno Approach is locked. Clear the frontier relay or register a personal ship first."
	var fare := shuttle_fare()
	if zone != "station" and credits < fare:
		return "Shuttle fare is %d CR." % fare
	if zone != "station":
		credits -= fare
	location = "station" if zone == "station" or zone == "apartment" else zone
	world_zone = zone
	player_x = 0.0
	player_y = 0.0
	player_tx = 0
	player_ty = 0
	hp = minf(max_hp(), hp + 8.0)
	changed.emit()
	if zone == "station":
		return "Imperial Shuttle returns to the station hangar."
	if fare > 0:
		return "Imperial Shuttle departs for %s. Fare %d CR." % [GameData.ZONE_TITLES.get(zone, zone), fare]
	return "Your personal ship clears the hangar for %s." % GameData.ZONE_TITLES.get(zone, zone)


func travel_to_frontier() -> String:
	return travel_to_zone("frontier")


func rest_lounge() -> String:
	_apply_buff("lounge_rest", "Cantina Calm", 1.15, 3600)
	hp = minf(max_hp(), hp + max_hp() * 0.35)
	mana = minf(max_mana(), mana + max_mana() * 0.35)
	stamina = max_stamina()
	pain = maxf(0.0, pain - 20.0)
	changed.emit()
	return "You rest in the Spaceport Lounge. Health and Energy recover."


func rest_apartment() -> String:
	if not apartment_owned:
		return "You do not own an apartment."
	_apply_buff("apartment_rest", "Rested Quarters", 1.30, 5400)
	recalc_vitals(true)
	_reset_body()
	changed.emit()
	return "You rest in your apartment. Full recovery."


func rest_until_healed() -> String:
	var guard := 0
	while guard < 40 and (hp < max_hp() - 0.5 or is_bleeding() or pain > 8.0):
		hp = minf(max_hp(), hp + 4.0)
		mana = minf(max_mana(), mana + mana_regen())
		pain = maxf(0.0, pain - 4.0)
		for part in GameData.BODY_PARTS:
			body[part] = minf(100.0, part_integrity(part) + 3.0)
			if int(bleeding.get(part, 0)) > 0:
				bleeding[part] = int(bleeding[part]) - 1
		guard += 1
		world_turn += 1
	recalc_vitals(false)
	changed.emit()
	return "You rest until the worst of the hurt fades. Turns passed: %d." % guard


func _apply_buff(id: String, buff_name: String, skill_gain: float, duration_sec: int) -> void:
	prune_buffs()
	for i in range(buffs.size() - 1, -1, -1):
		if str(buffs[i].get("id", "")) == id:
			buffs.remove_at(i)
	buffs.append({
		"id": id,
		"name": buff_name,
		"skill_gain": skill_gain,
		"expires": Time.get_unix_time_from_system() + duration_sec,
	})


func prune_buffs() -> void:
	var now := Time.get_unix_time_from_system()
	for i in range(buffs.size() - 1, -1, -1):
		if float(buffs[i].get("expires", 0.0)) <= now:
			buffs.remove_at(i)


func buff_summary() -> String:
	prune_buffs()
	if buffs.is_empty():
		return "No active buffs"
	var names: PackedStringArray = []
	for buff in buffs:
		names.append(str(buff.get("name", "Buff")))
	return ", ".join(names)


func accept_quest() -> String:
	if quest_step > 0:
		return "The Rise of Grelok bounty is already underway."
	quest_step = 1
	gain_xp(80, "Bounty accepted")
	changed.emit()
	return "Bounty accepted: Break Grelok's brute raiders on the Arid Frontier."


func turn_in_quest() -> String:
	if quest_step != 5:
		return "Command has no completed bounty to close."
	quest_step = 6
	quest_complete = true
	credits += 600
	add_item("cobalt_staff", false)
	push_log("Command awards 600 CR and a Cobalt Arc-Staff.")
	changed.emit()
	return "Bounty closed. 600 Imperial Credits and a Cobalt Arc-Staff issued."


func note_combat_victory(encounter_id: String) -> void:
	match encounter_id:
		"bazaar_raiders":
			raider_packs_cleared += 1
			if quest_step == 1 and raider_packs_cleared >= 2:
				quest_step = 2
				gain_xp(120, "Raider packs broken")
				push_log("Quest updated: Salvage Relay Cores in Scrap Canyon.")
		"relay_sentinels":
			sentinels_cleared = true
			if quest_step == 3:
				quest_step = 4
				gain_xp(150, "Relay silenced")
				push_log("Quest updated: Storm Zuno Approach and break Grelok's citadel.")
		"zuno_patrol":
			push_log("Zuno patrol broken. The citadel still holds.")
		"grelok_boss":
			grelok_defeated = true
			if quest_step == 4:
				quest_step = 5
				push_log("Quest updated: Return to Command.")
			add_item("siegebreaker_axe", false)
			push_log("Grelok's Siegebreaker Cleaver recovered.")
	changed.emit()


func note_salvage_core() -> void:
	cores_salvaged += 1
	if quest_step == 2 and cores_salvaged >= 3:
		quest_step = 3
		push_log("Quest updated: Silence the Relay Outpost.")
	changed.emit()


func defeat_penalty() -> void:
	var loss := int(credits * 0.1)
	credits = max(0, credits - loss)
	location = "station"
	world_zone = "station"
	player_x = 0.0
	player_y = 0.0
	player_tx = 0
	player_ty = 0
	_reset_body()
	recalc_vitals(true)
	push_log("You wake in the station medbay. Lost %d CR." % loss)
	changed.emit()


func push_log(text: String) -> void:
	log_lines.append(text)
	if log_lines.size() > 40:
		log_lines.pop_front()
	message.emit(text)


func start_encounter(encounter: Dictionary, return_to: String) -> void:
	pending_encounter = encounter.duplicate(true)
	combat_return = return_to


func cooldown_of(ability_id: String) -> int:
	return int(cooldowns.get(ability_id, 0))


func set_cooldown(ability_id: String, turns: int) -> void:
	cooldowns[ability_id] = cooldown_turns(turns)


func _fill_belt() -> void:
	belt = ["", "", "", ""]
	var slot := 0
	for item_id in ["med_stim", "bandage", "splint", "painkillers", "mana_cell"]:
		if slot >= belt.size():
			break
		if count_item(item_id) > 0:
			belt[slot] = item_id
			slot += 1


func bag_counts() -> Dictionary:
	var counts: Dictionary = {}
	for entry in inventory:
		var item_id := str(entry.get("id", ""))
		counts[item_id] = int(counts.get(item_id, 0)) + int(entry.get("qty", 1))
	for slot in equipment.keys():
		var worn := str(equipment.get(slot, ""))
		if worn.is_empty():
			continue
		counts[worn] = int(counts.get(worn, 0)) - 1
		if int(counts[worn]) <= 0:
			counts.erase(worn)
	return counts


func ensure_placements() -> void:
	var expected: Dictionary = bag_counts()
	var seen: Dictionary = {}
	for place in placements:
		var item_id := str(place.get("id", ""))
		seen[item_id] = int(seen.get(item_id, 0)) + 1
		var size: Vector2i = Stoneshard.footprint(item_id)
		var px := int(place.get("x", 0))
		var py := int(place.get("y", 0))
		if int(place.get("w", 0)) != size.x or int(place.get("h", 0)) != size.y:
			rebuild_placements()
			return
		if px < 0 or py < 0 or px + size.x > Stoneshard.GRID_W or py + size.y > Stoneshard.GRID_H:
			rebuild_placements()
			return
	if seen.size() != expected.size():
		rebuild_placements()
		return
	for item_id in expected.keys():
		if int(seen.get(item_id, 0)) != int(expected[item_id]):
			rebuild_placements()
			return


func move_placement(index: int, x: int, y: int) -> bool:
	ensure_placements()
	if index < 0 or index >= placements.size():
		return false
	var place: Dictionary = placements[index]
	var item_id := str(place.get("id", ""))
	var size: Vector2i = Stoneshard.footprint(item_id)
	if x < 0 or y < 0 or x + size.x > Stoneshard.GRID_W or y + size.y > Stoneshard.GRID_H:
		return false
	var occupied: Dictionary = {}
	for i in placements.size():
		if i == index:
			continue
		var other: Dictionary = placements[i]
		for yy in int(other.get("h", 1)):
			for xx in int(other.get("w", 1)):
				occupied[Vector2i(int(other.get("x", 0)) + xx, int(other.get("y", 0)) + yy)] = true
	for yy in size.y:
		for xx in size.x:
			if occupied.has(Vector2i(x + xx, y + yy)):
				return false
	place["x"] = x
	place["y"] = y
	place["w"] = size.x
	place["h"] = size.y
	changed.emit()
	return true


func drop_item(item_id: String) -> String:
	if is_equipped(item_id) and count_item(item_id) <= 1:
		return "Unequip that item before dropping your last one."
	if not remove_item(item_id, 1):
		return "You do not have that item."
	push_log("Dropped %s." % GameData.item_name(item_id))
	return "Dropped %s." % GameData.item_name(item_id)


func rebuild_placements() -> void:
	placements.clear()
	var occupied: Dictionary = {}
	var skip: Dictionary = {}
	for slot in equipment.keys():
		var worn := str(equipment.get(slot, ""))
		if not worn.is_empty():
			skip[worn] = int(skip.get(worn, 0)) + 1
	for entry in inventory:
		var item_id := str(entry.get("id", ""))
		var qty := int(entry.get("qty", 1))
		for _n in qty:
			if int(skip.get(item_id, 0)) > 0:
				skip[item_id] = int(skip[item_id]) - 1
				continue
			var spot := _find_free_cell(item_id, occupied)
			if spot.x < 0:
				continue
			var size: Vector2i = Stoneshard.footprint(item_id)
			for y in size.y:
				for x in size.x:
					occupied[Vector2i(spot.x + x, spot.y + y)] = true
			placements.append({"id": item_id, "x": spot.x, "y": spot.y, "w": size.x, "h": size.y})


func _find_free_cell(item_id: String, occupied: Dictionary) -> Vector2i:
	var size: Vector2i = Stoneshard.footprint(item_id)
	for y in Stoneshard.GRID_H:
		for x in Stoneshard.GRID_W:
			if x + size.x > Stoneshard.GRID_W or y + size.y > Stoneshard.GRID_H:
				continue
			var free := true
			for yy in size.y:
				for xx in size.x:
					if occupied.has(Vector2i(x + xx, y + yy)):
						free = false
			if free:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func carry_weight() -> float:
	var total := 0.0
	for entry in inventory:
		var item: Dictionary = GameData.item(str(entry.get("id", "")))
		var w := str(item.get("weight", "light"))
		var unit := 1.0
		if w == "medium":
			unit = 2.0
		elif w == "heavy":
			unit = 3.5
		total += unit * float(entry.get("qty", 1))
	return total


func carry_capacity() -> float:
	return 28.0 + float(attributes.get("strength", 10)) * 1.5
