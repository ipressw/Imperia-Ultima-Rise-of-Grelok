extends Node

const LEVEL_CAP := 30
const ATTR_CAP := 30
const GRID_W := 10
const GRID_H := 6
const CELL := 36

const ATTRIBUTES: Array[String] = ["strength", "agility", "perception", "vitality", "willpower"]
const ATTR_LABELS := {
	"strength": "Strength", "agility": "Agility", "perception": "Perception",
	"vitality": "Vitality", "willpower": "Willpower",
}

const TREES := {
	"arc_blades": {"name": "Arc-Blades and Swords", "category": "weapon", "weapon": "sword", "icon": "serrated_blade", "slate": "slate_arc_blades", "blurb": "Close cuts and guards for swords and arc-blades."},
	"axes": {"name": "Axes", "category": "weapon", "weapon": "axe", "icon": "frontier_boarding_axe", "slate": "slate_axes", "blurb": "Heavy chops that split armor and stagger a foe."},
	"maces": {"name": "Maces and Hammers", "category": "weapon", "weapon": "mace", "icon": "wrench_hammer", "slate": "slate_maces", "blurb": "Blunt blows that dent plate and break guard."},
	"polearms": {"name": "Polearms", "category": "weapon", "weapon": "polearm", "icon": "voltaic_halberd", "slate": "slate_polearms", "blurb": "Reaching thrusts that strike from two tiles away."},
	"daggers": {"name": "Daggers", "category": "weapon", "weapon": "dagger", "icon": "curved_dagger", "slate": "slate_daggers", "blurb": "Fast close work for scouts and light blades."},
	"pistols": {"name": "Pistols", "category": "weapon", "weapon": "pistol", "icon": "revolver_pistol", "slate": "slate_pistols", "blurb": "Short-range shots for a sidearm in tight decks."},
	"rifles": {"name": "Rifles and Carbines", "category": "weapon", "weapon": "rifle", "icon": "scoped_rifle", "slate": "slate_rifles", "blurb": "Long shots across open lanes and desert ground."},
	"crossbows": {"name": "Crossbows", "category": "weapon", "weapon": "crossbow", "icon": "crossbow", "slate": "slate_crossbows", "blurb": "Quiet bolts favored by canyon scouts."},
	"heavy_weapons": {"name": "Heavy Weapons and Flak", "category": "weapon", "weapon": "heavy", "icon": "scrap_flak_cannon", "slate": "slate_heavy_weapons", "blurb": "Slow, loud fire that covers a wide lane."},
	"shields": {"name": "Shields", "category": "weapon", "weapon": "shield", "icon": "riveted_buckler", "slate": "slate_shields", "blurb": "Blocks and counters while a shield is raised."},
	"combat_tactics": {"name": "Combat Tactics", "category": "utility", "weapon": "", "icon": "shockwave_ring", "slate": "slate_combat_tactics", "blurb": "Footwork, shouts, and openings in a fight."},
	"survival_medtech": {"name": "Survival and Med-Tech", "category": "utility", "weapon": "", "icon": "medkit_heal", "slate": "slate_survival_medtech", "blurb": "Field treatment, rest, and keeping the body working."},
	"athletics": {"name": "Athletics", "category": "utility", "weapon": "", "icon": "frost_spikes", "slate": "slate_athletics", "blurb": "Movement, stamina, and getting clear of a bad tile."},
	"stealth_recon": {"name": "Stealth and Recon", "category": "utility", "weapon": "", "icon": "shadow_cloak", "slate": "slate_stealth_recon", "blurb": "Hiding, spotting, and slipping past a watch."},
	"cyber_engineering": {"name": "Cyber-Engineering", "category": "utility", "weapon": "", "icon": "auto_turret", "slate": "slate_cyber_engineering", "blurb": "Turrets, repairs, and machines set on the deck."},
	"electromancy": {"name": "Electromancy", "category": "magic", "weapon": "wand", "icon": "chain_lightning", "slate": "slate_electromancy", "blurb": "Shock bolts and coils. A wand or arc staff is required, and heavy armor chokes the cast."},
	"void_arts": {"name": "Void Arts", "category": "magic", "weapon": "wand", "icon": "void_vortex", "slate": "slate_void_arts", "blurb": "Rifts and pulls drawn from beyond the Imperium."},
}

const TREE_ORDER := {
	"weapon": ["arc_blades", "axes", "maces", "polearms", "daggers", "pistols", "rifles", "crossbows", "heavy_weapons", "shields"],
	"utility": ["combat_tactics", "survival_medtech", "athletics", "stealth_recon", "cyber_engineering"],
	"magic": ["electromancy", "void_arts"],
}

const ABILITIES := {
	"arc_blades_1": {"id": "arc_blades_1", "tree": "arc_blades", "name": "Arc Cut", "kind": "active", "effect": "cleave", "tier": 1, "requires": [], "energy": 6, "cooldown": 2, "range": 1, "damage": 8, "icon": "serrated_blade", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "A short voltaic cut. Needs a sword or arc-blade."},
	"arc_blades_2": {"id": "arc_blades_2", "tree": "arc_blades", "name": "Guard Stance", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["arc_blades_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "While a sword is held, +6% Block Chance."},
	"arc_blades_3": {"id": "arc_blades_3", "tree": "arc_blades", "name": "Riposte", "kind": "active", "effect": "strike", "tier": 1, "requires": ["arc_blades_1"], "energy": 8, "cooldown": 4, "range": 1, "damage": 11, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "A counter cut that hits harder after a block."},
	"arc_blades_4": {"id": "arc_blades_4", "tree": "arc_blades", "name": "Tempered Edge", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["arc_blades_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "+8% Weapon Damage with swords."},
	"arc_blades_5": {"id": "arc_blades_5", "tree": "arc_blades", "name": "Sweeping Arc", "kind": "active", "effect": "cleave", "tier": 2, "requires": ["arc_blades_3"], "energy": 12, "cooldown": 5, "range": 1, "damage": 10, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "Sweep adjacent foes in a frontal arc."},
	"arc_blades_6": {"id": "arc_blades_6", "tree": "arc_blades", "name": "Duelist Footwork", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["arc_blades_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "+4% Dodge while a sword is held."},
	"arc_blades_7": {"id": "arc_blades_7", "tree": "arc_blades", "name": "Execution Cut", "kind": "active", "effect": "strike", "tier": 3, "requires": ["arc_blades_6"], "energy": 16, "cooldown": 8, "range": 1, "damage": 18, "icon": "serrated_blade", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "A finishing cut against a wounded foe."},
	"arc_blades_8": {"id": "arc_blades_8", "tree": "arc_blades", "name": "Blade Mastery", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["arc_blades_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "+5% Crit Chance with swords."},
	"arc_blades_9": {"id": "arc_blades_9", "tree": "arc_blades", "name": "Storm Flourish", "kind": "active", "effect": "ring", "tier": 3, "requires": ["arc_blades_6"], "energy": 20, "cooldown": 10, "range": 1, "damage": 14, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "sword", "desc": "A spinning cut around the wielder."},
	"axes_1": {"id": "axes_1", "tree": "axes", "name": "Hook Chop", "kind": "active", "effect": "strike", "tier": 1, "requires": [], "energy": 7, "cooldown": 3, "range": 1, "damage": 10, "icon": "frontier_boarding_axe", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "A hooked axe blow."},
	"axes_2": {"id": "axes_2", "tree": "axes", "name": "Haft Grip", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["axes_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "+6% Armor Damage with axes."},
	"axes_3": {"id": "axes_3", "tree": "axes", "name": "Cleave Timber", "kind": "active", "effect": "cleave", "tier": 1, "requires": ["axes_1"], "energy": 11, "cooldown": 5, "range": 1, "damage": 12, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "A wide axe sweep."},
	"axes_4": {"id": "axes_4", "tree": "axes", "name": "Splinter", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["axes_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "Axe hits have a chance to bleed."},
	"axes_5": {"id": "axes_5", "tree": "axes", "name": "Boarder's Rush", "kind": "active", "effect": "knockback", "tier": 2, "requires": ["axes_3"], "energy": 12, "cooldown": 6, "range": 1, "damage": 9, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "Drive a foe back with the haft."},
	"axes_6": {"id": "axes_6", "tree": "axes", "name": "Heavy Bit", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["axes_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "+10% Bodypart Damage with axes."},
	"axes_7": {"id": "axes_7", "tree": "axes", "name": "Skull Split", "kind": "active", "effect": "strike", "tier": 3, "requires": ["axes_6"], "energy": 16, "cooldown": 8, "range": 1, "damage": 20, "icon": "frontier_boarding_axe", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "A committed overhead chop."},
	"axes_8": {"id": "axes_8", "tree": "axes", "name": "Reaver", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["axes_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "+8% Weapon Damage with axes."},
	"axes_9": {"id": "axes_9", "tree": "axes", "name": "Whirl Bit", "kind": "active", "effect": "ring", "tier": 3, "requires": ["axes_6"], "energy": 18, "cooldown": 10, "range": 1, "damage": 13, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "axe", "desc": "Spin the axe through adjacent tiles."},
	"maces_1": {"id": "maces_1", "tree": "maces", "name": "Dent", "kind": "active", "effect": "strike", "tier": 1, "requires": [], "energy": 7, "cooldown": 3, "range": 1, "damage": 10, "icon": "wrench_hammer", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "A blunt blow that rattles armor."},
	"maces_2": {"id": "maces_2", "tree": "maces", "name": "Weighted Head", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["maces_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "+8% Armor Damage with maces."},
	"maces_3": {"id": "maces_3", "tree": "maces", "name": "Stagger Blow", "kind": "active", "effect": "strike", "tier": 1, "requires": ["maces_1"], "energy": 10, "cooldown": 5, "range": 1, "damage": 12, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "A blow that can daze."},
	"maces_4": {"id": "maces_4", "tree": "maces", "name": "Brace", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["maces_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "+4 Block Power while a mace is held."},
	"maces_5": {"id": "maces_5", "tree": "maces", "name": "Shock Hammer", "kind": "active", "effect": "knockback", "tier": 2, "requires": ["maces_3"], "energy": 12, "cooldown": 6, "range": 1, "damage": 11, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "Hammer a foe off balance."},
	"maces_6": {"id": "maces_6", "tree": "maces", "name": "Crushing Force", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["maces_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "+8% Weapon Damage with maces."},
	"maces_7": {"id": "maces_7", "tree": "maces", "name": "Anvil Drop", "kind": "active", "effect": "strike", "tier": 3, "requires": ["maces_6"], "energy": 16, "cooldown": 8, "range": 1, "damage": 19, "icon": "wrench_hammer", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "A heavy overhead smash."},
	"maces_8": {"id": "maces_8", "tree": "maces", "name": "Bone Breaker", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["maces_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "+10% Bodypart Damage with maces."},
	"maces_9": {"id": "maces_9", "tree": "maces", "name": "Quake Slam", "kind": "active", "effect": "ring", "tier": 3, "requires": ["maces_6"], "energy": 18, "cooldown": 10, "range": 1, "damage": 14, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "mace", "desc": "Slam the ground and hit adjacent foes."},
	"polearms_1": {"id": "polearms_1", "tree": "polearms", "name": "Thrust", "kind": "active", "effect": "strike", "tier": 1, "requires": [], "energy": 6, "cooldown": 2, "range": 2, "damage": 9, "icon": "voltaic_halberd", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "A reaching thrust. Polearms strike at range 2."},
	"polearms_2": {"id": "polearms_2", "tree": "polearms", "name": "Long Haft", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["polearms_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "Polearm range is treated as at least 2."},
	"polearms_3": {"id": "polearms_3", "tree": "polearms", "name": "Hook Pull", "kind": "active", "effect": "strike", "tier": 1, "requires": ["polearms_1"], "energy": 9, "cooldown": 4, "range": 2, "damage": 11, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "Hook and strike a foe two tiles away."},
	"polearms_4": {"id": "polearms_4", "tree": "polearms", "name": "Set Spear", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["polearms_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "+5% Counter Chance with polearms."},
	"polearms_5": {"id": "polearms_5", "tree": "polearms", "name": "Sweep Haft", "kind": "active", "effect": "cleave", "tier": 2, "requires": ["polearms_3"], "energy": 12, "cooldown": 5, "range": 2, "damage": 10, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "Sweep foes in reach."},
	"polearms_6": {"id": "polearms_6", "tree": "polearms", "name": "Pike Discipline", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["polearms_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "+6% Accuracy with polearms."},
	"polearms_7": {"id": "polearms_7", "tree": "polearms", "name": "Impale", "kind": "active", "effect": "strike", "tier": 3, "requires": ["polearms_6"], "energy": 16, "cooldown": 8, "range": 2, "damage": 18, "icon": "voltaic_halberd", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "A committed thrust."},
	"polearms_8": {"id": "polearms_8", "tree": "polearms", "name": "Halberd Drill", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["polearms_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "+8% Weapon Damage with polearms."},
	"polearms_9": {"id": "polearms_9", "tree": "polearms", "name": "Whirl Pike", "kind": "active", "effect": "ring", "tier": 3, "requires": ["polearms_6"], "energy": 18, "cooldown": 10, "range": 2, "damage": 13, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "polearm", "desc": "Spin the polearm through nearby tiles."},
	"daggers_1": {"id": "daggers_1", "tree": "daggers", "name": "Quick Stab", "kind": "active", "effect": "strike", "tier": 1, "requires": [], "energy": 4, "cooldown": 1, "range": 1, "damage": 7, "icon": "curved_dagger", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "A fast dagger stab."},
	"daggers_2": {"id": "daggers_2", "tree": "daggers", "name": "Light Grip", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["daggers_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "−1 Fumble Chance with daggers."},
	"daggers_3": {"id": "daggers_3", "tree": "daggers", "name": "Kidney Cut", "kind": "active", "effect": "strike", "tier": 1, "requires": ["daggers_1"], "energy": 7, "cooldown": 3, "range": 1, "damage": 9, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "A cut that favors bleeding."},
	"daggers_4": {"id": "daggers_4", "tree": "daggers", "name": "Ambush Edge", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["daggers_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "Cloaked dagger strikes deal +20% damage."},
	"daggers_5": {"id": "daggers_5", "tree": "daggers", "name": "Flurry", "kind": "active", "effect": "strike", "tier": 2, "requires": ["daggers_3"], "energy": 10, "cooldown": 4, "range": 1, "damage": 12, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "Two quick cuts resolved as one heavy hit."},
	"daggers_6": {"id": "daggers_6", "tree": "daggers", "name": "Find Gap", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["daggers_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "+6% Armor Penetration with daggers."},
	"daggers_7": {"id": "daggers_7", "tree": "daggers", "name": "Assassinate", "kind": "active", "effect": "strike", "tier": 3, "requires": ["daggers_6"], "energy": 14, "cooldown": 7, "range": 1, "damage": 16, "icon": "curved_dagger", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "A precise strike on a distracted foe."},
	"daggers_8": {"id": "daggers_8", "tree": "daggers", "name": "Twin Tempo", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["daggers_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "+5% Crit Chance with daggers."},
	"daggers_9": {"id": "daggers_9", "tree": "daggers", "name": "Death Mark", "kind": "active", "effect": "strike", "tier": 3, "requires": ["daggers_6"], "energy": 16, "cooldown": 9, "range": 1, "damage": 18, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "dagger", "desc": "Mark and cut a single target."},
	"pistols_1": {"id": "pistols_1", "tree": "pistols", "name": "Snap Shot", "kind": "active", "effect": "bolt", "tier": 1, "requires": [], "energy": 5, "cooldown": 2, "range": 5, "damage": 8, "icon": "revolver_pistol", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "A quick pistol shot."},
	"pistols_2": {"id": "pistols_2", "tree": "pistols", "name": "Sidearm Drill", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["pistols_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "+5% Accuracy with pistols."},
	"pistols_3": {"id": "pistols_3", "tree": "pistols", "name": "Double Tap", "kind": "active", "effect": "bolt", "tier": 1, "requires": ["pistols_1"], "energy": 8, "cooldown": 3, "range": 5, "damage": 11, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "Two shots resolved as one hit."},
	"pistols_4": {"id": "pistols_4", "tree": "pistols", "name": "Close Work", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["pistols_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "Pistols lose less Accuracy at short range."},
	"pistols_5": {"id": "pistols_5", "tree": "pistols", "name": "Suppressing Shot", "kind": "active", "effect": "bolt", "tier": 2, "requires": ["pistols_3"], "energy": 10, "cooldown": 5, "range": 5, "damage": 10, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "A shot that can daze."},
	"pistols_6": {"id": "pistols_6", "tree": "pistols", "name": "Steady Hand", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["pistols_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "−2 Fumble Chance with pistols."},
	"pistols_7": {"id": "pistols_7", "tree": "pistols", "name": "Headshot", "kind": "active", "effect": "bolt", "tier": 3, "requires": ["pistols_6"], "energy": 14, "cooldown": 7, "range": 5, "damage": 16, "icon": "revolver_pistol", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "A carefully aimed pistol shot."},
	"pistols_8": {"id": "pistols_8", "tree": "pistols", "name": "Gunslinger", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["pistols_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "+6% Crit Chance with pistols."},
	"pistols_9": {"id": "pistols_9", "tree": "pistols", "name": "Fan Fire", "kind": "active", "effect": "cone", "tier": 3, "requires": ["pistols_6"], "energy": 16, "cooldown": 8, "range": 4, "damage": 12, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "pistol", "desc": "A short fan of pistol fire."},
	"rifles_1": {"id": "rifles_1", "tree": "rifles", "name": "Aimed Shot", "kind": "active", "effect": "bolt", "tier": 1, "requires": [], "energy": 7, "cooldown": 3, "range": 7, "damage": 12, "icon": "scoped_rifle", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "A aimed rifle shot."},
	"rifles_2": {"id": "rifles_2", "tree": "rifles", "name": "Long Glass", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["rifles_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "+1 rifle range."},
	"rifles_3": {"id": "rifles_3", "tree": "rifles", "name": "Controlled Burst", "kind": "active", "effect": "bolt", "tier": 1, "requires": ["rifles_1"], "energy": 10, "cooldown": 4, "range": 6, "damage": 14, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "A short burst."},
	"rifles_4": {"id": "rifles_4", "tree": "rifles", "name": "Braced Stock", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["rifles_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "+6% Accuracy with rifles."},
	"rifles_5": {"id": "rifles_5", "tree": "rifles", "name": "Piercing Round", "kind": "active", "effect": "bolt", "tier": 2, "requires": ["rifles_3"], "energy": 12, "cooldown": 6, "range": 7, "damage": 15, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "A shot with extra armor penetration."},
	"rifles_6": {"id": "rifles_6", "tree": "rifles", "name": "Marksman Breath", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["rifles_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "+4% Crit Chance with rifles."},
	"rifles_7": {"id": "rifles_7", "tree": "rifles", "name": "Kill Shot", "kind": "active", "effect": "bolt", "tier": 3, "requires": ["rifles_6"], "energy": 16, "cooldown": 8, "range": 8, "damage": 20, "icon": "scoped_rifle", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "A committed long shot."},
	"rifles_8": {"id": "rifles_8", "tree": "rifles", "name": "Rifle Drill", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["rifles_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "+8% Weapon Damage with rifles."},
	"rifles_9": {"id": "rifles_9", "tree": "rifles", "name": "Overwatch", "kind": "active", "effect": "bolt", "tier": 3, "requires": ["rifles_6"], "energy": 14, "cooldown": 7, "range": 8, "damage": 13, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "rifle", "desc": "A readied shot down a lane."},
	"crossbows_1": {"id": "crossbows_1", "tree": "crossbows", "name": "Loose Bolt", "kind": "active", "effect": "bolt", "tier": 1, "requires": [], "energy": 6, "cooldown": 3, "range": 6, "damage": 10, "icon": "crossbow", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "A quiet crossbow shot."},
	"crossbows_2": {"id": "crossbows_2", "tree": "crossbows", "name": "Crank", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["crossbows_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "+4% Accuracy with crossbows."},
	"crossbows_3": {"id": "crossbows_3", "tree": "crossbows", "name": "Pinning Bolt", "kind": "active", "effect": "bolt", "tier": 1, "requires": ["crossbows_1"], "energy": 9, "cooldown": 5, "range": 6, "damage": 12, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "A bolt that can immobilize."},
	"crossbows_4": {"id": "crossbows_4", "tree": "crossbows", "name": "Bodkin", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["crossbows_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "+8% Armor Penetration with crossbows."},
	"crossbows_5": {"id": "crossbows_5", "tree": "crossbows", "name": "Harpoon Line", "kind": "active", "effect": "bolt", "tier": 2, "requires": ["crossbows_3"], "energy": 11, "cooldown": 6, "range": 6, "damage": 13, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "A heavy bolt."},
	"crossbows_6": {"id": "crossbows_6", "tree": "crossbows", "name": "Silent Draw", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["crossbows_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "Crossbow shots make less noise. +3% Crit."},
	"crossbows_7": {"id": "crossbows_7", "tree": "crossbows", "name": "Heart Bolt", "kind": "active", "effect": "bolt", "tier": 3, "requires": ["crossbows_6"], "energy": 15, "cooldown": 8, "range": 6, "damage": 18, "icon": "crossbow", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "A carefully placed bolt."},
	"crossbows_8": {"id": "crossbows_8", "tree": "crossbows", "name": "Windlass", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["crossbows_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "+8% Weapon Damage with crossbows."},
	"crossbows_9": {"id": "crossbows_9", "tree": "crossbows", "name": "Volley", "kind": "active", "effect": "cone", "tier": 3, "requires": ["crossbows_6"], "energy": 16, "cooldown": 9, "range": 5, "damage": 12, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "crossbow", "desc": "Loose across a short fan."},
	"heavy_weapons_1": {"id": "heavy_weapons_1", "tree": "heavy_weapons", "name": "Scatter", "kind": "active", "effect": "cone", "tier": 1, "requires": [], "energy": 8, "cooldown": 4, "range": 3, "damage": 12, "icon": "scrap_flak_cannon", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "A short flak blast."},
	"heavy_weapons_2": {"id": "heavy_weapons_2", "tree": "heavy_weapons", "name": "Braced Mount", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["heavy_weapons_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "+6% Weapon Damage with heavy weapons."},
	"heavy_weapons_3": {"id": "heavy_weapons_3", "tree": "heavy_weapons", "name": "Slug", "kind": "active", "effect": "bolt", "tier": 1, "requires": ["heavy_weapons_1"], "energy": 10, "cooldown": 5, "range": 4, "damage": 14, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "A heavy slug."},
	"heavy_weapons_4": {"id": "heavy_weapons_4", "tree": "heavy_weapons", "name": "Recoil Drill", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["heavy_weapons_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "−2 Fumble Chance with heavy weapons."},
	"heavy_weapons_5": {"id": "heavy_weapons_5", "tree": "heavy_weapons", "name": "Flak Burst", "kind": "active", "effect": "cone", "tier": 2, "requires": ["heavy_weapons_3"], "energy": 14, "cooldown": 7, "range": 3, "damage": 15, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "A wider flak cone."},
	"heavy_weapons_6": {"id": "heavy_weapons_6", "tree": "heavy_weapons", "name": "Shrapnel", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["heavy_weapons_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "Heavy hits can bleed."},
	"heavy_weapons_7": {"id": "heavy_weapons_7", "tree": "heavy_weapons", "name": "Breach Shot", "kind": "active", "effect": "bolt", "tier": 3, "requires": ["heavy_weapons_6"], "energy": 16, "cooldown": 8, "range": 3, "damage": 20, "icon": "scrap_flak_cannon", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "A close breach shot."},
	"heavy_weapons_8": {"id": "heavy_weapons_8", "tree": "heavy_weapons", "name": "Gun Crew", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["heavy_weapons_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "+5% Crit Chance with heavy weapons."},
	"heavy_weapons_9": {"id": "heavy_weapons_9", "tree": "heavy_weapons", "name": "Saturation", "kind": "active", "effect": "ring", "tier": 3, "requires": ["heavy_weapons_6"], "energy": 20, "cooldown": 11, "range": 2, "damage": 14, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "heavy", "desc": "Dump flak around the shooter."},
	"shields_1": {"id": "shields_1", "tree": "shields", "name": "Raise Shield", "kind": "active", "effect": "shield", "tier": 1, "requires": [], "energy": 6, "cooldown": 4, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "Brace behind the shield for 3 turns."},
	"shields_2": {"id": "shields_2", "tree": "shields", "name": "Shield Rim", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["shields_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "+8% Block Chance with a shield."},
	"shields_3": {"id": "shields_3", "tree": "shields", "name": "Bash", "kind": "active", "effect": "knockback", "tier": 1, "requires": ["shields_1"], "energy": 8, "cooldown": 4, "range": 1, "damage": 8, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "Bash a foe back with the shield."},
	"shields_4": {"id": "shields_4", "tree": "shields", "name": "Boss Grip", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["shields_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "+4 Block Power."},
	"shields_5": {"id": "shields_5", "tree": "shields", "name": "Cover Ally", "kind": "active", "effect": "shield", "tier": 2, "requires": ["shields_3"], "energy": 10, "cooldown": 6, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "A longer brace. +Block for 4 turns."},
	"shields_6": {"id": "shields_6", "tree": "shields", "name": "Deflect", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["shields_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "+4% Dodge while a shield is equipped."},
	"shields_7": {"id": "shields_7", "tree": "shields", "name": "Shield Wall", "kind": "active", "effect": "shield", "tier": 3, "requires": ["shields_6"], "energy": 14, "cooldown": 8, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "A hard brace that also restores Block Power."},
	"shields_8": {"id": "shields_8", "tree": "shields", "name": "Tower Drill", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["shields_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "+6 Protection while a shield is equipped."},
	"shields_9": {"id": "shields_9", "tree": "shields", "name": "Reprisal", "kind": "active", "effect": "strike", "tier": 3, "requires": ["shields_6"], "energy": 12, "cooldown": 6, "range": 1, "damage": 10, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "shield", "desc": "Bash and strike in one motion."},
	"combat_tactics_1": {"id": "combat_tactics_1", "tree": "combat_tactics", "name": "Knockback", "kind": "active", "effect": "knockback", "tier": 1, "requires": [], "energy": 6, "cooldown": 3, "range": 1, "damage": 6, "icon": "chain_lightning", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Slam a foe one tile back."},
	"combat_tactics_2": {"id": "combat_tactics_2", "tree": "combat_tactics", "name": "Read the Line", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["combat_tactics_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4% Accuracy."},
	"combat_tactics_3": {"id": "combat_tactics_3", "tree": "combat_tactics", "name": "Shockwave Ring", "kind": "active", "effect": "ring", "tier": 1, "requires": ["combat_tactics_1"], "energy": 12, "cooldown": 5, "range": 1, "damage": 9, "icon": "shockwave_ring", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Knock adjacent foes back."},
	"combat_tactics_4": {"id": "combat_tactics_4", "tree": "combat_tactics", "name": "Hold Ground", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["combat_tactics_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+5% Move Resistance."},
	"combat_tactics_5": {"id": "combat_tactics_5", "tree": "combat_tactics", "name": "War Cry", "kind": "active", "effect": "buff", "tier": 2, "requires": ["combat_tactics_3"], "energy": 10, "cooldown": 8, "range": 0, "damage": 0, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "For 4 turns, +8% Weapon Damage."},
	"combat_tactics_6": {"id": "combat_tactics_6", "tree": "combat_tactics", "name": "Opportunist", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["combat_tactics_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4% Crit Chance."},
	"combat_tactics_7": {"id": "combat_tactics_7", "tree": "combat_tactics", "name": "Break Formation", "kind": "active", "effect": "cleave", "tier": 3, "requires": ["combat_tactics_6"], "energy": 14, "cooldown": 7, "range": 1, "damage": 11, "icon": "solar_burst", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Strike every adjacent foe."},
	"combat_tactics_8": {"id": "combat_tactics_8", "tree": "combat_tactics", "name": "Veteran", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["combat_tactics_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+5% Weapon Damage."},
	"combat_tactics_9": {"id": "combat_tactics_9", "tree": "combat_tactics", "name": "Last Stand", "kind": "active", "effect": "buff", "tier": 3, "requires": ["combat_tactics_6"], "energy": 16, "cooldown": 12, "range": 0, "damage": 0, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "For 3 turns, +10 Protection."},
	"survival_medtech_1": {"id": "survival_medtech_1", "tree": "survival_medtech", "name": "Medkit Heal", "kind": "active", "effect": "heal", "tier": 1, "requires": [], "energy": 8, "cooldown": 4, "range": 0, "damage": 0, "icon": "medkit_heal", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Field triage. Restores Health and eases Pain."},
	"survival_medtech_2": {"id": "survival_medtech_2", "tree": "survival_medtech", "name": "Field Dressing", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["survival_medtech_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+8% Healing Efficiency."},
	"survival_medtech_3": {"id": "survival_medtech_3", "tree": "survival_medtech", "name": "Stim Surge", "kind": "active", "effect": "heal", "tier": 1, "requires": ["survival_medtech_1"], "energy": 10, "cooldown": 6, "range": 0, "damage": 0, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A stronger heal and a Pain drop."},
	"survival_medtech_4": {"id": "survival_medtech_4", "tree": "survival_medtech", "name": "Triage", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["survival_medtech_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Bandages restore more body-part health."},
	"survival_medtech_5": {"id": "survival_medtech_5", "tree": "survival_medtech", "name": "Trauma Protocol", "kind": "active", "effect": "heal", "tier": 2, "requires": ["survival_medtech_3"], "energy": 14, "cooldown": 8, "range": 0, "damage": 0, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Restore a large amount of Health."},
	"survival_medtech_6": {"id": "survival_medtech_6", "tree": "survival_medtech", "name": "Hardy", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["survival_medtech_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+10 Max Health."},
	"survival_medtech_7": {"id": "survival_medtech_7", "tree": "survival_medtech", "name": "Crash Cart", "kind": "active", "effect": "heal", "tier": 3, "requires": ["survival_medtech_6"], "energy": 16, "cooldown": 10, "range": 0, "damage": 0, "icon": "solar_burst", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Emergency heal and clear Daze."},
	"survival_medtech_8": {"id": "survival_medtech_8", "tree": "survival_medtech", "name": "Pain Tolerance", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["survival_medtech_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Pain penalizes Max Health less."},
	"survival_medtech_9": {"id": "survival_medtech_9", "tree": "survival_medtech", "name": "Second Wind", "kind": "active", "effect": "heal", "tier": 3, "requires": ["survival_medtech_6"], "energy": 12, "cooldown": 12, "range": 0, "damage": 0, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Restore Health and Energy."},
	"athletics_1": {"id": "athletics_1", "tree": "athletics", "name": "Dash", "kind": "active", "effect": "buff", "tier": 1, "requires": [], "energy": 6, "cooldown": 4, "range": 0, "damage": 0, "icon": "chain_lightning", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "For 2 turns, moving costs no extra turn from leg injury."},
	"athletics_2": {"id": "athletics_2", "tree": "athletics", "name": "Conditioning", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["athletics_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+8 Max Energy."},
	"athletics_3": {"id": "athletics_3", "tree": "athletics", "name": "Sprint", "kind": "active", "effect": "buff", "tier": 1, "requires": ["athletics_1"], "energy": 8, "cooldown": 6, "range": 0, "damage": 0, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "For 3 turns, +4% Dodge."},
	"athletics_4": {"id": "athletics_4", "tree": "athletics", "name": "Footwork", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["athletics_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+3% Dodge Chance."},
	"athletics_5": {"id": "athletics_5", "tree": "athletics", "name": "Leap", "kind": "active", "effect": "buff", "tier": 2, "requires": ["athletics_3"], "energy": 10, "cooldown": 7, "range": 0, "damage": 0, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Shake off Immobilization and gain Dodge."},
	"athletics_6": {"id": "athletics_6", "tree": "athletics", "name": "Endurance", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["athletics_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4% Energy Restoration."},
	"athletics_7": {"id": "athletics_7", "tree": "athletics", "name": "Adrenaline", "kind": "active", "effect": "buff", "tier": 3, "requires": ["athletics_6"], "energy": 12, "cooldown": 9, "range": 0, "damage": 0, "icon": "solar_burst", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Restore Energy and gain Weapon Damage."},
	"athletics_8": {"id": "athletics_8", "tree": "athletics", "name": "Peak Form", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["athletics_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+6 Max Health and +6 Max Energy."},
	"athletics_9": {"id": "athletics_9", "tree": "athletics", "name": "Unstoppable", "kind": "active", "effect": "buff", "tier": 3, "requires": ["athletics_6"], "energy": 14, "cooldown": 12, "range": 0, "damage": 0, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Clear Daze and gain Move Resistance."},
	"stealth_recon_1": {"id": "stealth_recon_1", "tree": "stealth_recon", "name": "Shadow Cloak", "kind": "active", "effect": "cloak", "tier": 1, "requires": [], "energy": 9, "cooldown": 7, "range": 0, "damage": 0, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Drop awareness. The next strike is an ambush."},
	"stealth_recon_2": {"id": "stealth_recon_2", "tree": "stealth_recon", "name": "Soft Step", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["stealth_recon_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+6% Dodge while cloaked is not required. +3% Dodge."},
	"stealth_recon_3": {"id": "stealth_recon_3", "tree": "stealth_recon", "name": "Mark Target", "kind": "active", "effect": "buff", "tier": 1, "requires": ["stealth_recon_1"], "energy": 6, "cooldown": 4, "range": 6, "damage": 0, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Mark a foe. Your next hit gains Accuracy."},
	"stealth_recon_4": {"id": "stealth_recon_4", "tree": "stealth_recon", "name": "Scout", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["stealth_recon_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+1 Vision."},
	"stealth_recon_5": {"id": "stealth_recon_5", "tree": "stealth_recon", "name": "Ambush", "kind": "active", "effect": "strike", "tier": 2, "requires": ["stealth_recon_3"], "energy": 10, "cooldown": 5, "range": 1, "damage": 14, "icon": "shadow_cloak", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A cloaked strike. Stronger from Shadow Cloak."},
	"stealth_recon_6": {"id": "stealth_recon_6", "tree": "stealth_recon", "name": "Low Profile", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["stealth_recon_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4% Dodge Chance."},
	"stealth_recon_7": {"id": "stealth_recon_7", "tree": "stealth_recon", "name": "Vanish", "kind": "active", "effect": "cloak", "tier": 3, "requires": ["stealth_recon_6"], "energy": 12, "cooldown": 9, "range": 0, "damage": 0, "icon": "solar_burst", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Cloak again and drop Daze."},
	"stealth_recon_8": {"id": "stealth_recon_8", "tree": "stealth_recon", "name": "Recon Net", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["stealth_recon_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+5% Accuracy."},
	"stealth_recon_9": {"id": "stealth_recon_9", "tree": "stealth_recon", "name": "Ghost Walk", "kind": "active", "effect": "cloak", "tier": 3, "requires": ["stealth_recon_6"], "energy": 14, "cooldown": 11, "range": 0, "damage": 0, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A long cloak and a burst of Dodge."},
	"cyber_engineering_1": {"id": "cyber_engineering_1", "tree": "cyber_engineering", "name": "Flame Jet", "kind": "active", "effect": "cone", "tier": 1, "requires": [], "energy": 11, "cooldown": 4, "range": 3, "damage": 11, "icon": "flame_jet", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A cone of fire."},
	"cyber_engineering_2": {"id": "cyber_engineering_2", "tree": "cyber_engineering", "name": "Jury Rig", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["cyber_engineering_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4% Energy Restoration."},
	"cyber_engineering_3": {"id": "cyber_engineering_3", "tree": "cyber_engineering", "name": "Acid Cloud", "kind": "active", "effect": "cloud", "tier": 1, "requires": ["cyber_engineering_1"], "energy": 12, "cooldown": 5, "range": 4, "damage": 8, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A lingering corrosive cloud."},
	"cyber_engineering_4": {"id": "cyber_engineering_4", "tree": "cyber_engineering", "name": "Coil Tune", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["cyber_engineering_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Ability Energy costs are 5% lower."},
	"cyber_engineering_5": {"id": "cyber_engineering_5", "tree": "cyber_engineering", "name": "Auto-Turret", "kind": "active", "effect": "turret", "tier": 2, "requires": ["cyber_engineering_3"], "energy": 15, "cooldown": 8, "range": 3, "damage": 0, "icon": "auto_turret", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "Deploy a turret that fires each turn."},
	"cyber_engineering_6": {"id": "cyber_engineering_6", "tree": "cyber_engineering", "name": "Hardened Bus", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["cyber_engineering_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+4 Protection."},
	"cyber_engineering_7": {"id": "cyber_engineering_7", "tree": "cyber_engineering", "name": "Overclock", "kind": "active", "effect": "buff", "tier": 3, "requires": ["cyber_engineering_6"], "energy": 12, "cooldown": 8, "range": 0, "damage": 0, "icon": "solar_burst", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "For 4 turns, cooldowns tick twice as fast."},
	"cyber_engineering_8": {"id": "cyber_engineering_8", "tree": "cyber_engineering", "name": "Field Splice", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["cyber_engineering_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "+6 Max Energy."},
	"cyber_engineering_9": {"id": "cyber_engineering_9", "tree": "cyber_engineering", "name": "Reactor Pulse", "kind": "active", "effect": "ring", "tier": 3, "requires": ["cyber_engineering_6"], "energy": 16, "cooldown": 10, "range": 2, "damage": 13, "icon": "acid_cloud", "tint": Color(1,1,1,1), "magic": false, "weapon": "", "desc": "A shock pulse around the engineer."},
	"electromancy_1": {"id": "electromancy_1", "tree": "electromancy", "name": "Jolt", "kind": "active", "effect": "bolt", "tier": 1, "requires": [], "energy": 8, "cooldown": 2, "range": 7, "damage": 7, "icon": "arc_beam", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "A bolt of shock. Needs a wand or arc staff."},
	"electromancy_2": {"id": "electromancy_2", "tree": "electromancy", "name": "Static Skin", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["electromancy_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(0.65, 0.9, 1.0, 1), "magic": false, "weapon": "wand", "desc": "+4% Shock Resistance and +4 Electromantic Power."},
	"electromancy_3": {"id": "electromancy_3", "tree": "electromancy", "name": "Impulse", "kind": "active", "effect": "ring", "tier": 1, "requires": ["electromancy_1"], "energy": 12, "cooldown": 6, "range": 1, "damage": 10, "icon": "flame_jet", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Shock all adjacent tiles."},
	"electromancy_4": {"id": "electromancy_4", "tree": "electromancy", "name": "Residual Charge", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["electromancy_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(0.65, 0.9, 1.0, 1), "magic": false, "weapon": "wand", "desc": "After a spell, the next strike deals +2 Shock."},
	"electromancy_5": {"id": "electromancy_5", "tree": "electromancy", "name": "Arc Beam", "kind": "active", "effect": "beam", "tier": 2, "requires": ["electromancy_3"], "energy": 12, "cooldown": 3, "range": 6, "damage": 11, "icon": "arc_beam", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "A focused beam along line of sight."},
	"electromancy_6": {"id": "electromancy_6", "tree": "electromancy", "name": "Chain Lightning", "kind": "active", "effect": "chain", "tier": 2, "requires": ["electromancy_3"], "energy": 16, "cooldown": 6, "range": 5, "damage": 12, "icon": "chain_lightning", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Lightning leaps between nearby foes."},
	"electromancy_7": {"id": "electromancy_7", "tree": "electromancy", "name": "Short Circuit", "kind": "active", "effect": "ring", "tier": 3, "requires": ["electromancy_6"], "energy": 18, "cooldown": 9, "range": 3, "damage": 13, "icon": "arc_wand", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Shock every foe within 3 tiles."},
	"electromancy_8": {"id": "electromancy_8", "tree": "electromancy", "name": "Unlimited Power", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["electromancy_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(0.65, 0.9, 1.0, 1), "magic": false, "weapon": "wand", "desc": "+8% Magic Power."},
	"electromancy_9": {"id": "electromancy_9", "tree": "electromancy", "name": "Tempest", "kind": "active", "effect": "chain", "tier": 3, "requires": ["electromancy_6"], "energy": 22, "cooldown": 12, "range": 5, "damage": 16, "icon": "acid_cloud", "tint": Color(0.65, 0.9, 1.0, 1), "magic": true, "weapon": "wand", "desc": "A storm that jumps between foes."},
	"void_arts_1": {"id": "void_arts_1", "tree": "void_arts", "name": "Dark Bolt", "kind": "active", "effect": "bolt", "tier": 1, "requires": [], "energy": 8, "cooldown": 2, "range": 6, "damage": 8, "icon": "void_vortex", "tint": Color(0.72, 0.55, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Grelok's bolt of unholy force."},
	"void_arts_2": {"id": "void_arts_2", "tree": "void_arts", "name": "Umbral Focus", "kind": "passive", "effect": "passive", "tier": 1, "requires": ["void_arts_1"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "arc_beam", "tint": Color(0.72, 0.55, 1.0, 1), "magic": false, "weapon": "wand", "desc": "+6% Magic Power for Void Arts."},
	"void_arts_3": {"id": "void_arts_3", "tree": "void_arts", "name": "Void Vortex", "kind": "active", "effect": "vortex", "tier": 1, "requires": ["void_arts_1"], "energy": 14, "cooldown": 6, "range": 4, "damage": 10, "icon": "void_vortex", "tint": Color(0.72, 0.55, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Pull nearby foes toward a collapsing well."},
	"void_arts_4": {"id": "void_arts_4", "tree": "void_arts", "name": "Hunger", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["void_arts_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "frost_spikes", "tint": Color(0.72, 0.55, 1.0, 1), "magic": false, "weapon": "wand", "desc": "Void hits restore a little Energy."},
	"void_arts_5": {"id": "void_arts_5", "tree": "void_arts", "name": "Shadow Cloak", "kind": "active", "effect": "cloak", "tier": 2, "requires": ["void_arts_3"], "energy": 10, "cooldown": 7, "range": 0, "damage": 0, "icon": "shadow_cloak", "tint": Color(0.72, 0.55, 1.0, 1), "magic": true, "weapon": "wand", "desc": "Wrap the caster in void shadow."},
	"void_arts_6": {"id": "void_arts_6", "tree": "void_arts", "name": "Wither", "kind": "passive", "effect": "passive", "tier": 2, "requires": ["void_arts_3"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "energy_shield", "tint": Color(0.72, 0.55, 1.0, 1), "magic": false, "weapon": "wand", "desc": "Void hits can apply Pain."},
	"void_arts_7": {"id": "void_arts_7", "tree": "void_arts", "name": "Night Well", "kind": "active", "effect": "cloud", "tier": 3, "requires": ["void_arts_6"], "energy": 16, "cooldown": 8, "range": 4, "damage": 11, "icon": "void_vortex", "tint": Color(0.72, 0.55, 1.0, 1), "magic": true, "weapon": "wand", "desc": "A lingering unholy cloud."},
	"void_arts_8": {"id": "void_arts_8", "tree": "void_arts", "name": "Abyss Mind", "kind": "passive", "effect": "passive", "tier": 3, "requires": ["void_arts_6"], "energy": 0, "cooldown": 0, "range": 0, "damage": 0, "icon": "void_vortex", "tint": Color(0.72, 0.55, 1.0, 1), "magic": false, "weapon": "wand", "desc": "−4% Backfire Chance."},
	"void_arts_9": {"id": "void_arts_9", "tree": "void_arts", "name": "Grelok's Grasp", "kind": "active", "effect": "vortex", "tier": 3, "requires": ["void_arts_6"], "energy": 20, "cooldown": 11, "range": 4, "damage": 15, "icon": "void_vortex", "tint": Color(0.72, 0.55, 1.0, 1), "magic": true, "weapon": "wand", "desc": "A stronger vortex that also damages."},
}

const ORIGINS := {
	"electromancer": {"name": "Electromancer", "sprite": "player_electromancer", "attributes": {"strength": 10, "agility": 10, "perception": 11, "vitality": 10, "willpower": 12}, "trees": ["electromancy", "athletics"], "abilities": ["electromancy_1", "athletics_1"], "kit": ["arc_wand", "tattered_tunic", "mana_cell", "med_stim", "bandage", "splint"], "blurb": "A coil-trained caster. Electromancy and Athletics are already open. Heavy armor still chokes Energy Restoration."},
	"marksman": {"name": "Marksman", "sprite": "player_marksman", "attributes": {"strength": 10, "agility": 11, "perception": 12, "vitality": 10, "willpower": 10}, "trees": ["pistols", "rifles"], "abilities": ["pistols_1", "rifles_1"], "kit": ["revolver_pistol", "scoped_rifle", "quilted_vest", "med_stim", "bandage"], "blurb": "A frontier shooter. Pistols and Rifles are open. Perception is the high attribute."},
	"engineer": {"name": "Engineer", "sprite": "player_engineer", "attributes": {"strength": 10, "agility": 10, "perception": 11, "vitality": 11, "willpower": 11}, "trees": ["cyber_engineering", "maces"], "abilities": ["cyber_engineering_1", "maces_1"], "kit": ["wrench_hammer", "field_repair_kit", "quilted_vest", "med_stim", "bandage"], "blurb": "A hangar tech. Cyber-Engineering and Maces are open."},
	"stealth_scout": {"name": "Stealth Scout", "sprite": "player_stealth", "attributes": {"strength": 10, "agility": 12, "perception": 11, "vitality": 10, "willpower": 10}, "trees": ["daggers", "stealth_recon"], "abilities": ["daggers_1", "stealth_recon_1"], "kit": ["curved_dagger", "tattered_tunic", "med_stim", "bandage", "painkillers"], "blurb": "A canyon scout. Daggers and Stealth are open. Agility is the high attribute."},
	"imperial_knight": {"name": "Imperial Knight", "sprite": "imperial_knight", "attributes": {"strength": 12, "agility": 10, "perception": 10, "vitality": 11, "willpower": 10}, "trees": ["arc_blades", "shields"], "abilities": ["arc_blades_1", "shields_1"], "kit": ["serrated_blade", "riveted_buckler", "scrap_plate", "slatted_helmet", "med_stim", "bandage"], "blurb": "A heavy line fighter. Arc-Blades and Shields are open. Plate slows Energy Restoration."},
}

const ORIGIN_ORDER: Array[String] = ["electromancer", "marksman", "engineer", "stealth_scout", "imperial_knight"]


func xp_to_next(level: int) -> int:
	return maxi(1, level) * 250


func thresholds(value: int) -> int:
	var n := 0
	for gate in [15, 20, 25, 30]:
		if value >= gate:
			n += 1
	return n


func ability(id: String) -> Dictionary:
	return ABILITIES.get(id, {})


func tree(id: String) -> Dictionary:
	return TREES.get(id, {})


func origin(id: String) -> Dictionary:
	return ORIGINS.get(id, ORIGINS["imperial_knight"])


func tree_abilities(tree_id: String) -> Array[String]:
	var out: Array[String] = []
	for i in range(1, 10):
		var id := "%s_%d" % [tree_id, i]
		if ABILITIES.has(id):
			out.append(id)
	return out


func slate_id(tree_id: String) -> String:
	return "slate_%s" % tree_id


func footprint(item_id: String) -> Vector2i:
	var data: Dictionary = GameData.item(item_id)
	if data.has("grid"):
		var g: Array = data["grid"]
		return Vector2i(int(g[0]), int(g[1]))
	var slot := str(data.get("slot", ""))
	var weapon := str(data.get("weapon_class", ""))
	if slot == "consumable" or slot == "material" or slot == "slate":
		return Vector2i(1, 1)
	if weapon in ["rifle", "polearm", "heavy"]:
		return Vector2i(2, 3)
	if weapon in ["sword", "axe", "mace", "crossbow", "wand"]:
		return Vector2i(1, 3)
	if weapon in ["pistol", "dagger"]:
		return Vector2i(1, 2)
	if str(data.get("equip", "")) == "chest":
		return Vector2i(2, 2)
	if str(data.get("equip", "")) in ["head", "hands", "boots", "off_hand", "backpack", "belt"]:
		return Vector2i(2, 2)
	if str(data.get("equip", "")) in ["ring1", "ring2", "amulet"]:
		return Vector2i(1, 1)
	return Vector2i(1, 1)


func weapon_tree_for(weapon_class: String) -> String:
	match weapon_class:
		"sword", "blade":
			return "arc_blades"
		"axe":
			return "axes"
		"mace":
			return "maces"
		"polearm":
			return "polearms"
		"dagger":
			return "daggers"
		"pistol":
			return "pistols"
		"rifle":
			return "rifles"
		"crossbow":
			return "crossbows"
		"heavy", "blaster":
			return "heavy_weapons"
		"shield":
			return "shields"
		_:
			return ""


func derived(attrs: Dictionary, gear: Dictionary) -> Dictionary:
	var strength := int(attrs.get("strength", 10))
	var agility := int(attrs.get("agility", 10))
	var perception := int(attrs.get("perception", 10))
	var vitality := int(attrs.get("vitality", 10))
	var willpower := int(attrs.get("willpower", 10))
	var st := thresholds(strength)
	var ag := thresholds(agility)
	var pe := thresholds(perception)
	var vi := thresholds(vitality)
	var wi := thresholds(willpower)
	var protection := float(gear.get("protection", 0.0))
	var shield_block := float(gear.get("shield_block", 0.0))
	var shield_power := float(gear.get("shield_power", 0.0))
	var has_shield := bool(gear.get("has_shield", false))
	var armor_weight := str(gear.get("armor_weight", "light"))
	var magic_bonus := float(gear.get("magic_power", 0.0))
	var health_bonus := float(gear.get("max_health", 0.0))
	var energy_bonus := float(gear.get("max_energy", 0.0))
	var weapon_acc := float(gear.get("weapon_accuracy", 0.0))
	var passives: Dictionary = gear.get("passives", {})
	var max_health := 100.0 + 15.0 * float(vi) + health_bonus + float(passives.get("max_health", 0.0))
	var max_energy := 60.0 + 4.0 * float(vitality) + energy_bonus + float(passives.get("max_energy", 0.0))
	var energy_restoration := 100.0 + 2.0 * float(vitality) + float(passives.get("energy_restoration", 0.0))
	match armor_weight:
		"heavy":
			energy_restoration *= 0.25
		"medium":
			energy_restoration *= 0.65
	var weapon_damage := minf(200.0, 100.0 + 1.5 * float(strength) + float(passives.get("weapon_damage", 0.0)))
	var accuracy := minf(150.0, 70.0 + 1.5 * float(perception) + weapon_acc + float(passives.get("accuracy", 0.0)))
	var crit := 3.0 + 5.0 * float(pe) + float(passives.get("crit", 0.0))
	var dodge := 2.0 + 5.0 * float(ag) + float(passives.get("dodge", 0.0))
	var fumble := maxf(0.0, 8.0 - 1.5 * float(agility) + float(passives.get("fumble", 0.0)))
	var block := 0.0
	var block_power := float(strength) + float(passives.get("block_power", 0.0))
	if has_shield:
		block = shield_block + 1.5 * float(strength) + float(passives.get("block", 0.0))
		block_power += shield_power
		protection += float(passives.get("shield_protection", 0.0))
	var armor_pen := 1.5 * float(perception) + float(passives.get("armor_pen", 0.0))
	var magic_power := minf(350.0, 100.0 + 7.5 * float(wi) + magic_bonus + float(passives.get("magic_power", 0.0)))
	var cooldown_duration := maxf(25.0, 100.0 - 1.5 * float(willpower))
	var energy_cost := maxf(25.0, 100.0 - 1.5 * float(willpower) - float(passives.get("energy_cost", 0.0)))
	var backfire := maxf(0.0, 5.0 - 1.5 * float(agility) + float(gear.get("other_school_spells", 0.0)) - float(passives.get("backfire", 0.0)))
	var vision := mini(15, 9 + pe + int(passives.get("vision", 0)))
	var crit_efficiency := 100.0 + 10.0 * float(st)
	var bodypart_damage := 100.0 + 7.5 * float(st)
	var armor_damage := 100.0 + 15.0 * float(st)
	var counter := 1.5 * float(agility)
	var move_resist := minf(80.0, 7.5 * float(ag))
	var control_resist := minf(80.0, 7.5 * float(vi))
	var block_recovery := 15.0 + 5.0 * float(vi)
	var miracle := 2.0 + 5.0 * float(pe)
	return {
		"max_health": max_health,
		"max_energy": max_energy,
		"energy_restoration": energy_restoration,
		"health_restoration": 100.0,
		"weapon_damage": weapon_damage,
		"accuracy": accuracy,
		"crit_chance": crit,
		"crit_efficiency": crit_efficiency,
		"dodge": dodge,
		"fumble": fumble,
		"block_chance": block,
		"block_power": block_power,
		"block_recovery": block_recovery,
		"protection": protection,
		"armor_pen": armor_pen,
		"magic_power": magic_power,
		"electromantic_power": float(passives.get("electromantic", 0.0)),
		"cooldown_duration": cooldown_duration,
		"energy_cost": energy_cost,
		"backfire": backfire,
		"vision": vision,
		"bodypart_damage": bodypart_damage,
		"armor_damage": armor_damage,
		"counter": counter,
		"move_resistance": move_resist,
		"control_resistance": control_resist,
		"miracle": miracle,
		"healing_efficiency": 100.0 + float(passives.get("healing", 0.0)),
	}


func passive_bonuses(learned: Array) -> Dictionary:
	var out := {
		"max_health": 0.0, "max_energy": 0.0, "energy_restoration": 0.0, "weapon_damage": 0.0,
		"accuracy": 0.0, "crit": 0.0, "dodge": 0.0, "fumble": 0.0, "block": 0.0, "block_power": 0.0,
		"shield_protection": 0.0, "armor_pen": 0.0, "magic_power": 0.0, "energy_cost": 0.0,
		"backfire": 0.0, "vision": 0.0, "electromantic": 0.0, "healing": 0.0,
	}
	for id in learned:
		var data: Dictionary = ability(str(id))
		if str(data.get("kind", "")) != "passive":
			continue
		var name := str(data.get("name", ""))
		match name:
			"Guard Stance":
				out["block"] += 6.0
			"Tempered Edge", "Reaver", "Crushing Force", "Halberd Drill", "Rifle Drill", "Windlass", "Braced Mount", "Veteran":
				out["weapon_damage"] += 8.0 if name != "Veteran" else 5.0
			"Duelist Footwork", "Footwork", "Low Profile":
				out["dodge"] += 4.0 if name != "Low Profile" else 4.0
			"Blade Mastery", "Twin Tempo", "Gunslinger", "Marksman Breath", "Gun Crew", "Opportunist":
				out["crit"] += 5.0
			"Haft Grip", "Weighted Head":
				out["armor_pen"] += 0.0
			"Light Grip", "Steady Hand", "Recoil Drill":
				out["fumble"] -= 2.0
			"Sidearm Drill", "Braced Stock", "Crank", "Pike Discipline", "Read the Line", "Recon Net":
				out["accuracy"] += 5.0
			"Long Glass":
				out["accuracy"] += 2.0
			"Shield Rim":
				out["block"] += 8.0
			"Boss Grip", "Brace":
				out["block_power"] += 4.0
			"Deflect":
				out["dodge"] += 4.0
			"Tower Drill", "Hardened Bus":
				out["shield_protection"] += 4.0
			"Hold Ground":
				out["dodge"] += 1.0
			"Field Dressing":
				out["healing"] += 8.0
			"Hardy":
				out["max_health"] += 10.0
			"Conditioning", "Field Splice":
				out["max_energy"] += 8.0 if name == "Conditioning" else 6.0
			"Endurance", "Jury Rig":
				out["energy_restoration"] += 4.0
			"Peak Form":
				out["max_health"] += 6.0
				out["max_energy"] += 6.0
			"Soft Step":
				out["dodge"] += 3.0
			"Scout":
				out["vision"] += 1.0
			"Coil Tune":
				out["energy_cost"] += 5.0
			"Static Skin":
				out["electromantic"] += 4.0
			"Unlimited Power", "Umbral Focus":
				out["magic_power"] += 8.0 if name == "Unlimited Power" else 6.0
			"Abyss Mind":
				out["backfire"] += 4.0
			"Find Gap", "Bodkin":
				out["armor_pen"] += 6.0
			"Heavy Bit", "Bone Breaker":
				out["weapon_damage"] += 4.0
	return out
