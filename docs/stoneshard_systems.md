# Stoneshard systems research

Research notes for the Imperia Ultima progression and UI overhaul. Sources: the official Stoneshard wiki (`stoneshard.com/wiki`), the Stoneshard Steam store page, and the four official screenshots supplied with the request (town HUD, dungeon combat HUD, harbor, inventory and trade).

Stoneshard is a turn-based, tile-based survival RPG. Progression is level-based. Skills do not rise from use. A character spends attribute points and ability points, and ability trees stay locked until the matching treatise is learned.

## 1. Primary attributes

Five attributes, each capped at 30. Starting characters sit around 10–11 in every attribute (Velmir: Strength 11, Agility 11, Perception 11, Vitality 10, Willpower 10).

| Attribute | Per point | Thresholds at 15, 20, 25, and 30 |
| --- | --- | --- |
| Strength | +1.5% Weapon Damage, +1.5% Block Chance, +1 Block Power. Also raises unarmed damage and thrown-item range and crit. | +7.5% Bodypart Damage, +10% Crit Efficiency, +15% Armor Damage |
| Agility | +1.5% Counter Chance, −1.5% Fumble Chance, −1.5% Backfire Chance. Also helps disarm traps and thrown-item accuracy. | +5% Dodge Chance, +2.5% Hands Efficiency, +7.5% Move Resistance |
| Perception | +1.5% Accuracy and +1.5% Armor Penetration for attacks and spells. Also thrown-item accuracy and crit. | +5% Vision, +5% Bonus Range, +5% Crit Chance and Miracle Chance |
| Vitality | +4 Max Energy and +2% Energy Restoration | +15 Max Health, +5% Block Power Recovery, +7.5% Control Resistance |
| Willpower | −1.5% Cooldown Duration and −1.5% Abilities Energy Cost | +7.5% Magic Power, pain resistance, and Fortitude |

Attribute thresholds stack. A character at 20 Strength has the 15 and 20 bonuses.

## 2. Derived stats

The character window groups secondary stats the same way the wiki does.

### Combat

- Main-hand and off-hand damage, Weapon Damage (player cap 200%), Main Hand Efficiency, Off-Hand Efficiency.
- Bodypart Damage (injuries) and Armor Damage (durability).
- Armor Penetration, Accuracy (player cap 150%), Crit Chance, Crit Efficiency (cap 150%), Counter Chance, Fumble Chance.
- Skills Energy Cost and Spells Energy Cost (player floor 25% of base cost), Cooldown Duration (player floor 25%), Bonus Range.
- Bleed, Daze, Stun, Knockback, Immobilization, and Stagger chances. Life Drain and Energy Drain.
- Experience Gain.

Accuracy is the chance to land a strike or shot. Accuracy over 100% reduces the target's Dodge Chance. Ranged weapons lose 2% Accuracy per tile of distance. Attack skills have +4% Accuracy. A fumble is rolled separately from a miss. Dodge can turn a melee hit into a fumble, or fully avoid a projectile. Block is rolled after a successful hit and spends Block Power. Crit is rolled after fumble, dodge, and block gates.

### Survival

- Health, Health Restoration, Healing Efficiency.
- Energy, Energy Restoration.
- Protection (by body part), Block Chance, Block Power, Block Power Recovery.
- Dodge Chance, Stealth, Noise, Lockpicking and Disarming, Vision (player cap 15).
- Fortitude (player cap 50%; duration of negative effects cannot fall below 1 turn), Damage Reflection.
- Bleed Resistance, Control Resistance, Move Resistance (player cap 80%).
- Hunger, Intoxication, Pain, and Fatigue resistance.

Health Restoration and Energy Restoration fill an invisible meter by the restoration percentage each turn. At 100% the character recovers 5% of max Health or Energy, and leftover progress carries forward. Taking damage temporarily disrupts Health Restoration.

Base Max Health is 100. Vitality thresholds are the main attribute source of extra Max Health (+15 at each of 15, 20, 25, and 30). Max Energy is 60 + 4 × Vitality before gear, so Vitality 10 starts at 100 Energy. Screenshots show 145/145 Health and 115/115 Energy on a geared character, and 81/110 Health with 89/141 Energy during a dungeon fight, which matches gear and injury thresholds sitting on top of those bases.

### Damage types and resistances

Damage Taken has a player floor of 25%. Resistances are capped at 75% and are tracked per body part.

- Physical: Slashing, Piercing, Crushing, Rending.
- Nature: Fire, Frost, Shock, Poison, Caustic.
- Magic: Arcane, Unholy, Sacred, Psionic.

Armor Protection subtracts from incoming physical damage after penetration. Resistances then scale the remaining typed damage.

### Magic

- Magic Power (player cap 350%).
- Backfire Chance and Backfire Damage (cap 200%).
- Miracle Chance and Miracle Potency (cap 150%).
- School powers: Pyromantic, Geomantic, Venomantic, Cryomantic, Electromantic, Arcanistic, Astromantic, Psionic, Chronomantic.

Electromancy spell damage scales as:

`Spell damage = base × Magic Power / 100 × (1 + Electromantic Power / 100)`

### Health system

Hunger, Thirst, Intoxication, Pain, Fatigue, Immunity, Morale, and Sanity, plus per-turn change rates, Pain Limit, Injury Treatment, and Max Health Threshold.

Pain Limit starts at 25% at full Health and rises 0.75% for each missing Health percent. Injuries lower the Max Health Threshold, so potions cannot refill Health past the injured ceiling until body parts recover. Minor injuries stabilize at 60% body-part health, medium at 35%, severe at 10%. Injuries clear at 90% body-part health.

## 3. Experience, levels, and points

- Level cap: 30.
- Start: level 1, 0 XP, 0 Stat Points, 2 Ability Points.
- Each level grants +1 Stat Point and +1 Ability Point.
- XP required to advance from level L to L+1 is `L × 250`.
- Cumulative XP to reach level L is `125 × L × (L − 1)`. Level 30 requires 108,750 XP.
- XP comes from kills, quests, and exploration. Experience Gain modifies the award.

## 4. Ability trees, treatises, and spending

Ability trees are grouped as Weaponry, Utility, and Sorcery. A tree is locked until the character reads the matching treatise. Treatise ranks must be learned in order: Treatise II cannot be read until Treatise I of that tree is known. Merchants sell treatises, and treatises also drop as loot.

Inside an unlocked tree, abilities are nodes connected by lines. A node can be learned only when its prerequisites are learned and the character has Ability Points. Learning an ability costs Ability Points (commonly 1). Actives go on the hotbar. Passives apply as soon as they are learned.

Actives cost Energy and have a cooldown in turns. Weapon abilities require the matching weapon in hand. Magic abilities require a suitable focus for some schools; Stoneshard Electromancy is cast as spells and scales with Magic Power and Electromantic Power.

Magic backfire: a failed cast deals Backfire Damage of the spell's type, equal to a portion of the Energy cost. Each cast raises that spell's backfire chance by 30%. Skipping a cast or staying still lowers the chance by 10%. Agility reduces Backfire Chance by 1.5% per point. Learning spells from other schools raises backfire on those other schools.

### Tree split in Stoneshard

Weaponry includes Swords, Axes, Maces, Daggers, two-handed variants, Spears, Ranged Weapons, Shields, Staves, and Wands. Utility includes Basic Skills, Dual Wielding, Warfare, Athletics, Armored Combat, Survival, Magic Mastery, Alchemy, and Sabotage. Sorcery includes Pyromancy, Geomancy, Electromancy, Arcanistics, and the other schools.

Electromancy (official tree, patch 0.9.4) is the reference for costs and cooldowns:

| Ability | Type | Energy | Cooldown | Range |
| --- | --- | --- | --- | --- |
| Jolt | Target tile | 8 | 2 | 7 |
| Impulse | Adjacent area | 12 | 10 | 1 |
| Residual Charge | Passive | — | — | — |
| Short Circuit | No target | 24 | 16 | Vision |
| Static Field | No target | 18 | 12 | Vision |
| Potential Difference | Passive | — | — | — |
| Chain Lightning | Target | 60 | 22 | 6 |
| Unlimited Power | Passive | — | — | — |
| Conductivity | Passive | — | — | — |
| Ball Lightning | Target tile | 48 | 26 | 4 |
| Chain Reaction | Passive | — | — | — |
| Resonance Cascade | Passive | — | — | — |
| Tempest | Target | 72 | 32 | 5 |
| Recharge | Passive | — | — | — |

Early spells are cheap and short. Late spells are expensive, long-cooldown finishers. Trees mix actives and passives, and later tiers depend on earlier nodes.

## 5. Character creation

Custom character creation is listed on the official wiki as an upcoming feature (race, culture, background, traits). The shipped game uses preset characters. Each preset has:

- A name, race, and backstory.
- Starting attributes, usually 10 or 11.
- An affinity list of ability trees the character is inclined toward.
- A unique trait.
- Starting equipment and a small inventory (weapon, armor, medical supplies, food, water, and a purse of crowns).

The request maps that preset flow onto Imperia origins: pick a background, which sets attributes, one or two starting trees, starting abilities, and a kit. Name entry stays.

## 6. UI layout from official screenshots

Bottom HUD, left to right and bottom-anchored:

- Left cluster: character and system buttons.
- Center: red Health bar and blue Energy bar with current/max numbers, ability hotbar with key numbers, and a consumable belt.
- Right cluster: inventory, character, and menu buttons.
- Status-effect icons sit above the bar.
- Combat and event text logs at the lower left.

Character and inventory:

- Inventory opens as a right-side window titled INVENTORY.
- Paperdoll slots surround the character: weapon, off-hand, head, chest, gloves, boots, belt, rings, amulet, cloak or back.
- The bag is a cell grid. Items occupy their real footprint (a ring is one cell; a long weapon spans several).
- Gold and a capacity or weight readout sit under the grid.
- Item tooltips show the name in a rarity color, stats, durability, and value.

Trade:

- Split layout. The vendor grid is on one side and the player grid on the other.
- Prices appear on hover. Buying and selling move items between the two grids.

Abilities:

- A tree window with category tabs, connected nodes, locked and learned states, and remaining Ability Points.
- Tooltips list Energy cost, cooldown, range, and scaling.
- Learned actives can be placed on the hotbar.

Injury:

- A body doll with head, torso, arms, and legs, colored by injury state.
- Pain, intoxication, morale, sanity, hunger, thirst, and fatigue appear as condition readouts when those systems are in play.

Panels are dark, iron-framed, and compact. Headers are short and centered. Windows avoid large empty regions at 1280×720.

## 7. Mapping onto Imperia Ultima

| Stoneshard | Imperia Ultima |
| --- | --- |
| Treatise | Data slate. Nav slate and trader's ledger art stand in for slate icons. Trainers and shops sell slates; loot drops them. |
| Weaponry trees | Arc-Blades and Swords, Axes, Maces and Hammers, Polearms, Daggers, Pistols, Rifles and Carbines, Crossbows, Heavy Weapons and Flak, Shields |
| Utility trees | Combat Tactics, Survival and Med-Tech, Athletics, Stealth and Recon, Cyber-Engineering |
| Sorcery | Electromancy, and Void Arts for Grelok's dark magic |
| Preset character | Origin: Electromancer, Marksman, Engineer, Stealth Scout, Imperial Knight |
| Energy | The existing mana pool, renamed and recalculated as Stoneshard Energy |
| Heavy armor mana penalty | Heavy chest armor cuts Energy Restoration, so Electromancy recovers more slowly in plate |

Ultima use-based skill gain is removed: no 0.0–100.0 skills, no 100 cap, no 700 total, no Grandmaster grind, and no "choose exactly two skills at 50" creation screen.

### Implemented formulas

These follow the wiki numbers above and fill the bases the wiki states only indirectly.

- Attributes start from the chosen origin and are capped at 30.
- Max Health = 100 + 15 × (Vitality thresholds reached) + gear, then reduced by pain and torso integrity.
- Max Energy = 60 + 4 × Vitality + ship bonus.
- Energy Restoration % = 100 + 2 × Vitality, then ×0.25 in heavy armor, ×0.65 in medium armor, ×1.0 in light armor. Each turn restores `5% × Max Energy × Restoration / 100`.
- Weapon Damage % = 100 + 1.5 × Strength, capped at 200.
- Accuracy % = 70 + 1.5 × Perception + weapon accuracy, capped at 150. Ranged shots lose 2% per tile past the first.
- Crit Chance % = 3 + 5 × Perception thresholds.
- Dodge Chance % = 2 + 5 × Agility thresholds.
- Fumble Chance % = max(0, 8 − 1.5 × Agility).
- Block Chance % = shield block + 1.5 × Strength, only with a shield.
- Block Power = Strength + shield block power.
- Armor Penetration % = 1.5 × Perception.
- Magic Power % = 100 + 7.5 × Willpower thresholds.
- Cooldown Duration % = max(25, 100 − 1.5 × Willpower).
- Ability Energy Cost % = max(25, 100 − 1.5 × Willpower).
- Backfire Chance % = max(0, 5 − 1.5 × Agility + 1 × other-school spells learned), then +30% after a cast of that spell.
- Vision = 9 + Perception thresholds, capped at 15. The world keeps its tile vision and uses this as the cap reference.

XP to next level = current level × 250. Level-up grants 1 Stat Point and 1 Ability Point. Kills, quest steps, and first visits to a zone award XP.

Each tree has 9 abilities across three tiers, mixing actives and passives. A data slate unlocks the tree. Ability Points buy nodes whose prerequisites are learned. Actives cost Energy, respect cooldown, and magic actives can backfire.
