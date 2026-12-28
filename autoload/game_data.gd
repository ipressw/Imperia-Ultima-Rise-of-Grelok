extends Node

const GODOT_PIN := "4.3.stable"
const SKILL_CAP := 100.0
const TOTAL_SKILL_CAP := 700.0
const STARTING_SKILL := 50.0
const TRAINER_CAP := 30.0

const SKILLS: Array[String] = [
	"Electromancy",
	"Arc-Blades",
	"Marksmanship",
	"Tactics & Defense",
	"Med-Tech",
	"Cyber-Engineering",
	"Salvage & Mining",
	"Stealth & Recon",
	"Astrogation",
	"Mercantile",
	"Resilience",
]

const SKILL_BLURBS := {
	"Electromancy": "Arc-magic. Requires an electric wand or staff. Heavy armor chokes mana regen.",
	"Arc-Blades": "Forged voltaic swords, axes, and glaives. Low mana cost.",
	"Marksmanship": "Blasters, carbines, and repeaters. Low mana cost.",
	"Tactics & Defense": "Heavy armor, parrying, and damage mitigation.",
	"Med-Tech": "Stimulants, bio-repair, and combat triage.",
	"Cyber-Engineering": "Repair and tune weapons, armor, and field mods.",
	"Salvage & Mining": "Extract scrap, ore, and energy cores on the frontier.",
	"Stealth & Recon": "Cloaking, scouting, and ambush strikes.",
	"Astrogation": "Ship handling, fuel thrift, and planetary navigation.",
	"Mercantile": "Vendor discounts, appraisal, and sharper credit deals.",
	"Resilience": "Resist plasma shock and recover stamina.",
}

const ART := {
	"arid_frontier": "res://assets/art/arid_frontier.jpg",
	"night_spaceport": "res://assets/art/night_spaceport.jpg",
	"sallet_skirmish": "res://assets/art/sallet_skirmish.jpg",
	"cobalt_holo_ui": "res://assets/art/cobalt_holo_ui.jpg",
	"grelok_boss": "res://assets/art/grelok_boss.jpg",
	"char_creation_spacer": "res://assets/art/char_creation_spacer.jpg",
	"space_station_hub": "res://assets/art/space_station_hub.jpg",
}

# Item catalog. slot: weapon, armor, consumable, material, misc
const ITEMS := {
	"cracked_arc_wand": {
		"name": "Cracked Arc-Wand", "slot": "weapon", "weapon_class": "wand",
		"damage": 9, "defense": 0, "weight": "light", "price": 35, "tier": 0,
		"desc": "A hairline-fractured starter wand. Still spits a usable spark.",
	},
	"scrap_blade": {
		"name": "Scrap Blade", "slot": "weapon", "weapon_class": "blade",
		"damage": 10, "defense": 0, "weight": "light", "price": 35, "tier": 0,
		"desc": "A sharpened plate shard wrapped in cable. Honest frontier steel.",
	},
	"rusty_blaster": {
		"name": "Rusty Blaster", "slot": "weapon", "weapon_class": "blaster",
		"damage": 10, "defense": 0, "weight": "light", "price": 35, "tier": 0,
		"desc": "Pitted barrel, sticky trigger, still lethal at ten paces.",
	},
	"worn_spacer_tunic": {
		"name": "Worn Spacer Tunic", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 3, "weight": "light", "price": 20, "tier": 0,
		"desc": "Canvas and scuffed plating. Light enough for a clean mana flow.",
	},
	"scrap_buckler": {
		"name": "Scrap Buckler", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 5, "weight": "medium", "price": 40, "tier": 0,
		"desc": "A dented hatch cover with a welded grip.",
	},
	"salvage_cutter": {
		"name": "Salvage Cutter", "slot": "weapon", "weapon_class": "blade",
		"damage": 8, "defense": 0, "weight": "light", "price": 30, "tier": 0,
		"desc": "Industrial cutter. Better at hull plate than dueling, but it bites.",
	},
	"patch_cloak": {
		"name": "Patch Cloak", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 2, "weight": "light", "price": 28, "tier": 0,
		"desc": "A recon wrap that drinks station light.",
	},
	"field_repair_kit": {
		"name": "Field Repair Kit", "slot": "misc", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "tier": 0,
		"desc": "Solder, tape, and a prayer. Used by Cyber-Engineering.",
	},
	"nav_slate": {
		"name": "Nav-Slate", "slot": "misc", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "tier": 0,
		"desc": "A cracked astrogation slate with one working constellation.",
	},
	"traders_ledger": {
		"name": "Trader's Ledger", "slot": "misc", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "tier": 0,
		"desc": "Columns of debts, favors, and bazaar prices.",
	},
	"fortitude_tonic": {
		"name": "Fortitude Tonic", "slot": "consumable", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 18, "tier": 0,
		"heal": 18, "stamina": 20,
		"desc": "Bitter stimulant. Restores a little health and stamina.",
	},
	"med_stim": {
		"name": "Med-Stim", "slot": "consumable", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 15, "tier": 0,
		"heal": 35, "stamina": 0,
		"desc": "Standard Imperium field stim. Restores 35 HP.",
	},
	"scrap_metal": {
		"name": "Scrap Metal", "slot": "material", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 6, "tier": 0,
		"desc": "Frontier scrap. Vendors pay a few credits.",
	},
	"energy_core": {
		"name": "Energy Core", "slot": "material", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 22, "tier": 0,
		"desc": "Warm salvaged core. Command bounties ask for these.",
	},
	"charged_arc_wand": {
		"name": "Charged Arc-Wand", "slot": "weapon", "weapon_class": "wand",
		"damage": 16, "defense": 0, "weight": "light", "price": 180, "tier": 1,
		"desc": "Station-issue wand with a stable cobalt coil.",
	},
	"voltaic_saber": {
		"name": "Voltaic Saber", "slot": "weapon", "weapon_class": "blade",
		"damage": 17, "defense": 0, "weight": "light", "price": 190, "tier": 1,
		"desc": "A forged arc-blade with a crackling fuller.",
	},
	"frontier_carbine": {
		"name": "Frontier Carbine", "slot": "weapon", "weapon_class": "blaster",
		"damage": 17, "defense": 0, "weight": "light", "price": 190, "tier": 1,
		"desc": "Reliable mid-tier carbine favored by bazaar guards.",
	},
	"plated_spacer_vest": {
		"name": "Plated Spacer Vest", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 8, "weight": "medium", "price": 160, "tier": 1,
		"desc": "Layered plates over canvas. Honest protection.",
	},
	"coil_staff": {
		"name": "Cobalt Coil Staff", "slot": "weapon", "weapon_class": "wand",
		"damage": 22, "defense": 0, "weight": "light", "price": 420, "tier": 2,
		"desc": "Two-handed staff. Electromancy channels cleanly through the coil.",
	},
	"arc_glaive": {
		"name": "Arc Glaive", "slot": "weapon", "weapon_class": "blade",
		"damage": 23, "defense": 0, "weight": "medium", "price": 430, "tier": 2,
		"desc": "Long voltaic glaive used by station wardens.",
	},
	"heavy_repeater": {
		"name": "Heavy Repeater", "slot": "weapon", "weapon_class": "blaster",
		"damage": 23, "defense": 0, "weight": "medium", "price": 440, "tier": 2,
		"desc": "Squad repeater. Hungry for charge packs, generous with damage.",
	},
	"warden_mail": {
		"name": "Warden Mail", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 13, "weight": "heavy", "price": 400, "tier": 2,
		"desc": "Heavy station mail. Mana regen suffers under the plates.",
	},
	"trauma_kit": {
		"name": "Trauma Kit", "slot": "consumable", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 40, "tier": 1,
		"heal": 60, "stamina": 10,
		"desc": "Med-Tech field kit. Restores 60 HP.",
	},
	"mana_cell": {
		"name": "Mana Cell", "slot": "consumable", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 28, "tier": 1,
		"heal": 0, "mana": 30,
		"desc": "Condensed charge. Restores 30 mana.",
	},
	# High-tier sets — concept art reserved as obtainable gear.
	"frontier_bastion_rifle": {
		"name": "Frontier Bastion Carbine", "slot": "weapon", "weapon_class": "blaster",
		"damage": 30, "defense": 0, "weight": "medium", "price": 980, "tier": 3,
		"set": "Frontier Bastion", "art": "arid_frontier",
		"desc": "Sand-sealed carbine of the Bastion garrison.",
	},
	"frontier_bastion_plate": {
		"name": "Frontier Bastion Plate", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 18, "weight": "heavy", "price": 1100, "tier": 3,
		"set": "Frontier Bastion", "art": "arid_frontier",
		"desc": "Bronze-sand plate from the Arid Frontier. Heavy, stubborn, reliable.",
	},
	"nightport_saber": {
		"name": "Nightport Arc-Saber", "slot": "weapon", "weapon_class": "blade",
		"damage": 32, "defense": 0, "weight": "light", "price": 1250, "tier": 4,
		"set": "Nightport Vanguard", "art": "night_spaceport",
		"desc": "Violet arc-saber issued to Nightport Vanguard patrols.",
	},
	"nightport_coat": {
		"name": "Nightport Vanguard Coat", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 16, "weight": "medium", "price": 1180, "tier": 4,
		"set": "Nightport Vanguard", "art": "night_spaceport",
		"desc": "Hangar coat lined with shock weave. Medium weight.",
	},
	"sallet_glaive": {
		"name": "Sallet Warden Glaive", "slot": "weapon", "weapon_class": "blade",
		"damage": 34, "defense": 0, "weight": "medium", "price": 1480, "tier": 4,
		"set": "Sallet Warden", "art": "sallet_skirmish",
		"desc": "Arena-proven glaive of the slatted-sallet wardens.",
	},
	"sallet_plate": {
		"name": "Sallet Warden Plate", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 20, "weight": "heavy", "price": 1520, "tier": 4,
		"set": "Sallet Warden", "art": "sallet_skirmish",
		"desc": "Chevron knight-sallet harness. Heavy armor.",
	},
	"cobalt_staff": {
		"name": "Cobalt Holo-Staff", "slot": "weapon", "weapon_class": "wand",
		"damage": 36, "defense": 0, "weight": "light", "price": 1760, "tier": 5,
		"set": "Cobalt Holo-Plate", "art": "cobalt_holo_ui",
		"desc": "Holo-steel staff tuned to cobalt arc harmonics.",
	},
	"cobalt_plate": {
		"name": "Cobalt Holo-Plate", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 19, "weight": "medium", "price": 1840, "tier": 5,
		"set": "Cobalt Holo-Plate", "art": "cobalt_holo_ui",
		"desc": "Holo-steel plate. Medium weight, excellent channels for mana.",
	},
	"siegebreaker_axe": {
		"name": "Siegebreaker Arc-Axe", "slot": "weapon", "weapon_class": "blade",
		"damage": 40, "defense": 0, "weight": "heavy", "price": 2200, "tier": 5,
		"set": "Siegebreaker", "art": "grelok_boss",
		"desc": "Citadel axe crackling with stolen arc-fire.",
	},
	"siegebreaker_mail": {
		"name": "Siegebreaker Mail", "slot": "armor", "weapon_class": "",
		"damage": 0, "defense": 24, "weight": "heavy", "price": 2400, "tier": 5,
		"set": "Siegebreaker", "art": "grelok_boss",
		"desc": "Gothic citadel mail. Maximum protection, brutal mana penalty.",
	},
}

const STARTER_BY_SKILL := {
	"Electromancy": ["cracked_arc_wand"],
	"Arc-Blades": ["scrap_blade"],
	"Marksmanship": ["rusty_blaster"],
	"Tactics & Defense": ["scrap_buckler"],
	"Med-Tech": ["med_stim", "med_stim"],
	"Cyber-Engineering": ["field_repair_kit"],
	"Salvage & Mining": ["salvage_cutter"],
	"Stealth & Recon": ["patch_cloak"],
	"Astrogation": ["nav_slate"],
	"Mercantile": ["traders_ledger"],
	"Resilience": ["fortitude_tonic"],
}

const VENDORS := {
	"weapons": {
		"name": "Weapon Vendor",
		"stock": [
			"scrap_blade", "rusty_blaster", "voltaic_saber", "frontier_carbine",
			"arc_glaive", "heavy_repeater", "frontier_bastion_rifle", "nightport_saber",
			"sallet_glaive", "siegebreaker_axe",
		],
	},
	"armor": {
		"name": "Armor Vendor",
		"stock": [
			"worn_spacer_tunic", "scrap_buckler", "plated_spacer_vest", "warden_mail",
			"frontier_bastion_plate", "nightport_coat", "sallet_plate", "cobalt_plate",
			"siegebreaker_mail",
		],
	},
	"electromancy": {
		"name": "Electromancy Vendor",
		"stock": [
			"cracked_arc_wand", "charged_arc_wand", "coil_staff", "cobalt_staff", "mana_cell",
		],
	},
	"medtech": {
		"name": "Med-Tech & Supplies",
		"stock": ["med_stim", "trauma_kit", "fortitude_tonic", "mana_cell", "field_repair_kit"],
	},
}

const SHIPS := {
	"dust_courier": {
		"name": "Dust Courier",
		"price": 280,
		"desc": "Light courier. Free frontier travel and +8% salvage credits.",
		"damage_bonus": 0.0,
		"credit_bonus": 0.08,
		"mana_bonus": 0,
	},
	"frontier_cutter": {
		"name": "Frontier Cutter",
		"price": 720,
		"desc": "Armed cutter. Free travel, +8% combat damage, +5% salvage credits.",
		"damage_bonus": 0.08,
		"credit_bonus": 0.05,
		"mana_bonus": 5,
	},
	"imperium_corvette": {
		"name": "Imperium Corvette",
		"price": 1680,
		"desc": "Personal corvette. Free travel, +12% damage, +10% credits, +12 max mana.",
		"damage_bonus": 0.12,
		"credit_bonus": 0.10,
		"mana_bonus": 12,
	},
}

const BANK_UPGRADES := [
	{"capacity": 20, "price": 120, "label": "Bank Vault I (+8 slots)"},
	{"capacity": 28, "price": 280, "label": "Bank Vault II (+8 slots)"},
	{"capacity": 40, "price": 600, "label": "Bank Vault III (+12 slots)"},
]

const QUEST_STEPS := [
	{
		"id": 0,
		"title": "Report to Command",
		"detail": "Walk Center Plaza and speak with the Imperial Faction Quest Commander. Rival houses have united against Grelok's brute horde.",
	},
	{
		"id": 1,
		"title": "Break the Frontier Raiders",
		"detail": "Take the Hangar shuttle to the Arid Frontier and defeat two brute raider packs raiding the settlement for supplies.",
	},
	{
		"id": 2,
		"title": "Salvage Relay Cores",
		"detail": "Work the Scrap Canyon salvage and mining nodes until you recover 3 Energy Cores.",
	},
	{
		"id": 3,
		"title": "Silence the Relay",
		"detail": "Engage the brute-held relay crew on the Arid Frontier and restore Imperial control.",
	},
	{
		"id": 4,
		"title": "Storm Zuno Approach",
		"detail": "Shuttle to volcanic Zuno, Grelok's outer-rim forward stronghold, and defeat Warlord Grelok in his dark-magic citadel.",
	},
	{
		"id": 5,
		"title": "Return to Command",
		"detail": "Walk back to Center Plaza and report victory to the Quest Commander.",
	},
	{
		"id": 6,
		"title": "Rise of Grelok — Complete",
		"detail": "Zuno's citadel is broken. The united Imperium remembers your name.",
	},
]

const ENEMIES := {
	"frontier_raider": {
		"name": "Brute Raider",
		"hp": 42, "damage": 9, "speed": 10, "credits": 18, "xp_skill": "Marksmanship",
		"art": "arid_frontier", "rig": "brute", "move": 3, "attack_range": 1,
	},
	"dune_stalker": {
		"name": "Brute Stalker",
		"hp": 36, "damage": 11, "speed": 14, "credits": 16, "xp_skill": "Stealth & Recon",
		"art": "arid_frontier", "rig": "brute", "move": 4, "attack_range": 1,
	},
	"rogue_sentinel": {
		"name": "Brute Relay Guard",
		"hp": 58, "damage": 12, "speed": 8, "credits": 28, "xp_skill": "Cyber-Engineering",
		"art": "sallet_skirmish", "rig": "brute", "move": 3, "attack_range": 1,
	},
	"zuno_brute": {
		"name": "Zuno Brute",
		"hp": 64, "damage": 13, "speed": 9, "credits": 26, "xp_skill": "Tactics & Defense",
		"art": "grelok_boss", "rig": "brute", "move": 3, "attack_range": 1,
	},
	"zuno_caster": {
		"name": "Grelok Hexer",
		"hp": 48, "damage": 15, "speed": 12, "credits": 30, "xp_skill": "Electromancy",
		"art": "grelok_boss", "rig": "caster", "move": 3, "attack_range": 3, "caster": true,
	},
	"arena_rookie": {
		"name": "Arena Rookie",
		"hp": 48, "damage": 10, "speed": 11, "credits": 0, "xp_skill": "Tactics & Defense",
		"art": "sallet_skirmish", "rig": "npc", "move": 3, "attack_range": 1,
	},
	"arena_duelist": {
		"name": "Sallet Duelist",
		"hp": 72, "damage": 14, "speed": 12, "credits": 0, "xp_skill": "Arc-Blades",
		"art": "sallet_skirmish", "rig": "npc", "move": 3, "attack_range": 1,
	},
	"arena_ace": {
		"name": "Nightport Ace",
		"hp": 96, "damage": 17, "speed": 13, "credits": 0, "xp_skill": "Electromancy",
		"art": "night_spaceport", "rig": "npc", "move": 3, "attack_range": 3, "caster": true,
	},
	"grelok": {
		"name": "Warlord Grelok",
		"hp": 240, "damage": 18, "speed": 11, "credits": 400, "xp_skill": "Tactics & Defense",
		"art": "grelok_boss", "boss": true, "rig": "grelok", "move": 3, "attack_range": 3, "caster": true,
	},
}

const ARENA_BOUTS := [
	{"id": "arena_rookie", "wager": 25, "label": "Rookie Bout — 25 CR"},
	{"id": "arena_duelist", "wager": 75, "label": "Duelist Bout — 75 CR"},
	{"id": "arena_ace", "wager": 150, "label": "Ace Bout — 150 CR"},
]

const ZONE_TITLES := {
	"station": "Imperial Space Station — Center Plaza",
	"apartment": "Personal Apartment",
	"frontier": "Arid Frontier — Outer-Rim Settlement",
	"zuno": "Zuno Approach — Volcanic Stronghold",
}

const CANON_INTRO := "Rival Imperial factions have been forced to unite. A brute humanoid species from deep space beyond Imperium jurisdiction now raids helpless outer-rim worlds for supplies. Their warlord, Grelok, wields dark magic from a volcanic forward stronghold on Zuno."

const NPCS := {
	"trainer": {"name": "Skill Trainer Venn", "rig": "imperial", "zone": "station"},
	"bank": {"name": "Bank Teller Sera", "rig": "imperial", "zone": "station"},
	"commander": {"name": "Quest Commander Hale", "rig": "imperial", "zone": "station"},
	"weapons": {"name": "Weapon Vendor", "rig": "vendor", "zone": "station"},
	"armor": {"name": "Armor Vendor", "rig": "vendor", "zone": "station"},
	"electromancy": {"name": "Electromancy Vendor", "rig": "vendor", "zone": "station"},
	"supplies": {"name": "Supplies Vendor", "rig": "vendor", "zone": "station"},
	"shuttle": {"name": "Shuttle Officer", "rig": "imperial", "zone": "station"},
	"shipwright": {"name": "Shipwright", "rig": "vendor", "zone": "station"},
	"hangar_clerk": {"name": "Hangar Clerk", "rig": "imperial", "zone": "station"},
	"housing": {"name": "Housing Vendor", "rig": "vendor", "zone": "station"},
	"apartment_door": {"name": "Apartment Door", "rig": "prop", "zone": "station"},
	"arena": {"name": "Arena Master", "rig": "imperial", "zone": "station"},
	"lounge": {"name": "Lounge Host", "rig": "vendor", "zone": "station"},
	"buyer": {"name": "Bazaar Buyer", "rig": "vendor", "zone": "frontier"},
	"settler": {"name": "Frontier Settler", "rig": "vendor", "zone": "frontier"},
	"zuno_scout": {"name": "Imperial Scout", "rig": "imperial", "zone": "zuno"},
}


func item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


func item_name(id: String) -> String:
	var data: Dictionary = item(id)
	return str(data.get("name", id))


func art_path(key: String) -> String:
	return str(ART.get(key, ART["space_station_hub"]))


func starter_kit_for(skills: Array) -> Array[String]:
	var kit: Array[String] = ["worn_spacer_tunic", "med_stim", "med_stim", "med_stim"]
	for skill in skills:
		var extras: Array = STARTER_BY_SKILL.get(str(skill), [])
		for item_id in extras:
			kit.append(str(item_id))
	if not _kit_has_weapon(kit):
		kit.append("scrap_blade")
	return kit


func _kit_has_weapon(kit: Array) -> bool:
	for item_id in kit:
		if str(item(str(item_id)).get("slot", "")) == "weapon":
			return true
	return false


func vendor_price(item_id: String, mercantile: float, buying: bool) -> int:
	var base := int(item(item_id).get("price", 1))
	var discount := clampf(mercantile / 250.0, 0.0, 0.28)
	if buying:
		return max(1, int(round(base * (1.0 - discount))))
	return max(1, int(round(base * 0.45 * (1.0 + discount * 0.5))))
