extends Control

var encounter: Dictionary
var enemies: Array = []
var log_label: Label
var enemy_box: VBoxContainer
var action_box: VBoxContainer
var submenu: String = "root"
var player_guarding: bool = false
var static_shield: bool = false
var overcharge: bool = false
var first_turn: bool = true
var combat_over: bool = false
var phase_banner: Label
var hp_bar: ProgressBar
var mana_bar: ProgressBar
var stam_bar: ProgressBar
var vitals_label: Label


func _ready() -> void:
	encounter = GameState.pending_encounter.duplicate(true)
	if encounter.is_empty():
		encounter = {
			"id": "bazaar_raiders",
			"title": "Frontier Raiders",
			"enemies": ["frontier_raider"],
			"backdrop": "arid_frontier",
			"can_retreat": true,
			"arena": false,
			"wager": 0,
		}
	_spawn_enemies()
	UIKit.full_rect(self)
	UIKit.backdrop(self, str(encounter.get("backdrop", "arid_frontier")), 0.42)
	_build()
	_log("Combat start: %s" % str(encounter.get("title", "Encounter")))
	_refresh()
	UIKit.focus_first(action_box)


func _spawn_enemies() -> void:
	enemies.clear()
	var scale := 1.0 + GameState.total_skills() / 900.0
	for enemy_id in encounter.get("enemies", []):
		var base: Dictionary = GameData.ENEMIES.get(str(enemy_id), GameData.ENEMIES["frontier_raider"]).duplicate(true)
		base["id"] = str(enemy_id)
		base["max_hp"] = int(round(float(base.get("hp", 40)) * scale))
		base["hp"] = base["max_hp"]
		base["damage"] = int(round(float(base.get("damage", 8)) * (0.9 + scale * 0.15)))
		enemies.append(base)


func _build() -> void:
	var root := UIKit.vbox(8)
	add_child(UIKit.margin(root, 14))
	var header := UIKit.hbox(8)
	root.add_child(header)
	header.add_child(UIKit.label(str(encounter.get("title", "Combat")), 24, UIKit.AMBER))
	phase_banner = UIKit.label("", 16, UIKit.COBALT)
	header.add_child(phase_banner)

	var mid := UIKit.hbox(12)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(mid)

	var left := UIKit.panel()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_child(left)
	var left_v := UIKit.vbox(8)
	left.add_child(left_v)
	left_v.add_child(UIKit.label("Hostiles", 16, UIKit.COBALT))
	enemy_box = UIKit.vbox(6)
	left_v.add_child(enemy_box)
	log_label = UIKit.label("", 14, UIKit.TEXT)
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.add_child(log_label)

	var right := UIKit.panel()
	right.custom_minimum_size = Vector2(420, 0)
	mid.add_child(right)
	var right_v := UIKit.vbox(8)
	right.add_child(right_v)
	vitals_label = UIKit.label("", 14, UIKit.TEXT)
	right_v.add_child(vitals_label)
	hp_bar = UIKit.bar(UIKit.HP)
	mana_bar = UIKit.bar(UIKit.MANA)
	stam_bar = UIKit.bar(UIKit.STAMINA)
	right_v.add_child(hp_bar)
	right_v.add_child(mana_bar)
	right_v.add_child(stam_bar)
	action_box = UIKit.vbox(6)
	action_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(action_box)


func _refresh() -> void:
	GameState.recalc_vitals(false)
	hp_bar.max_value = GameState.max_hp()
	mana_bar.max_value = GameState.max_mana()
	stam_bar.max_value = GameState.max_stamina()
	hp_bar.value = GameState.hp
	mana_bar.value = GameState.mana
	stam_bar.value = GameState.stamina
	vitals_label.text = "%s\nHP %.0f/%.0f   Mana %.0f/%.0f   Stam %.0f/%.0f\nWeapon: %s   Armor: %s (%s)\nMana regen: %.1f" % [
		GameState.spacer_name, GameState.hp, GameState.max_hp(), GameState.mana, GameState.max_mana(),
		GameState.stamina, GameState.max_stamina(),
		GameData.item_name(GameState.equipped_weapon) if GameState.equipped_weapon else "Unarmed",
		GameData.item_name(GameState.equipped_armor) if GameState.equipped_armor else "None",
		GameState.armor_weight(), GameState.mana_regen(),
	]
	_refresh_enemies()
	_refresh_actions()
	_refresh_phase()


func _refresh_enemies() -> void:
	for child in enemy_box.get_children():
		child.queue_free()
	for enemy in enemies:
		var hp := int(enemy.get("hp", 0))
		var mx := int(enemy.get("max_hp", 1))
		var row := UIKit.vbox(2)
		row.add_child(UIKit.label("%s   %d / %d" % [enemy.get("name", "Foe"), max(hp, 0), mx], 16, UIKit.TEXT if hp > 0 else UIKit.MUTED))
		var bar := UIKit.bar(UIKit.DANGER)
		bar.max_value = mx
		bar.value = max(hp, 0)
		row.add_child(bar)
		enemy_box.add_child(row)


func _refresh_phase() -> void:
	if str(encounter.get("id", "")) != "grelok_boss" or enemies.is_empty():
		phase_banner.text = ""
		return
	var g: Dictionary = enemies[0]
	var ratio := float(g.get("hp", 0)) / float(g.get("max_hp", 1))
	if ratio > 0.5:
		phase_banner.text = "Phase I — Warlord"
	elif ratio > 0.25:
		phase_banner.text = "Phase II — Siegebreaker Rage"
	else:
		phase_banner.text = "Phase III — Citadel Overcharge"


func _refresh_actions() -> void:
	for child in action_box.get_children():
		child.queue_free()
	if combat_over:
		var done := UIKit.button("Continue")
		done.pressed.connect(_leave)
		action_box.add_child(done)
		UIKit.focus_first(action_box)
		return
	match submenu:
		"electro":
			action_box.add_child(UIKit.label("Electromancy — wand/staff required", 14, UIKit.COBALT))
			_act("Spark Bolt  (8 mana)", _spark_bolt)
			_act("Chain Arc  (14 mana)", _chain_arc)
			_act("Static Shield  (10 mana)", _static_shield)
			_act("Overcharge  (12 mana)", _overcharge)
			_act("Back", _root_menu)
		"skills":
			action_box.add_child(UIKit.label("Combat skills — low mana cost", 14, UIKit.COBALT))
			_act("Arc-Blade Cleave  (6 mana)", _cleave)
			_act("Focused Shot  (5 mana)", _focused_shot)
			_act("Field Triage  (8 mana)", _triage)
			_act("Ambush  (7 mana)", _ambush)
			_act("Back", _root_menu)
		"items":
			action_box.add_child(UIKit.label("Pack", 14, UIKit.COBALT))
			_act("Use Med-Stim  (%d)" % GameState.count_item("med_stim"), _use_stim)
			_act("Use Trauma Kit  (%d)" % GameState.count_item("trauma_kit"), _use_trauma)
			_act("Use Mana Cell  (%d)" % GameState.count_item("mana_cell"), _use_cell)
			_act("Back", _root_menu)
		_:
			_act("Attack", _attack)
			_act("Electromancy", _open_electro)
			_act("Skills", _open_skills)
			_act("Items", _open_items)
			_act("Guard", _guard)
			if bool(encounter.get("can_retreat", true)):
				_act("Retreat", _retreat)
	UIKit.focus_first(action_box)


func _act(text: String, callback: Callable) -> void:
	var btn := UIKit.button(text, 40)
	btn.pressed.connect(callback)
	action_box.add_child(btn)


func _root_menu() -> void:
	submenu = "root"
	_refresh_actions()


func _open_electro() -> void:
	submenu = "electro"
	_refresh_actions()


func _open_skills() -> void:
	submenu = "skills"
	_refresh_actions()


func _open_items() -> void:
	submenu = "items"
	_refresh_actions()


func _living() -> Array:
	var out: Array = []
	for enemy in enemies:
		if int(enemy.get("hp", 0)) > 0:
			out.append(enemy)
	return out


func _target() -> Dictionary:
	var living := _living()
	if living.is_empty():
		return {}
	return living[0]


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


func _deal(enemy: Dictionary, amount: float, skill: String) -> void:
	if enemy.is_empty():
		return
	var dmg := int(round(amount * GameState.damage_multiplier()))
	if overcharge and skill == "Electromancy":
		dmg = int(round(dmg * 1.5))
		overcharge = false
		_log("Overcharge surges through the strike.")
	enemy["hp"] = int(enemy.get("hp", 0)) - dmg
	_log("Hit %s for %d." % [enemy.get("name", "foe"), dmg])
	GameState.gain_skill(skill)
	if int(enemy.get("hp", 0)) <= 0:
		_log("%s falls." % enemy.get("name", "Foe"))
		var pay := int(round(float(enemy.get("credits", 0)) * GameState.credit_multiplier()))
		if pay > 0:
			GameState.credits += pay
			_log("+%d Imperial Credits." % pay)


func _attack() -> void:
	if not _spend(0.0, 8.0):
		return
	var wclass := GameState.weapon_class()
	var skill := "Resilience"
	match wclass:
		"wand":
			skill = "Electromancy"
		"blade":
			skill = "Arc-Blades"
		"blaster":
			skill = "Marksmanship"
	var power := 6.0 + GameState.weapon_damage() + GameState.skill_value(skill) * 0.12
	_deal(_target(), power, skill)
	_end_player_turn()


func _spark_bolt() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(8.0, 2.0):
		return
	var power := 10.0 + GameState.weapon_damage() * 0.6 + GameState.skill_value("Electromancy") * 0.22
	_deal(_target(), power, "Electromancy")
	_end_player_turn()


func _chain_arc() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(14.0, 3.0):
		return
	var power := 8.0 + GameState.skill_value("Electromancy") * 0.18
	for enemy in _living():
		_deal(enemy, power, "Electromancy")
	_end_player_turn()


func _static_shield() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(10.0, 2.0):
		return
	static_shield = true
	GameState.gain_skill("Electromancy")
	_log("Static Shield crackles around you.")
	_end_player_turn()


func _overcharge() -> void:
	if not GameState.has_wand():
		_log("Electromancy requires an electric wand or staff.")
		return
	if not _spend(12.0, 2.0):
		return
	overcharge = true
	GameState.gain_skill("Electromancy")
	_log("Wand coils overcharge. Next electromancy strike is amplified.")
	_end_player_turn()


func _cleave() -> void:
	if GameState.weapon_class() != "blade":
		_log("Arc-Blade Cleave needs a blade equipped.")
		return
	if not _spend(6.0, 10.0):
		return
	var power := 12.0 + GameState.weapon_damage() + GameState.skill_value("Arc-Blades") * 0.2
	_deal(_target(), power, "Arc-Blades")
	_end_player_turn()


func _focused_shot() -> void:
	if GameState.weapon_class() != "blaster":
		_log("Focused Shot needs a blaster equipped.")
		return
	if not _spend(5.0, 8.0):
		return
	var power := 12.0 + GameState.weapon_damage() + GameState.skill_value("Marksmanship") * 0.22
	_deal(_target(), power, "Marksmanship")
	_end_player_turn()


func _triage() -> void:
	if not _spend(8.0, 4.0):
		return
	var heal := 16.0 + GameState.skill_value("Med-Tech") * 0.35
	GameState.hp = minf(GameState.max_hp(), GameState.hp + heal)
	GameState.gain_skill("Med-Tech")
	_log("Field Triage restores %.0f HP." % heal)
	_end_player_turn()


func _ambush() -> void:
	if not _spend(7.0, 9.0):
		return
	var power := 10.0 + GameState.weapon_damage() * 0.8 + GameState.skill_value("Stealth & Recon") * 0.24
	if first_turn:
		power *= 1.45
		_log("Ambush from concealment.")
	_deal(_target(), power, "Stealth & Recon")
	_end_player_turn()


func _use_stim() -> void:
	if GameState.count_item("med_stim") <= 0:
		_log("No Med-Stims left.")
		return
	_log(GameState.use_consumable("med_stim"))
	_end_player_turn()


func _use_trauma() -> void:
	if GameState.count_item("trauma_kit") <= 0:
		_log("No Trauma Kits left.")
		return
	_log(GameState.use_consumable("trauma_kit"))
	_end_player_turn()


func _use_cell() -> void:
	if GameState.count_item("mana_cell") <= 0:
		_log("No Mana Cells left.")
		return
	_log(GameState.use_consumable("mana_cell"))
	_end_player_turn()


func _guard() -> void:
	player_guarding = true
	GameState.stamina = minf(GameState.max_stamina(), GameState.stamina + 12.0)
	GameState.gain_skill("Tactics & Defense")
	_log("You set a guard stance.")
	_end_player_turn()


func _retreat() -> void:
	GameState.gain_skill("Stealth & Recon")
	_log("You break contact and retreat.")
	combat_over = true
	if bool(encounter.get("arena", false)):
		_log("Arena wager forfeited.")
	SaveManager.autosave()
	_refresh()


func _end_player_turn() -> void:
	first_turn = false
	submenu = "root"
	if _living().is_empty():
		_victory()
		return
	_enemy_turns()
	if GameState.hp <= 0.0:
		_defeat()
		return
	GameState.mana = minf(GameState.max_mana(), GameState.mana + GameState.mana_regen())
	GameState.stamina = minf(GameState.max_stamina(), GameState.stamina + 8.0 + GameState.skill_value("Resilience") * 0.05)
	player_guarding = false
	static_shield = false
	_refresh()


func _enemy_turns() -> void:
	for enemy in enemies:
		if int(enemy.get("hp", 0)) <= 0:
			continue
		var dmg := float(enemy.get("damage", 8))
		if str(encounter.get("id", "")) == "grelok_boss":
			var ratio := float(enemy.get("hp", 0)) / float(enemy.get("max_hp", 1))
			if ratio <= 0.5:
				dmg *= 1.25
			if ratio <= 0.25:
				dmg *= 1.2
				_log("Citadel Overcharge arcs across the floor.")
				GameState.gain_skill("Resilience")
		var mitigated := dmg - GameState.armor_defense() * 0.35 - GameState.skill_value("Tactics & Defense") * 0.04
		if player_guarding:
			mitigated *= 0.5
		if static_shield:
			mitigated *= 0.55
		mitigated = maxf(1.0, mitigated)
		GameState.hp -= mitigated
		_log("%s hits you for %.0f." % [enemy.get("name", "Foe"), mitigated])
		GameState.gain_skill("Tactics & Defense")
		if GameState.armor_weight() == "heavy":
			GameState.gain_skill("Tactics & Defense", 0.1)
		if GameState.hp <= 0.0:
			return


func _victory() -> void:
	combat_over = true
	_log("Victory.")
	var encounter_id := str(encounter.get("id", ""))
	if bool(encounter.get("arena", false)):
		var pot := int(encounter.get("wager", 0)) * 2
		GameState.credits += pot
		_log("Arena purse: %d CR." % pot)
		GameState.gain_skill("Tactics & Defense")
	else:
		GameState.note_combat_victory(encounter_id)
		if randf() < 0.45:
			GameState.add_item("scrap_metal")
			_log("Salvaged Scrap Metal.")
		if encounter_id == "dune_stalkers" and randf() < 0.4:
			GameState.add_item("med_stim")
			_log("Recovered a Med-Stim.")
	GameState.pending_encounter.clear()
	SaveManager.autosave()
	_refresh()


func _defeat() -> void:
	combat_over = true
	GameState.hp = 0.0
	_log("You collapse.")
	if bool(encounter.get("arena", false)):
		_log("Arena wager lost.")
		GameState.location = "station"
		GameState.recalc_vitals(true)
	else:
		GameState.defeat_penalty()
	GameState.pending_encounter.clear()
	SaveManager.autosave()
	_refresh()


func _leave() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if GameState.combat_return == "station" or GameState.location == "station":
		main.show_station()
	else:
		main.show_frontier()


func _log(text: String) -> void:
	var existing := log_label.text if log_label else ""
	var lines := existing.split("\n")
	lines.append(text)
	if lines.size() > 12:
		lines = lines.slice(lines.size() - 12, lines.size())
	if log_label:
		log_label.text = "\n".join(lines)
	GameState.push_log(text)
