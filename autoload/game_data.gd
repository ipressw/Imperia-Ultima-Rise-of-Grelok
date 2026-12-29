extends Node

const GODOT_PIN := "4.3.stable"
const LEVEL_CAP := 30
const TILE := 64
const VISION := 9
const HUMANOID_HEIGHT := 88.0
const BRUTE_HEIGHT := 96.0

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

const BODY_PARTS: Array[String] = [
	"head", "torso", "left_arm", "right_arm", "left_leg", "right_leg",
]

const TILES := {
	"station_deck": "res://assets/environments/station/floors/station_deck_tile_0.png",
	"station_wall": "res://assets/environments/station/walls/station_wall_top.png",
	"interior_floor": "res://assets/tiles/interior_floor_tile_0.png",
	"arid_frontier": "res://assets/tiles/arid_frontier_tile_0.png",
	"arid_rock": "res://assets/tiles/arid_wall_top.png",
	"arid_wall": "res://assets/tiles/arid_wall_top.png",
	"zuno_volcanic": "res://assets/tiles/zuno_volcanic_tile_0.png",
	"zuno_lava": "res://assets/tiles/zuno_lava_tile_0.png",
	"zuno_wall": "res://assets/tiles/zuno_wall_top.png",
}

const VFX := {
	"contact_shadow": "res://assets/sprites/vfx/contact_shadow.png",
	"electro_bolt": "res://assets/sprites/vfx/electro_bolt.png",
	"light_glow_cyan": "res://assets/sprites/vfx/light_glow_cyan.png",
	"light_glow_warm": "res://assets/sprites/vfx/light_glow_warm.png",
	"slash_arc": "res://assets/sprites/vfx/slash_arc.png",
	"wall_shadow_east": "res://assets/sprites/vfx/wall_shadow_east.png",
	"wall_shadow_south": "res://assets/sprites/vfx/wall_shadow_south.png",
}

const DECALS := {
	"station_grate": "res://assets/environments/station/decals/station_grate.png",
	"station_oil_stain": "res://assets/environments/station/decals/station_oil_stain.png",
	"station_coolant": "res://assets/environments/station/decals/station_coolant.png",
	"station_cable": "res://assets/environments/station/decals/station_cable.png",
	"station_debris": "res://assets/environments/station/decals/station_debris.png",
	"station_grime": "res://assets/environments/station/decals/station_grime.png",
	"station_scuff": "res://assets/environments/station/decals/station_scuff.png",
	"arid_cracks": "res://assets/tiles/decals/arid_cracks.png",
	"arid_bones_debris": "res://assets/tiles/decals/arid_bones_debris.png",
	"zuno_ember_crack": "res://assets/tiles/decals/zuno_ember_crack.png",
	"zuno_scorch": "res://assets/tiles/decals/zuno_scorch.png",
}

const CHAR_SPRITES := {
	"imperial_knight": "res://assets/sprites/characters/imperial_knight.png",
	"quest_commander_hale": "res://assets/sprites/characters/quest_commander_hale.png",
	"engineer_datapad": "res://assets/sprites/characters/engineer_datapad.png",
	"scrap_tinkerer": "res://assets/sprites/characters/scrap_tinkerer.png",
	"alien_mystic": "res://assets/sprites/characters/alien_mystic.png",
	"field_medic": "res://assets/sprites/characters/field_medic.png",
	"tavern_keeper": "res://assets/sprites/characters/tavern_keeper.png",
	"spacer_explorer": "res://assets/sprites/characters/spacer_explorer.png",
	"blind_scribe": "res://assets/sprites/characters/blind_scribe.png",
	"shipwright_wrench": "res://assets/sprites/characters/shipwright_wrench.png",
	"arena_rookie": "res://assets/sprites/characters/arena_rookie.png",
	"sallet_duelist": "res://assets/sprites/characters/sallet_duelist.png",
	"nightport_ace": "res://assets/sprites/characters/nightport_ace.png",
	"player_electromancer": "res://assets/sprites/characters/player_electromancer.png",
	"player_marksman": "res://assets/sprites/characters/player_marksman.png",
	"player_engineer": "res://assets/sprites/characters/player_engineer.png",
	"player_stealth": "res://assets/sprites/characters/player_stealth.png",
}

const CREATURE_SPRITES := {
	"warlord_grelok": "res://assets/sprites/creatures/warlord_grelok.png",
	"brute_raider": "res://assets/sprites/creatures/brute_raider.png",
	"brute_hexer": "res://assets/sprites/creatures/brute_hexer.png",
	"mutant_brute": "res://assets/sprites/creatures/mutant_brute.png",
	"armored_beetle": "res://assets/sprites/creatures/armored_beetle.png",
	"spiked_reptile": "res://assets/sprites/creatures/spiked_reptile.png",
	"spore_beast": "res://assets/sprites/creatures/spore_beast.png",
	"feral_hound": "res://assets/sprites/creatures/feral_hound.png",
	"arc_jellyfish": "res://assets/sprites/creatures/arc_jellyfish.png",
	"rock_crab": "res://assets/sprites/creatures/rock_crab.png",
	"welding_drone": "res://assets/sprites/creatures/welding_drone.png",
	"chitin_arachnid": "res://assets/sprites/creatures/chitin_arachnid.png",
}

const PROP_SPRITES := {
	"arc_coil_tower": "res://assets/sprites/props/arc_coil_tower_sheet.png",
	"barrel_pallet": "res://assets/sprites/props/barrel_pallet.png",
	"brass_orrery": "res://assets/sprites/props/brass_orrery.png",
	"bunk_bed": "res://assets/sprites/props/bunk_bed.png",
	"control_console": "res://assets/sprites/props/control_console.png",
	"crystal_cryotank": "res://assets/sprites/props/crystal_cryotank.png",
	"forge_brazier": "res://assets/sprites/props/forge_brazier_sheet.png",
	"fuel_crate": "res://assets/sprites/props/fuel_crate.png",
	"gothic_shrine": "res://assets/sprites/props/gothic_shrine.png",
	"holo_pedestal": "res://assets/sprites/props/holo_pedestal.png",
	"imperial_banner": "res://assets/sprites/props/imperial_banner.png",
	"industrial_tank": "res://assets/sprites/props/industrial_tank.png",
	"iron_crate": "res://assets/sprites/props/iron_crate.png",
	"locked_footlocker": "res://assets/sprites/props/locked_footlocker.png",
	"market_stall": "res://assets/sprites/props/market_stall.png",
	"mechanic_workbench": "res://assets/sprites/props/mechanic_workbench.png",
	"medbay_cryopod": "res://assets/sprites/props/medbay_cryopod.png",
	"potion_shelf": "res://assets/sprites/props/potion_shelf.png",
	"sandbag_barricade": "res://assets/sprites/props/sandbag_barricade.png",
	"signpost": "res://assets/sprites/props/signpost.png",
	"steam_grate": "res://assets/sprites/props/steam_grate.png",
	"street_lantern": "res://assets/sprites/props/street_lantern.png",
	"tavern_table": "res://assets/sprites/props/tavern_table.png",
	"vault_door": "res://assets/sprites/props/vault_door.png",
	"station_bulkhead_door": "res://assets/environments/station/props/station_bulkhead_door_sheet.png",
	"station_sparking_conduit": "res://assets/environments/station/lights/station_sparking_conduit_sheet.png",
	"station_wall_sconce": "res://assets/environments/station/lights/station_wall_sconce_sheet.png",
	"kiosk_crimson": "res://assets/environments/station/props/kiosk_crimson.png",
	"kiosk_cyan": "res://assets/environments/station/props/kiosk_cyan.png",
	"kiosk_amber": "res://assets/environments/station/props/kiosk_amber.png",
	"kiosk_green": "res://assets/environments/station/props/kiosk_green.png",
	"crate_stack": "res://assets/environments/station/props/crate_stack.png",
	"cargo_loader": "res://assets/environments/station/props/cargo_loader.png",
	"sodium_lamp": "res://assets/environments/station/lights/sodium_lamp.png",
	"holo_sign": "res://assets/environments/station/lights/holo_sign.png",
	"bulkhead_gate": "res://assets/environments/station/walls/bulkhead_gate.png",
	"imperial_statue": "res://assets/environments/station/props/imperial_statue.png",
	"docked_shuttle": "res://assets/environments/station/props/docked_shuttle.png",
	"dock_gantry": "res://assets/environments/station/props/dock_gantry.png",
	"docking_clamp": "res://assets/environments/station/props/docking_clamp.png",
	"atmosphere_scrubber": "res://assets/environments/station/props/atmosphere_scrubber.png",
	"air_vent": "res://assets/environments/station/props/air_vent.png",
	"coolant_pipes": "res://assets/environments/station/props/coolant_pipes.png",
	"ceiling_girder": "res://assets/environments/station/props/ceiling_girder.png",
	"ceiling_pipes": "res://assets/environments/station/props/ceiling_pipes.png",
	"ceiling_catwalk": "res://assets/environments/station/props/ceiling_catwalk.png",
	"ceiling_light_strip": "res://assets/environments/station/props/ceiling_light_strip.png",
	"hangar_crane": "res://assets/environments/station/props/hangar_crane.png",
	"hull_viewport": "res://assets/environments/station/props/hull_viewport.png",
	"hangar_blast_door": "res://assets/environments/station/props/hangar_blast_door.png",
	"arid_blast_gate": "res://assets/sprites/props/arid_blast_gate_sheet.png",
	"arid_energy_core_node": "res://assets/sprites/props/arid_energy_core_node_sheet.png",
	"arid_energy_core_node_depleted": "res://assets/sprites/props/arid_energy_core_node_depleted.png",
	"arid_raided_cargo_spill": "res://assets/sprites/props/arid_raided_cargo_spill.png",
	"arid_windbreak_tent": "res://assets/sprites/props/arid_windbreak_tent_sheet.png",
	"arid_dust_devil": "res://assets/sprites/vfx/arid_dust_devil_sheet.png",
	"zuno_obsidian_altar": "res://assets/sprites/props/zuno_obsidian_altar_sheet.png",
	"zuno_lava_bridge": "res://assets/sprites/props/zuno_lava_bridge_sheet.png",
	"zuno_ash_fumarole": "res://assets/sprites/props/zuno_ash_fumarole_sheet.png",
	"zuno_citadel_gate": "res://assets/sprites/props/zuno_citadel_gate_sheet.png",
	"zuno_obsidian_pillar": "res://assets/sprites/props/zuno_obsidian_pillar_sheet.png",
}

const SPRITEFRAMES := {
	"imperial_knight": "res://assets/spriteframes/imperial_knight.tres",
	"quest_commander_hale": "res://assets/spriteframes/quest_commander_hale.tres",
	"warlord_grelok": "res://assets/spriteframes/warlord_grelok.tres",
	"brute_raider": "res://assets/spriteframes/brute_raider.tres",
	"brute_hexer": "res://assets/spriteframes/brute_hexer.tres",
	"mutant_brute": "res://assets/spriteframes/mutant_brute.tres",
	"street_lantern": "res://assets/spriteframes/street_lantern.tres",
	"station_bulkhead_door": "res://assets/spriteframes/station_bulkhead_door.tres",
	"station_sparking_conduit": "res://assets/spriteframes/station_sparking_conduit.tres",
	"station_wall_sconce": "res://assets/spriteframes/station_wall_sconce.tres",
	"arid_blast_gate": "res://assets/spriteframes/arid_blast_gate.tres",
	"arid_energy_core_node": "res://assets/spriteframes/arid_energy_core_node.tres",
	"arid_windbreak_tent": "res://assets/spriteframes/arid_windbreak_tent.tres",
	"arid_dust_devil": "res://assets/spriteframes/arid_dust_devil.tres",
	"zuno_obsidian_altar": "res://assets/spriteframes/zuno_obsidian_altar.tres",
	"zuno_lava_bridge": "res://assets/spriteframes/zuno_lava_bridge.tres",
	"zuno_ash_fumarole": "res://assets/spriteframes/zuno_ash_fumarole.tres",
	"arena_rookie": "res://assets/spriteframes/arena_rookie.tres",
	"sallet_duelist": "res://assets/spriteframes/sallet_duelist.tres",
	"nightport_ace": "res://assets/spriteframes/nightport_ace.tres",
	"forge_brazier": "res://assets/spriteframes/forge_brazier.tres",
	"arc_coil_tower": "res://assets/spriteframes/arc_coil_tower.tres",
	"zuno_obsidian_pillar": "res://assets/spriteframes/zuno_obsidian_pillar.tres",
	"zuno_citadel_gate": "res://assets/spriteframes/zuno_citadel_gate.tres",
	"tactical_tile_cursors": "res://assets/spriteframes/tactical_tile_cursors.tres",
	"status_effect_icons": "res://assets/spriteframes/status_effect_icons.tres",
	"player_electromancer": "res://assets/spriteframes/player_electromancer.tres",
	"player_marksman": "res://assets/spriteframes/player_marksman.tres",
	"player_engineer": "res://assets/spriteframes/player_engineer.tres",
	"player_stealth": "res://assets/spriteframes/player_stealth.tres",
}

const ITEM_ICONS := {
	"bandage": "res://assets/icons/items/bandage.png",
	"splint": "res://assets/icons/items/splint.png",
	"med_stim": "res://assets/icons/items/med_stim.png",
	"painkillers": "res://assets/icons/items/painkillers.png",
	"trauma_kit": "res://assets/icons/items/trauma_kit.png",
	"mana_cell": "res://assets/icons/items/mana_cell.png",
	"cobalt_arc_staff": "res://assets/icons/weapons/cobalt_arc_staff.png",
	"siegebreaker_cleaver": "res://assets/icons/weapons/siegebreaker_cleaver.png",
	"scrap_metal": "res://assets/icons/items/scrap_metal.png",
	"energy_core": "res://assets/icons/items/energy_core.png",
	"field_repair_kit": "res://assets/icons/items/field_repair_kit.png",
	"nav_slate": "res://assets/icons/items/nav_slate.png",
	"traders_ledger": "res://assets/icons/items/traders_ledger.png",
}

const SHIP_SPRITES := {
	"cargo_hauler": "res://assets/sprites/ships/cargo_hauler.png",
	"frontier_gunship": "res://assets/sprites/ships/frontier_gunship.png",
	"hover_tank": "res://assets/sprites/ships/hover_tank.png",
	"rescue_dropship": "res://assets/sprites/ships/rescue_dropship.png",
	"salvage_tug": "res://assets/sprites/ships/salvage_tug.png",
	"starfighter_interceptor": "res://assets/sprites/ships/starfighter_interceptor.png",
}

const ABILITY_ICONS := {
	"chain_lightning": "res://assets/icons/abilities/chain_lightning.png",
	"flame_jet": "res://assets/icons/abilities/flame_jet.png",
	"acid_cloud": "res://assets/icons/abilities/acid_cloud.png",
	"energy_shield": "res://assets/icons/abilities/energy_shield.png",
	"void_vortex": "res://assets/icons/abilities/void_vortex.png",
	"medkit_heal": "res://assets/icons/abilities/medkit_heal.png",
	"auto_turret": "res://assets/icons/abilities/auto_turret.png",
	"arc_beam": "res://assets/icons/abilities/arc_beam.png",
	"shockwave_ring": "res://assets/icons/abilities/shockwave_ring.png",
	"shadow_cloak": "res://assets/icons/abilities/shadow_cloak.png",
	"solar_burst": "res://assets/icons/abilities/solar_burst.png",
	"frost_spikes": "res://assets/icons/abilities/frost_spikes.png",
}

const WEAPON_ICONS := {
	"serrated_blade": "res://assets/icons/weapons/serrated_blade.png",
	"arc_baton": "res://assets/icons/weapons/arc_baton.png",
	"wrench_hammer": "res://assets/icons/weapons/wrench_hammer.png",
	"steam_cleaver": "res://assets/icons/weapons/steam_cleaver.png",
	"arc_staff": "res://assets/icons/weapons/arc_staff.png",
	"revolver_pistol": "res://assets/icons/weapons/revolver_pistol.png",
	"sawed_off_shotgun": "res://assets/icons/weapons/sawed_off_shotgun.png",
	"crossbow": "res://assets/icons/weapons/crossbow.png",
	"arc_wand": "res://assets/icons/weapons/arc_wand.png",
	"scoped_rifle": "res://assets/icons/weapons/scoped_rifle.png",
	"molten_pickaxe": "res://assets/icons/weapons/molten_pickaxe.png",
	"curved_dagger": "res://assets/icons/weapons/curved_dagger.png",
	"voltaic_halberd": "res://assets/icons/weapons/voltaic_halberd.png",
	"imperial_repeating_carbine": "res://assets/icons/weapons/imperial_repeating_carbine.png",
	"scrap_flak_cannon": "res://assets/icons/weapons/scrap_flak_cannon.png",
	"heavy_arc_hammer": "res://assets/icons/weapons/heavy_arc_hammer.png",
	"frontier_boarding_axe": "res://assets/icons/weapons/frontier_boarding_axe.png",
	"twin_coil_arc_pistol": "res://assets/icons/weapons/twin_coil_arc_pistol.png",
	"zuno_slag_greatsword": "res://assets/icons/weapons/zuno_slag_greatsword.png",
	"sallet_officers_sabre": "res://assets/icons/weapons/sallet_officers_sabre.png",
	"plasma_torch_lance": "res://assets/icons/weapons/plasma_torch_lance.png",
	"scavenger_harpoon_crossbow": "res://assets/icons/weapons/scavenger_harpoon_crossbow.png",
}

const ARMOR_ICONS := {
	"tattered_tunic": "res://assets/icons/armor/tattered_tunic.png",
	"scrap_plate": "res://assets/icons/armor/scrap_plate.png",
	"quilted_vest": "res://assets/icons/armor/quilted_vest.png",
	"scale_mail": "res://assets/icons/armor/scale_mail.png",
	"gasmask_hood": "res://assets/icons/armor/gasmask_hood.png",
	"slatted_helmet": "res://assets/icons/armor/slatted_helmet.png",
	"goggled_hat": "res://assets/icons/armor/goggled_hat.png",
	"armored_gorget": "res://assets/icons/armor/armored_gorget.png",
	"arc_gloves": "res://assets/icons/armor/arc_gloves.png",
	"combat_boots": "res://assets/icons/armor/combat_boots.png",
	"riveted_buckler": "res://assets/icons/armor/riveted_buckler.png",
	"glow_backpack": "res://assets/icons/armor/glow_backpack.png",
}

const ALL_ASSET_PATHS: Array[String] = [
	"res://assets/environments/station/floors/station_deck_tile_0.png",
	"res://assets/environments/station/walls/station_wall_top.png",
	"res://assets/tiles/interior_floor_tile.png",
	"res://assets/tiles/arid_frontier_tile.png",
	"res://assets/tiles/arid_rock_tile.png",
	"res://assets/tiles/zuno_volcanic_tile.png",
	"res://assets/tiles/zuno_lava_tile.png",
	"res://assets/sprites/characters/imperial_knight.png",
	"res://assets/sprites/characters/engineer_datapad.png",
	"res://assets/sprites/characters/scrap_tinkerer.png",
	"res://assets/sprites/characters/alien_mystic.png",
	"res://assets/sprites/characters/field_medic.png",
	"res://assets/sprites/characters/tavern_keeper.png",
	"res://assets/sprites/characters/spacer_explorer.png",
	"res://assets/sprites/characters/blind_scribe.png",
	"res://assets/sprites/characters/shipwright_wrench.png",
	"res://assets/sprites/creatures/warlord_grelok.png",
	"res://assets/sprites/creatures/brute_raider.png",
	"res://assets/sprites/creatures/brute_hexer.png",
	"res://assets/sprites/creatures/mutant_brute.png",
	"res://assets/sprites/creatures/armored_beetle.png",
	"res://assets/sprites/creatures/spiked_reptile.png",
	"res://assets/sprites/creatures/spore_beast.png",
	"res://assets/sprites/creatures/feral_hound.png",
	"res://assets/sprites/creatures/arc_jellyfish.png",
	"res://assets/sprites/creatures/rock_crab.png",
	"res://assets/sprites/creatures/welding_drone.png",
	"res://assets/sprites/creatures/chitin_arachnid.png",
	"res://assets/sprites/props/arc_coil_tower.png",
	"res://assets/sprites/props/barrel_pallet.png",
	"res://assets/sprites/props/brass_orrery.png",
	"res://assets/sprites/props/bunk_bed.png",
	"res://assets/sprites/props/control_console.png",
	"res://assets/sprites/props/crystal_cryotank.png",
	"res://assets/sprites/props/forge_brazier.png",
	"res://assets/sprites/props/fuel_crate.png",
	"res://assets/sprites/props/gothic_shrine.png",
	"res://assets/sprites/props/holo_pedestal.png",
	"res://assets/sprites/props/imperial_banner.png",
	"res://assets/sprites/props/industrial_tank.png",
	"res://assets/sprites/props/iron_crate.png",
	"res://assets/sprites/props/locked_footlocker.png",
	"res://assets/sprites/props/market_stall.png",
	"res://assets/sprites/props/mechanic_workbench.png",
	"res://assets/sprites/props/medbay_cryopod.png",
	"res://assets/sprites/props/potion_shelf.png",
	"res://assets/sprites/props/sandbag_barricade.png",
	"res://assets/sprites/props/signpost.png",
	"res://assets/sprites/props/steam_grate.png",
	"res://assets/sprites/props/street_lantern.png",
	"res://assets/sprites/props/tavern_table.png",
	"res://assets/sprites/props/vault_door.png",
	"res://assets/sprites/ships/cargo_hauler.png",
	"res://assets/sprites/ships/frontier_gunship.png",
	"res://assets/sprites/ships/hover_tank.png",
	"res://assets/sprites/ships/rescue_dropship.png",
	"res://assets/sprites/ships/salvage_tug.png",
	"res://assets/sprites/ships/starfighter_interceptor.png",
	"res://assets/icons/abilities/chain_lightning.png",
	"res://assets/icons/abilities/flame_jet.png",
	"res://assets/icons/abilities/acid_cloud.png",
	"res://assets/icons/abilities/energy_shield.png",
	"res://assets/icons/abilities/void_vortex.png",
	"res://assets/icons/abilities/medkit_heal.png",
	"res://assets/icons/abilities/auto_turret.png",
	"res://assets/icons/abilities/arc_beam.png",
	"res://assets/icons/abilities/shockwave_ring.png",
	"res://assets/icons/abilities/shadow_cloak.png",
	"res://assets/icons/abilities/solar_burst.png",
	"res://assets/icons/abilities/frost_spikes.png",
	"res://assets/icons/weapons/serrated_blade.png",
	"res://assets/icons/weapons/arc_baton.png",
	"res://assets/icons/weapons/wrench_hammer.png",
	"res://assets/icons/weapons/steam_cleaver.png",
	"res://assets/icons/weapons/arc_staff.png",
	"res://assets/icons/weapons/revolver_pistol.png",
	"res://assets/icons/weapons/sawed_off_shotgun.png",
	"res://assets/icons/weapons/crossbow.png",
	"res://assets/icons/weapons/arc_wand.png",
	"res://assets/icons/weapons/scoped_rifle.png",
	"res://assets/icons/weapons/molten_pickaxe.png",
	"res://assets/icons/weapons/curved_dagger.png",
	"res://assets/icons/armor/tattered_tunic.png",
	"res://assets/icons/armor/scrap_plate.png",
	"res://assets/icons/armor/quilted_vest.png",
	"res://assets/icons/armor/scale_mail.png",
	"res://assets/icons/armor/gasmask_hood.png",
	"res://assets/icons/armor/slatted_helmet.png",
	"res://assets/icons/armor/goggled_hat.png",
	"res://assets/icons/armor/armored_gorget.png",
	"res://assets/icons/armor/arc_gloves.png",
	"res://assets/icons/armor/combat_boots.png",
	"res://assets/icons/armor/riveted_buckler.png",
	"res://assets/icons/armor/glow_backpack.png",
]

const ITEMS := {
	"serrated_blade": {
		"name": "Serrated Blade", "slot": "weapon", "equip": "main_hand", "weapon_class": "sword",
		"damage": 11, "defense": 0, "weight": "light", "price": 40, "range": 1, "icon": "serrated_blade",
		"desc": "A toothed frontier blade. Honest steel for close work.",
	},
	"arc_baton": {
		"name": "Arc Baton", "slot": "weapon", "equip": "main_hand", "weapon_class": "sword",
		"damage": 12, "defense": 0, "weight": "light", "price": 55, "range": 1, "icon": "arc_baton",
		"desc": "Station warden baton that snaps with cobalt current.",
	},
	"wrench_hammer": {
		"name": "Wrench Hammer", "slot": "weapon", "equip": "main_hand", "weapon_class": "mace",
		"damage": 13, "defense": 0, "weight": "medium", "price": 48, "range": 1, "icon": "wrench_hammer",
		"desc": "Hangar tool turned weapon. Heavy, blunt, reliable.",
	},
	"steam_cleaver": {
		"name": "Steam Cleaver", "slot": "weapon", "equip": "main_hand", "weapon_class": "sword",
		"damage": 16, "defense": 0, "weight": "medium", "price": 180, "range": 1, "icon": "steam_cleaver",
		"desc": "Pressurized cleaver that vents scalding steam on impact.",
	},
	"arc_staff": {
		"name": "Arc Staff", "slot": "weapon", "equip": "main_hand", "weapon_class": "wand",
		"damage": 15, "defense": 0, "weight": "light", "price": 210, "range": 2, "icon": "arc_staff",
		"desc": "Two-handed staff. Electromancy channels cleanly through the coil.",
	},
	"revolver_pistol": {
		"name": "Revolver Pistol", "slot": "weapon", "equip": "main_hand", "weapon_class": "pistol",
		"damage": 12, "defense": 0, "weight": "light", "price": 50, "range": 5, "icon": "revolver_pistol",
		"desc": "Six-shot sidearm. Loud, simple, still lethal.",
	},
	"sawed_off_shotgun": {
		"name": "Sawed-Off Shotgun", "slot": "weapon", "equip": "main_hand", "weapon_class": "heavy",
		"damage": 18, "defense": 0, "weight": "medium", "price": 190, "range": 3, "icon": "sawed_off_shotgun",
		"desc": "Short barrel scattergun. Brutal inside three tiles.",
	},
	"crossbow": {
		"name": "Crossbow", "slot": "weapon", "equip": "main_hand", "weapon_class": "crossbow",
		"damage": 14, "defense": 0, "weight": "light", "price": 70, "range": 6, "icon": "crossbow",
		"desc": "Quiet frontier crossbow. Favored by canyon scouts.",
	},
	"arc_wand": {
		"name": "Arc Wand", "slot": "weapon", "equip": "main_hand", "weapon_class": "wand",
		"damage": 10, "defense": 0, "weight": "light", "price": 45, "range": 4, "icon": "arc_wand",
		"desc": "Starter electromancy wand. Required to cast arc-magic.",
	},
	"scoped_rifle": {
		"name": "Scoped Rifle", "slot": "weapon", "equip": "main_hand", "weapon_class": "rifle",
		"damage": 20, "defense": 0, "weight": "medium", "price": 260, "range": 8, "icon": "scoped_rifle",
		"desc": "Long-glass rifle for open desert lanes.",
	},
	"molten_pickaxe": {
		"name": "Molten Pickaxe", "slot": "weapon", "equip": "main_hand", "weapon_class": "axe",
		"damage": 17, "defense": 0, "weight": "medium", "price": 160, "range": 1, "icon": "molten_pickaxe",
		"desc": "Mining pick quenched in Zuno slag.",
	},
	"curved_dagger": {
		"name": "Curved Dagger", "slot": "weapon", "equip": "main_hand", "weapon_class": "dagger",
		"damage": 9, "defense": 0, "weight": "light", "price": 32, "range": 1, "icon": "curved_dagger",
		"desc": "Light curved knife. Fast, quiet, easy to hide.",
	},
	"tattered_tunic": {
		"name": "Tattered Tunic", "slot": "armor", "equip": "chest", "weapon_class": "",
		"damage": 0, "defense": 3, "weight": "light", "price": 22, "icon": "tattered_tunic",
		"desc": "Canvas and scuffed plating. Light enough for a clean mana flow.",
	},
	"scrap_plate": {
		"name": "Scrap Plate", "slot": "armor", "equip": "chest", "weapon_class": "",
		"damage": 0, "defense": 10, "weight": "heavy", "price": 180, "icon": "scrap_plate",
		"desc": "Welded plate harness. Heavy armor. Mana regen suffers.",
	},
	"quilted_vest": {
		"name": "Quilted Vest", "slot": "armor", "equip": "chest", "weapon_class": "",
		"damage": 0, "defense": 5, "weight": "light", "price": 48, "icon": "quilted_vest",
		"desc": "Padded spacer vest. Honest light protection.",
	},
	"scale_mail": {
		"name": "Scale Mail", "slot": "armor", "equip": "chest", "weapon_class": "",
		"damage": 0, "defense": 12, "weight": "heavy", "price": 240, "icon": "scale_mail",
		"desc": "Overlapping scales. Heavy armor with a brutal mana penalty.",
	},
	"gasmask_hood": {
		"name": "Gasmask Hood", "slot": "armor", "equip": "head", "weapon_class": "",
		"damage": 0, "defense": 3, "weight": "light", "price": 60, "icon": "gasmask_hood",
		"desc": "Filtered hood for spore clouds and acid mist.",
	},
	"slatted_helmet": {
		"name": "Slatted Helmet", "slot": "armor", "equip": "head", "weapon_class": "",
		"damage": 0, "defense": 5, "weight": "medium", "price": 90, "icon": "slatted_helmet",
		"desc": "Slatted visor helm issued to station wardens.",
	},
	"goggled_hat": {
		"name": "Goggled Hat", "slot": "armor", "equip": "head", "weapon_class": "",
		"damage": 0, "defense": 2, "weight": "light", "price": 36, "icon": "goggled_hat",
		"desc": "Wide hat and dust goggles for the Arid Frontier.",
	},
	"armored_gorget": {
		"name": "Armored Gorget", "slot": "armor", "equip": "chest", "weapon_class": "",
		"damage": 0, "defense": 4, "weight": "medium", "price": 75, "icon": "armored_gorget",
		"desc": "Neck and collar plate. Stacks with a chest harness.",
	},
	"arc_gloves": {
		"name": "Arc Gloves", "slot": "armor", "equip": "hands", "weapon_class": "",
		"damage": 0, "defense": 2, "weight": "light", "price": 54, "icon": "arc_gloves",
		"desc": "Insulated gloves that steady electromancy casts.",
	},
	"combat_boots": {
		"name": "Combat Boots", "slot": "armor", "equip": "boots", "weapon_class": "",
		"damage": 0, "defense": 3, "weight": "medium", "price": 58, "icon": "combat_boots",
		"desc": "Riveted boots. Help a spacer keep footing after a knockback.",
	},
	"riveted_buckler": {
		"name": "Riveted Buckler", "slot": "armor", "equip": "off_hand", "weapon_class": "",
		"damage": 0, "defense": 5, "weight": "medium", "price": 44, "icon": "riveted_buckler",
		"desc": "A dented hatch cover with a welded grip.",
	},
	"glow_backpack": {
		"name": "Glow Backpack", "slot": "armor", "equip": "backpack", "weapon_class": "",
		"damage": 0, "defense": 1, "weight": "light", "price": 80, "icon": "glow_backpack",
		"desc": "Field pack with a faint cobalt lamp. Extra carry and light.",
	},
	"med_stim": {
		"name": "Med-Stim", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 15, "heal": 28, "icon": "med_stim",
		"treat": "stim", "desc": "Standard Imperium field stim. Restores HP.",
	},
	"bandage": {
		"name": "Bandage", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 8, "icon": "bandage",
		"treat": "bandage", "desc": "Stops bleeding on a chosen body part.",
	},
	"splint": {
		"name": "Splint", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 12, "icon": "splint",
		"treat": "splint", "desc": "Sets a limb injury on an arm or leg.",
	},
	"painkillers": {
		"name": "Painkillers", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 10, "icon": "painkillers",
		"treat": "pain", "desc": "Dulls pain so max HP and accuracy recover.",
	},
	"trauma_kit": {
		"name": "Trauma Kit", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 40, "heal": 50, "icon": "trauma_kit",
		"treat": "stim", "desc": "Med-Tech field kit. Restores 50 HP.",
	},
	"mana_cell": {
		"name": "Mana Cell", "slot": "consumable", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 28, "mana": 30, "icon": "mana_cell",
		"desc": "Condensed charge. Restores 30 energy.",
	},
	"scrap_metal": {
		"name": "Scrap Metal", "slot": "material", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 6, "icon": "scrap_metal",
		"desc": "Frontier scrap. Vendors pay a few credits.",
	},
	"energy_core": {
		"name": "Energy Core", "slot": "material", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 22, "icon": "energy_core",
		"desc": "Warm salvaged core. Command bounties ask for these.",
	},
	"field_repair_kit": {
		"name": "Field Repair Kit", "slot": "misc", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "icon": "field_repair_kit",
		"desc": "Solder, tape, and a prayer. Used by Cyber-Engineering.",
	},
	"nav_slate": {
		"name": "Nav-Slate", "slot": "misc", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "icon": "nav_slate",
		"desc": "A cracked astrogation slate with one working constellation.",
	},
	"traders_ledger": {
		"name": "Trader's Ledger", "slot": "misc", "equip": "", "weapon_class": "",
		"damage": 0, "defense": 0, "weight": "light", "price": 25, "icon": "traders_ledger",
		"desc": "Columns of debts, favors, and bazaar prices.",
	},
	"siegebreaker_axe": {
		"name": "Siegebreaker Cleaver", "slot": "weapon", "equip": "main_hand", "weapon_class": "axe",
		"damage": 28, "defense": 0, "weight": "heavy", "price": 2200, "range": 1, "icon": "siegebreaker_cleaver",
		"desc": "Citadel cleaver recovered from Grelok's vault.",
	},
	"cobalt_staff": {
		"name": "Cobalt Arc-Staff", "slot": "weapon", "equip": "main_hand", "weapon_class": "wand",
		"damage": 24, "defense": 0, "weight": "light", "price": 1760, "range": 3, "icon": "cobalt_arc_staff",
		"desc": "Command-issue staff tuned to cobalt arc harmonics.",
	},
	"frontier_boarding_axe": {
		"name": "Frontier Boarding Axe", "slot": "weapon", "equip": "main_hand", "weapon_class": "axe",
		"damage": 14, "defense": 0, "weight": "medium", "price": 88, "range": 1, "icon": "frontier_boarding_axe",
		"desc": "Short haft and a hooked bit. Made for hatch fights.",
	},
	"heavy_arc_hammer": {
		"name": "Heavy Arc Hammer", "slot": "weapon", "equip": "main_hand", "weapon_class": "mace",
		"damage": 16, "defense": 0, "weight": "heavy", "price": 150, "range": 1, "icon": "heavy_arc_hammer",
		"desc": "Shop hammer with a live coil in the head.",
	},
	"imperial_repeating_carbine": {
		"name": "Imperial Repeating Carbine", "slot": "weapon", "equip": "main_hand", "weapon_class": "rifle",
		"damage": 17, "defense": 0, "weight": "medium", "price": 210, "range": 6, "icon": "imperial_repeating_carbine",
		"desc": "Station-issue repeater. Steady fire down a corridor.",
	},
	"plasma_torch_lance": {
		"name": "Plasma Torch Lance", "slot": "weapon", "equip": "main_hand", "weapon_class": "polearm",
		"damage": 15, "defense": 0, "weight": "medium", "price": 145, "range": 2, "icon": "plasma_torch_lance",
		"desc": "Cutting lance that reaches one tile past a normal swing.",
	},
	"sallet_officers_sabre": {
		"name": "Sallet Officer's Sabre", "slot": "weapon", "equip": "main_hand", "weapon_class": "sword",
		"damage": 15, "defense": 0, "weight": "light", "price": 130, "range": 1, "icon": "sallet_officers_sabre",
		"desc": "A balanced officer's sabre, sold in the station market.",
	},
	"scavenger_harpoon_crossbow": {
		"name": "Scavenger Harpoon Crossbow", "slot": "weapon", "equip": "main_hand", "weapon_class": "crossbow",
		"damage": 15, "defense": 0, "weight": "medium", "price": 110, "range": 6, "icon": "scavenger_harpoon_crossbow",
		"desc": "Cable-fed harpoon bow used to pin canyon salvage.",
	},
	"scrap_flak_cannon": {
		"name": "Scrap Flak Cannon", "slot": "weapon", "equip": "main_hand", "weapon_class": "heavy",
		"damage": 19, "defense": 0, "weight": "heavy", "price": 230, "range": 3, "icon": "scrap_flak_cannon",
		"desc": "Short-range flak tube welded from hangar scrap.",
	},
	"twin_coil_arc_pistol": {
		"name": "Twin-Coil Arc Pistol", "slot": "weapon", "equip": "main_hand", "weapon_class": "pistol",
		"damage": 13, "defense": 0, "weight": "light", "price": 95, "range": 5, "icon": "twin_coil_arc_pistol",
		"desc": "Sidearm with paired coils. Channels electromancy.",
	},
	"voltaic_halberd": {
		"name": "Voltaic Halberd", "slot": "weapon", "equip": "main_hand", "weapon_class": "polearm",
		"damage": 16, "defense": 0, "weight": "medium", "price": 175, "range": 2, "icon": "voltaic_halberd",
		"desc": "Long polearm that carries a voltaic edge.",
	},
	"zuno_slag_greatsword": {
		"name": "Zuno Slag Greatsword", "slot": "weapon", "equip": "main_hand", "weapon_class": "sword",
		"damage": 19, "defense": 0, "weight": "heavy", "price": 250, "range": 1, "icon": "zuno_slag_greatsword",
		"desc": "Citadel greatsword quenched in Zuno slag.",
	},
}

const ABILITIES := {
	"melee": {
		"name": "Strike", "icon": "serrated_blade", "cost": 0, "cooldown": 0, "range": 1,
		"skill": "Arc-Blades", "needs_wand": false, "desc": "Melee strike on an adjacent tile.",
	},
	"knockback": {
		"name": "Knockback", "icon": "shockwave_ring", "cost": 6, "cooldown": 3, "range": 1,
		"skill": "Tactics & Defense", "needs_wand": false,
		"desc": "Slam a foe one tile back. Wall or prop impact dazes and deals bonus damage.",
	},
	"cleave": {
		"name": "Cleave", "icon": "steam_cleaver", "cost": 8, "cooldown": 3, "range": 1,
		"skill": "Arc-Blades", "needs_wand": false, "desc": "Sweep adjacent tiles in a frontal arc.",
	},
	"chain_lightning": {
		"name": "Chain Lightning", "icon": "chain_lightning", "cost": 14, "cooldown": 4, "range": 5,
		"skill": "Electromancy", "needs_wand": true, "desc": "Arc leaps between nearby hostiles.",
	},
	"arc_beam": {
		"name": "Arc Beam", "icon": "arc_beam", "cost": 12, "cooldown": 3, "range": 6,
		"skill": "Electromancy", "needs_wand": true, "desc": "A focused cobalt beam along line of sight.",
	},
	"energy_shield": {
		"name": "Energy Shield", "icon": "energy_shield", "cost": 10, "cooldown": 6, "range": 0,
		"skill": "Electromancy", "needs_wand": true, "desc": "Hexagonal dome that soaks incoming hits.",
	},
	"flame_jet": {
		"name": "Flame Jet", "icon": "flame_jet", "cost": 11, "cooldown": 4, "range": 3,
		"skill": "Cyber-Engineering", "needs_wand": false, "desc": "Cone of fire that can ignite pain.",
	},
	"acid_cloud": {
		"name": "Acid Cloud", "icon": "acid_cloud", "cost": 12, "cooldown": 5, "range": 4,
		"skill": "Cyber-Engineering", "needs_wand": false, "desc": "Lingering corrosive mist on a tile.",
	},
	"void_vortex": {
		"name": "Void Vortex", "icon": "void_vortex", "cost": 16, "cooldown": 6, "range": 4,
		"skill": "Electromancy", "needs_wand": true, "desc": "Pulls nearby foes toward a collapsing well.",
	},
	"frost_spikes": {
		"name": "Frost Spikes", "icon": "frost_spikes", "cost": 11, "cooldown": 4, "range": 4,
		"skill": "Electromancy", "needs_wand": true, "desc": "Crystalline burst that slows and injures legs.",
	},
	"shadow_cloak": {
		"name": "Shadow Cloak", "icon": "shadow_cloak", "cost": 9, "cooldown": 7, "range": 0,
		"skill": "Stealth & Recon", "needs_wand": false, "desc": "Drop awareness. Next strike is an ambush.",
	},
	"solar_burst": {
		"name": "Solar Burst", "icon": "solar_burst", "cost": 13, "cooldown": 5, "range": 3,
		"skill": "Electromancy", "needs_wand": true, "desc": "Radiant blast around the caster.",
	},
	"auto_turret": {
		"name": "Auto-Turret", "icon": "auto_turret", "cost": 15, "cooldown": 8, "range": 3,
		"skill": "Cyber-Engineering", "needs_wand": false, "desc": "Deploy a turret that fires each world turn.",
	},
	"shockwave_ring": {
		"name": "Shockwave Ring", "icon": "shockwave_ring", "cost": 12, "cooldown": 5, "range": 2,
		"skill": "Tactics & Defense", "needs_wand": false, "desc": "Expanding ring that knocks adjacent foes back.",
	},
	"medkit_heal": {
		"name": "Medkit Heal", "icon": "medkit_heal", "cost": 8, "cooldown": 4, "range": 0,
		"skill": "Med-Tech", "needs_wand": false, "desc": "Field triage. Restores HP and eases pain.",
	},
}

const STARTER_BY_SKILL := {
	"Electromancy": ["arc_wand"],
	"Arc-Blades": ["serrated_blade"],
	"Marksmanship": ["revolver_pistol"],
	"Tactics & Defense": ["riveted_buckler"],
	"Med-Tech": ["med_stim", "bandage", "splint"],
	"Cyber-Engineering": ["field_repair_kit", "wrench_hammer"],
	"Salvage & Mining": ["molten_pickaxe"],
	"Stealth & Recon": ["curved_dagger"],
	"Astrogation": ["nav_slate"],
	"Mercantile": ["traders_ledger"],
	"Resilience": ["painkillers"],
}

const STARTER_ABILITIES := {
	"Electromancy": ["chain_lightning", "arc_beam", "energy_shield"],
	"Arc-Blades": ["cleave", "knockback"],
	"Marksmanship": ["auto_turret"],
	"Tactics & Defense": ["knockback", "shockwave_ring"],
	"Med-Tech": ["medkit_heal"],
	"Cyber-Engineering": ["flame_jet", "acid_cloud", "auto_turret"],
	"Salvage & Mining": ["knockback"],
	"Stealth & Recon": ["shadow_cloak"],
	"Astrogation": ["solar_burst"],
	"Mercantile": ["medkit_heal"],
	"Resilience": ["energy_shield"],
}

const VENDORS := {
	"weapons": {
		"name": "Weapon Vendor",
		"stock": [
			"serrated_blade", "arc_baton", "wrench_hammer", "steam_cleaver", "curved_dagger",
			"revolver_pistol", "sawed_off_shotgun", "crossbow", "scoped_rifle", "molten_pickaxe",
			"frontier_boarding_axe", "imperial_repeating_carbine", "scavenger_harpoon_crossbow",
			"scrap_flak_cannon", "plasma_torch_lance", "voltaic_halberd", "heavy_arc_hammer",
			"sallet_officers_sabre",
		],
	},
	"armor": {
		"name": "Armor Vendor",
		"stock": [
			"tattered_tunic", "quilted_vest", "scrap_plate", "scale_mail", "gasmask_hood",
			"slatted_helmet", "goggled_hat", "armored_gorget", "arc_gloves", "combat_boots",
			"riveted_buckler", "glow_backpack",
		],
	},
	"electromancy": {
		"name": "Electromancy Vendor",
		"stock": ["arc_wand", "arc_staff", "arc_baton", "twin_coil_arc_pistol", "mana_cell", "cobalt_staff"],
	},
	"medtech": {
		"name": "Med-Tech & Supplies",
		"stock": ["med_stim", "trauma_kit", "bandage", "splint", "painkillers", "mana_cell", "field_repair_kit"],
	},
}

const SHIPS := {
	"dust_courier": {
		"name": "Dust Courier", "price": 280, "sprite": "salvage_tug",
		"desc": "Light courier. Free frontier travel and +8% salvage credits.",
		"damage_bonus": 0.0, "credit_bonus": 0.08, "mana_bonus": 0,
	},
	"frontier_cutter": {
		"name": "Frontier Cutter", "price": 720, "sprite": "frontier_gunship",
		"desc": "Armed cutter. Free travel, +8% combat damage, +5% salvage credits.",
		"damage_bonus": 0.08, "credit_bonus": 0.05, "mana_bonus": 5,
	},
	"imperium_corvette": {
		"name": "Imperium Corvette", "price": 1680, "sprite": "starfighter_interceptor",
		"desc": "Personal corvette. Free travel, +12% damage, +10% credits, +12 max energy.",
		"damage_bonus": 0.12, "credit_bonus": 0.10, "mana_bonus": 12,
	},
}

const BANK_UPGRADES := [
	{"capacity": 20, "price": 120, "label": "Bank Vault I (+8 slots)"},
	{"capacity": 28, "price": 280, "label": "Bank Vault II (+8 slots)"},
	{"capacity": 40, "price": 600, "label": "Bank Vault III (+12 slots)"},
]

const QUEST_STEPS := [
	{"id": 0, "title": "Report to Command", "detail": "Walk Center Plaza and speak with Quest Commander Hale. Rival houses have united against Grelok's brute horde."},
	{"id": 1, "title": "Break the Frontier Raiders", "detail": "Take the Hangar shuttle to the Arid Frontier and defeat two brute raider packs raiding the settlement for supplies."},
	{"id": 2, "title": "Salvage Relay Cores", "detail": "Work the canyon salvage nodes until you recover 3 Energy Cores."},
	{"id": 3, "title": "Silence the Relay", "detail": "Engage the brute-held relay crew on the Arid Frontier and restore Imperial control."},
	{"id": 4, "title": "Storm Zuno Approach", "detail": "Shuttle to volcanic Zuno and defeat Warlord Grelok in his dark-magic citadel."},
	{"id": 5, "title": "Return to Command", "detail": "Walk back to Center Plaza and report victory to the Quest Commander."},
	{"id": 6, "title": "Rise of Grelok — Complete", "detail": "Zuno's citadel is broken. The united Imperium remembers your name."},
]

const ENEMIES := {
	"brute_raider": {
		"name": "Brute Raider", "hp": 42, "damage": 11, "speed": 10, "credits": 18,
		"xp": 28, "xp_skill": "Marksmanship", "sprite": "brute_raider", "move": 3, "attack_range": 1, "vision": 7,
	},
	"brute_hexer": {
		"name": "Brute Hexer", "hp": 32, "damage": 12, "speed": 11, "credits": 22,
		"xp": 28, "xp_skill": "Electromancy", "sprite": "brute_hexer", "move": 3, "attack_range": 4, "vision": 8, "caster": true,
	},
	"mutant_brute": {
		"name": "Mutant Brute", "hp": 70, "damage": 14, "speed": 8, "credits": 26,
		"xp": 28, "xp_skill": "Tactics & Defense", "sprite": "mutant_brute", "move": 2, "attack_range": 1, "vision": 6,
	},
	"armored_beetle": {
		"name": "Armored Beetle", "hp": 28, "damage": 7, "speed": 8, "credits": 10,
		"xp": 28, "xp_skill": "Resilience", "sprite": "armored_beetle", "move": 2, "attack_range": 1, "vision": 5, "fauna": true,
	},
	"spiked_reptile": {
		"name": "Spiked Reptile", "hp": 30, "damage": 8, "speed": 11, "credits": 12,
		"xp": 28, "xp_skill": "Stealth & Recon", "sprite": "spiked_reptile", "move": 3, "attack_range": 1, "vision": 6, "fauna": true,
	},
	"spore_beast": {
		"name": "Spore Beast", "hp": 34, "damage": 9, "speed": 9, "credits": 14,
		"xp": 28, "xp_skill": "Med-Tech", "sprite": "spore_beast", "move": 2, "attack_range": 2, "vision": 6, "fauna": true, "caster": true,
	},
	"feral_hound": {
		"name": "Feral Hound", "hp": 24, "damage": 8, "speed": 14, "credits": 11,
		"xp": 28, "xp_skill": "Stealth & Recon", "sprite": "feral_hound", "move": 4, "attack_range": 1, "vision": 8, "fauna": true,
	},
	"arc_jellyfish": {
		"name": "Arc Jellyfish", "hp": 26, "damage": 11, "speed": 10, "credits": 16,
		"xp": 28, "xp_skill": "Electromancy", "sprite": "arc_jellyfish", "move": 3, "attack_range": 3, "vision": 7, "caster": true,
	},
	"rock_crab": {
		"name": "Rock Crab", "hp": 36, "damage": 8, "speed": 7, "credits": 12,
		"xp": 28, "xp_skill": "Tactics & Defense", "sprite": "rock_crab", "move": 2, "attack_range": 1, "vision": 5, "fauna": true,
	},
	"welding_drone": {
		"name": "Welding Drone", "hp": 22, "damage": 10, "speed": 12, "credits": 15,
		"xp": 28, "xp_skill": "Cyber-Engineering", "sprite": "welding_drone", "move": 3, "attack_range": 3, "vision": 7, "caster": true,
	},
	"chitin_arachnid": {
		"name": "Chitin Arachnid", "hp": 40, "damage": 11, "speed": 12, "credits": 18,
		"xp": 28, "xp_skill": "Stealth & Recon", "sprite": "chitin_arachnid", "move": 3, "attack_range": 1, "vision": 7,
	},
	"grelok": {
		"name": "Warlord Grelok", "hp": 260, "damage": 18, "speed": 11, "credits": 400,
		"xp": 28, "xp_skill": "Tactics & Defense", "sprite": "warlord_grelok", "move": 3, "attack_range": 4, "vision": 9,
		"boss": true, "caster": true,
	},
}

const ZONE_TITLES := {
	"station": "Imperial Space Station",
	"apartment": "Personal Apartment",
	"frontier": "Arid Frontier",
	"zuno": "Zuno Stronghold",
}

const CANON_INTRO := "Rival Imperial factions have been forced to unite. A brute humanoid species from deep space beyond Imperium jurisdiction now raids helpless outer-rim worlds for supplies. Their warlord, Grelok, wields dark magic from a volcanic forward stronghold on Zuno."

const NPCS := {
	"trainer": {"name": "Skill Trainer Venn", "sprite": "engineer_datapad", "zone": "station"},
	"bank": {"name": "Bank Teller Sera", "sprite": "blind_scribe", "zone": "station"},
	"commander": {"name": "Quest Commander Hale", "sprite": "quest_commander_hale", "zone": "station"},
	"weapons": {"name": "Weapon Vendor", "sprite": "scrap_tinkerer", "zone": "station"},
	"armor": {"name": "Armor Vendor", "sprite": "spacer_explorer", "zone": "station"},
	"electromancy": {"name": "Electromancy Vendor", "sprite": "alien_mystic", "zone": "station"},
	"supplies": {"name": "Supplies Vendor", "sprite": "field_medic", "zone": "station"},
	"shuttle": {"name": "Shuttle Officer", "sprite": "spacer_explorer", "zone": "station"},
	"shipwright": {"name": "Shipwright", "sprite": "shipwright_wrench", "zone": "station"},
	"hangar_clerk": {"name": "Hangar Clerk", "sprite": "engineer_datapad", "zone": "station"},
	"housing": {"name": "Housing Vendor", "sprite": "tavern_keeper", "zone": "station"},
	"apartment_door": {"name": "Apartment Door", "sprite": "", "zone": "station"},
	"lounge": {"name": "Lounge Host", "sprite": "tavern_keeper", "zone": "station"},
	"gate_guard": {"name": "Bulkhead Guard", "sprite": "imperial_knight", "zone": "station"},
	"gate_guard_east": {"name": "Gate Watch", "sprite": "imperial_knight", "zone": "station"},
	"buyer": {"name": "Bazaar Buyer", "sprite": "scrap_tinkerer", "zone": "frontier"},
	"settler": {"name": "Frontier Settler", "sprite": "spacer_explorer", "zone": "frontier"},
	"zuno_scout": {"name": "Imperial Scout", "sprite": "spacer_explorer", "zone": "zuno"},
}


func item(id: String) -> Dictionary:
	if ITEMS.has(id):
		return ITEMS[id]
	if id.begins_with("slate_"):
		var tree_id := id.substr(6)
		var tree: Dictionary = Stoneshard.tree(tree_id)
		if tree.is_empty():
			return {}
		var icon := "nav_slate" if str(tree.get("category", "")) != "weapon" else "traders_ledger"
		return {
			"name": "%s Data Slate" % str(tree.get("name", tree_id)),
			"slot": "slate",
			"equip": "",
			"weapon_class": "",
			"damage": 0,
			"defense": 0,
			"weight": "light",
			"price": 90,
			"icon": icon,
			"tree": tree_id,
			"grid": [1, 2],
			"desc": "A treatise slate. Read it to unlock the %s ability tree." % str(tree.get("name", tree_id)),
		}
	if id == "utility_belt":
		return {"name": "Utility Belt", "slot": "armor", "equip": "belt", "defense": 1, "weight": "light", "price": 40, "icon": "glow_backpack", "desc": "A belt with loops for cells and tools.", "grid": [2, 1]}
	if id == "coil_ring":
		return {"name": "Coil Ring", "slot": "armor", "equip": "ring1", "defense": 0, "weight": "light", "price": 55, "icon": "energy_core", "magic_power": 4, "desc": "A copper ring that steadies spellwork.", "grid": [1, 1]}
	if id == "warden_amulet":
		return {"name": "Warden Amulet", "slot": "armor", "equip": "amulet", "defense": 1, "weight": "light", "price": 70, "icon": "mana_cell", "max_health": 6, "desc": "Station warden charm. A little extra Health.", "grid": [1, 1]}
	return {}


func item_name(id: String) -> String:
	return str(item(id).get("name", id))


func item_icon_path(id: String) -> String:
	var data: Dictionary = item(id)
	var icon := str(data.get("icon", id))
	if ITEM_ICONS.has(icon):
		return str(ITEM_ICONS[icon])
	if WEAPON_ICONS.has(icon):
		return str(WEAPON_ICONS[icon])
	if ARMOR_ICONS.has(icon):
		return str(ARMOR_ICONS[icon])
	if ABILITY_ICONS.has(icon):
		return str(ABILITY_ICONS[icon])
	return str(ABILITY_ICONS["medkit_heal"])


func ability_data(id: String) -> Dictionary:
	var fresh: Dictionary = Stoneshard.ability(id)
	if not fresh.is_empty():
		return fresh
	return ABILITIES.get(id, {})


func ability_icon_path(id: String) -> String:
	var data: Dictionary = ability_data(id)
	var icon := str(data.get("icon", id))
	if ABILITY_ICONS.has(icon):
		return str(ABILITY_ICONS[icon])
	if WEAPON_ICONS.has(icon):
		return str(WEAPON_ICONS[icon])
	return str(ABILITY_ICONS["shockwave_ring"])


func player_sprite_for(skills: Array) -> String:
	var chosen: Dictionary = {}
	for skill in skills:
		chosen[str(skill)] = true
	if chosen.has("Electromancy"):
		return "player_electromancer"
	if chosen.has("Marksmanship"):
		return "player_marksman"
	if chosen.has("Cyber-Engineering"):
		return "player_engineer"
	if chosen.has("Stealth & Recon") or chosen.has("Arc-Blades"):
		return "player_stealth"
	return "imperial_knight"


func spriteframes_path(kind: String) -> String:
	return str(SPRITEFRAMES.get(kind, ""))


func sprite_path(kind: String) -> String:
	if CHAR_SPRITES.has(kind):
		return str(CHAR_SPRITES[kind])
	if CREATURE_SPRITES.has(kind):
		return str(CREATURE_SPRITES[kind])
	if PROP_SPRITES.has(kind):
		return str(PROP_SPRITES[kind])
	if SHIP_SPRITES.has(kind):
		return str(SHIP_SPRITES[kind])
	return str(CHAR_SPRITES["imperial_knight"])


func tile_path(kind: String) -> String:
	return str(TILES.get(kind, TILES["station_deck"]))


func vfx_path(kind: String) -> String:
	return str(VFX.get(kind, VFX["contact_shadow"]))


func decal_path(kind: String) -> String:
	return str(DECALS.get(kind, DECALS["station_grate"]))


func collect_png_assets() -> PackedStringArray:
	var out: PackedStringArray = []
	_collect_pngs("res://assets", out)
	out.sort()
	return out


func _collect_pngs(path: String, out: PackedStringArray) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.begins_with("."):
			entry = dir.get_next()
			continue
		var child := path.path_join(entry)
		if dir.current_is_dir():
			_collect_pngs(child, out)
		elif entry.ends_with(".png"):
			out.append(child)
		entry = dir.get_next()
	dir.list_dir_end()


func starter_kit_for(skills: Array) -> Array[String]:
	var kit: Array[String] = ["tattered_tunic", "med_stim", "med_stim", "bandage", "bandage", "splint", "painkillers"]
	for skill in skills:
		var extras: Array = STARTER_BY_SKILL.get(str(skill), [])
		for item_id in extras:
			kit.append(str(item_id))
	if not _kit_has_weapon(kit):
		kit.append("serrated_blade")
	kit.append("revolver_pistol")
	return kit


func starter_hotbar_for(skills: Array) -> Array[String]:
	var bar: Array[String] = ["knockback", "cleave", "medkit_heal"]
	for skill in skills:
		for ability_id in STARTER_ABILITIES.get(str(skill), []):
			if not bar.has(str(ability_id)):
				bar.append(str(ability_id))
	for fallback in ["chain_lightning", "arc_beam", "energy_shield", "flame_jet", "shadow_cloak", "shockwave_ring"]:
		if bar.size() >= 9:
			break
		if not bar.has(fallback):
			bar.append(fallback)
	while bar.size() < 9:
		bar.append("")
	return bar.slice(0, 9)


func _kit_has_weapon(kit: Array) -> bool:
	for item_id in kit:
		if str(item(str(item_id)).get("slot", "")) == "weapon":
			return true
	return false


func vendor_price(item_id: String, mercantile: float, buying: bool) -> int:
	var base := int(item(item_id).get("price", 1))
	var discount := clampf(mercantile / 100.0, 0.0, 0.12)
	if buying:
		return max(1, int(round(base * (1.0 - discount))))
	return max(1, int(round(base * 0.45 * (1.0 + discount * 0.5))))


func missing_assets() -> PackedStringArray:
	var missing: PackedStringArray = []
	for path in collect_png_assets():
		if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
			missing.append(path)
	return missing
