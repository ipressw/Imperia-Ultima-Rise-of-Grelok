# Imperia Ultima: Rise of Grelok

Playable vertical slice of a **Godot 4.3** single-player sci-fi RPG. Target platforms: **Steam (Windows x86_64)** and immediate Android playtesting through **GameNative → Add Custom Game**.

Pinned engine: **Godot 4.3.stable** (`4.3.stable.official`). Renderer: **Compatibility / `gl_compatibility`** so the Windows build runs under GameNative Proton + FEX/Box64 and on Windows PCs / Steam Deck without Vulkan driver crashes.

## Play the slice

1. **Title** — New Campaign, Continue, Quit. Concept-art portraits on a tiled station deck.
2. **Character Creation** — name your spacer and pick exactly **two** starting skills (50.0 each). Starter kit updates live.
3. **Seamless tile world** — exploration and combat share one grid. Every step, strike, cast, item use, or wait advances a world turn.
4. **Imperial Space Station** — walk Center Plaza, Trade Market, Hangar Bay, Housing, and Medbay / Cantina / Arena through connected doorways.
5. **Hangar shuttle** — Arid Frontier salvage, fauna, and brute patrols. Zuno Approach unlocks after the relay falls or a personal ship is registered.
6. **Warlord Grelok** — volcanic Zuno citadel, hexers, and the Rise of Grelok bounty from Quest Commander Hale.

Skills use a progressive Ultima-style curve: brisk gains from 0–50, slower mid and veteran bands, and a steep grind from 90.0 to Grandmaster 100.0. Caps remain **100.0** per skill and **700.0** total.

Saves write to `user://savegame.json` (auto-save plus Menu → Manual Save).

### Controls

| Action | Mouse / touch | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Step / path | Click / tap tile | WASD / arrows / QEZC | Left stick |
| Strike | Click adjacent foe | Bump into foe | A on adjacent |
| Interact | Click NPC / door / crate | F / Enter | A |
| Wait | Wait button | Space | X |
| Rest | Rest button | R | — |
| Hotbar | Click 1–9 | 1–9 | — |
| Loadout swap | I/II | Tab | Right stick |
| Inventory | Inv | I | X is Wait; use Inv |
| Skills | Skills | K | Y |
| Menu | Menu | Esc | Start |

Base resolution **1280×720**, stretch mode `canvas_items`, aspect `expand`.

Electromancy requires an electric wand or arc staff. Heavy armor cuts energy regeneration.

## Download the Windows build

Every successful **Build Windows** run on `main` (`push` or **Run workflow**) publishes a rolling **Latest Playtest Build** on the Releases page.

1. Open **[Releases](https://github.com/ipressw/Imperia-Ultima-Rise-of-Grelok/releases)**.
2. Open **Latest Playtest Build**.
3. Download `ImperiaUltima-RiseOfGrelok-Windows.zip`.
4. Unzip it. You should see:
   - `ImperiaUltima-RiseOfGrelok-Windows/ImperiaUltima-RiseOfGrelok.exe`

The `.exe` embeds the PCK. No extra DLLs are required.

Pull request builds still upload the same zip as the Actions artifact **ImperiaUltima-RiseOfGrelok-Windows**. Tagged releases (`v*`) also attach `ImperiaUltima-RiseOfGrelok-Windows.zip`.

## GameNative on Android (Add Custom Game)

1. Install **GameNative** on the Android device.
2. On the phone, open **[Releases](https://github.com/ipressw/Imperia-Ultima-Rise-of-Grelok/releases)** and download `ImperiaUltima-RiseOfGrelok-Windows.zip` from **Latest Playtest Build**.
3. Unzip the download.
4. In GameNative, choose **Add Custom Game**.
5. Point it at `ImperiaUltima-RiseOfGrelok.exe`.
6. Launch. The Compatibility renderer is required for Proton + FEX/Box64.

Touch taps work for walking, NPC talk, and every menu. A Bluetooth pad or GameNative's on-screen controls can drive movement, confirm, and combat.

## Local Godot 4.3 export (Windows)

Use **Godot 4.3.stable** only, matching CI:

```bash
# Import + sanity check
godot --headless --path . --import
godot --headless --path . --quit

# Automated smoke test
godot --headless --path . --script res://tests/smoke_test.gd

# Windows x86_64 release (embedded PCK)
mkdir -p ImperiaUltima-RiseOfGrelok-Windows
godot --headless --path . --export-release "Windows Desktop" ImperiaUltima-RiseOfGrelok-Windows/ImperiaUltima-RiseOfGrelok.exe
```

Export preset: `export_presets.cfg` (`Windows Desktop`, `x86_64`, `binary_format/embed_pck=true`).

## Steam / GodotSteam next steps

This slice ships a clean Windows folder ready for a Steam depot. Before a store build:

1. Create the Steamworks app and Windows depot.
2. Integrate [GodotSteam](https://godotsteam.com/) (or the Steamworks SDK) for overlay, achievements, and cloud saves mapped from `user://savegame.json`.
3. Keep the **Compatibility** renderer unless a dedicated Vulkan QA pass is done on Deck + Windows.
4. Add Steam Input glyphs on top of the existing keyboard/gamepad flow.
5. Replace the placeholder SVG icon with a Steam capsule set.

## Project layout

- `project.godot` — Godot 4.3, 1280×720, `gl_compatibility`
- `autoload/` — game data, campaign state, save/load
- `scripts/` — title, creation, seamless tile world, dialogue, HUD
- `assets/tiles/`, `assets/sprites/`, `assets/icons/` — 94 concept-art PNGs
- `tests/smoke_test.gd` — headless Character Creation → tile roam → same-grid combat → injury → save/load
- `.github/workflows/build-windows.yml` — pinned Godot 4.3 Windows export
