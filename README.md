# Imperia Ultima: Rise of Grelok

Playable vertical slice of a **Godot 4.3** single-player turn-based sci-fi RPG. Target platforms: **Steam (Windows x86_64)** and immediate Android playtesting through **GameNative → Add Custom Game**.

Pinned engine: **Godot 4.3.stable** (`4.3.stable.official`). Renderer: **Compatibility / `gl_compatibility`** so the Windows build runs under GameNative Proton + FEX/Box64 and on Windows PCs / Steam Deck without Vulkan driver crashes.

## Play the slice

1. **Title** — New Campaign, Continue, Quit.
2. **Character Creation** — name your spacer and pick exactly **two** starting skills (50.0 each). Starter kit updates live.
3. **Imperial Space Station** — click or focus a substation:
   - **Center Plaza:** skill trainers (0–30), Imperium Bank, Command Quest Board
   - **Trade:** weapons, armor, electromancy, med-tech; high-tier sets show concept art
   - **Hangar:** shuttle to the Arid Frontier, shipwright, personal hangar
   - **Housing:** apartment vendor, rest buff, overflow storage
   - **Entertainment:** 1v1 arena wagers, Spaceport Lounge
4. **Arid Frontier** — Landing Pad, Sandstone Bazaar, Scrap Canyon, Relay Outpost, Grelok's Citadel.
5. **Turn-based combat** — Attack, Electromancy (wand/staff required), Skills, Items, Guard, Retreat.

Skills use Ultima-style fractional gains (`+0.1` to `+0.5`), **100.0** per skill, **700.0** total.

Saves write to `user://savegame.json` (auto-save plus Menu → Manual Save).

### Controls

| Action | Mouse / touch | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Activate | Click / tap | Enter / Space | A |
| Move focus | — | Tab / arrows | D-pad / stick |
| Back / menu | Menu button | Esc | Start / B |
| Pack | Pack | I | X |
| Skills | Skills | K | Y |

Base resolution **1280×720**, stretch mode `canvas_items`, aspect `expand`.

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

Touch taps work on every menu. A Bluetooth pad or GameNative's on-screen controls can drive focus + confirm.

## Local Godot 4.3 export (Windows)

Use **Godot 4.3.stable** only, matching CI:

```bash
# Import + sanity check
godot --headless --path . --import
godot --headless --path . --quit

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
4. Add Steam Input glyphs on top of the existing keyboard/gamepad focus flow.
5. Replace the placeholder SVG icon with a Steam capsule set.

## Project layout

- `project.godot` — Godot 4.3, 1280×720, `gl_compatibility`
- `autoload/` — game data, campaign state, save/load
- `scripts/` — title, creation, station hub, frontier, combat, HUD
- `assets/art/` — approved concept art used as portraits, hub map, gear cards, and battle backdrops
- `.github/workflows/build-windows.yml` — pinned Godot 4.3 Windows export
