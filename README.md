# Shift 2 Unleashed Community Fixes

Sharper menus and HUD, thicker tyre smoke and more responsive gamepad steering for the PC version of
*Shift 2 Unleashed* (2011).

**This project contains no game files.** The tool reads your own installed copy, builds the improved files on your
PC and keeps a backup of every original. Please don't upload the generated packs or enlarged pictures: they contain EA's artwork.

## Install in 4 steps

You need Windows 10 or 11 and Shift 2 Unleashed installed. No typing and no technical knowledge needed.

1. **[Download the ZIP](https://github.com/imanrahmani78/shift2-community-fixes/archive/refs/heads/main.zip).**
2. **Right-click the ZIP and choose "Extract All".** Pick a place where it can stay, such as Documents. It keeps your original game files, so don't delete it later.
3. **Open the new folder and double-click `START HERE`.** If Windows shows "Windows protected your PC", click **More info**, then **Run anyway**. Windows shows this for small projects it doesn't know.
4. **Choose what you want and click Install.** Near the end Windows asks for permission: click **Yes**.

| Choice | What you get | Time |
|---|---|---|
| Recommended | Sharper menus, dials, cars and interiors, new button icons, less blur, more smoke | An hour or more, by itself |
| Quick | The same fixes with simpler sharpening and no car pictures | A few minutes |
| Everything | Recommended, plus race liveries and tracks (new, less tested) | Several hours |

You can stop and continue later: finished pictures are kept.

**Playing:** use the new **SHIFT 2 UNLEASHED** icon on your desktop, or click **Play**. In the game, press **F9** for the settings window.
With a gamepad, open the game's controller menu once, pick another preset and then pick **Custom**.

**Changed your mind?** Open `START HERE` and click **Undo everything**. Your saved games are not touched.

### If something goes wrong

| Problem | What to do |
|---|---|
| "Shift 2 was not found" | Click **Choose the game folder** and pick the folder that holds `shift2u.exe` |
| "Shift 2 is running" | Close the game, then click the button again |
| It stopped halfway | Click **Install** again. It continues where it stopped |
| F9 does nothing | Start the game with the desktop icon or **Play**, not from the EA app or Steam |
| The game does not start with the desktop icon | Start the game the way you always did. All picture fixes still work there |
| Something looks wrong in the game | Click **Undo everything**, then [tell us](https://github.com/imanrahmani78/shift2-community-fixes/issues) what you saw |

Everything below is extra detail.

> Status: early. Played briefly on one PC (EA edition, 4K). Steam and disc editions are untested.

## Base: NFS Shift 2 "Patch 1.2" by Kore

This project was built and tested on top of [NFS Shift 2 "Patch 1.2"](https://nfsmods.xyz/mod/4128) by **Kore**, a large community overhaul of car
physics, upgrades and AI. All credit for that patch goes to Kore and its contributors.

- [Download Patch 1.2 directly (.rar, 42 MB)](https://nfsmods.xyz/uploads/mods/4128/5abbe1-0C%20Need%20For%20Speed%20Shift%202%20Patch%201.2.rar)
- [Mod page](https://nfsmods.xyz/mod/4128), for newer versions and its installation instructions

To check that a copy is the same file this project was tested with:

- Name: `5abbe1-0C Need For Speed Shift 2 Patch 1.2.rar`
- Size: 44,504,832 bytes
- SHA-256: `E8973E21A39422AB4AB253248A4896C11CE4B1ED2C606F9D43FE6F4EA0A16994`

The patch is not included here, and none of the packs this tool changes come from it. Its page says it needs the
[Unofficial Community Patch](https://github.com/ermo/s2u_ucp/wiki), which unpacks the game. These fixes were tested on a game that
still uses the original packs, **not** on an unpacked one, where some of them may have no effect.

## What it changes

| Part | Change |
|---|---|
| `menus` | Icons, new button prompts, flags enlarged 4x; upgrade pictures, car pictures and series logos 2x |
| `menuart` | Track-select pictures and small manufacturer logos rebuilt from larger versions already in the game. Track and big manufacturer logos, badges, car, wheel and mode pictures enlarged 2x to 4x. Enlarged packs keep their group sizes updated and compressed under the 16 MB loading buffer so loading never freezes (career posters confirmed loading in the game) |
| `prompts` | Xbox Series button icons instead of Xbox 360 ones, crisper text edges, corrected letter spacing, and skippable career and intro videos (`AllowVideoSkip = 1`). `menus`, `menuart`, `hud` and `view` hold copies of the same buttons and fonts, so install them together |
| `view` | No blur near the car at speed, less blur in helmet view and after crashes. Head movement in helmet view cut by more than half. Reflections reach 400 m instead of 100 m; mirrors, reflections and wet roads show more detailed models; all 5 driving cameras update all 6 car-reflection faces every frame. Also holds the in-race buttons and text |
| `cars` | Detailed car models stay visible to 100 m instead of about 10 m, and wheels no longer disappear at about 60 m. Costs performance with many cars |
| `hud` | HUD icons, start lights and telemetry enlarged 4x. Dials of all cars enlarged 2x or 4x, digital display fonts 4x, and digital displays drawn at three times the size inside the game |
| `contact` | 42 cars use a collision setting that can make cars stick together on contact. They now use the same value as the other 81 |
| `effects` | Tyre smoke: 1.5x particles, 1.4x emission rate, 1.3x life, 1.25x opacity. Sharper smoke, dust, spark and tarmac skid textures. The cockpit drift smoke settings are unchanged |
| `controller` | "Custom" gamepad preset: steering dampening off, stick deadzone 32.5% to 10%, higher sensitivity, less steering reduction at speed |

By default, enlarging uses a sharpened bicubic filter. For smoother dials and pictures, use the AI step below.

AI pictures add these parts:

| Part | Change |
|---|---|
| `interiors`, `bodies` | Car interiors, lit dials, body details, drivers, fabrics and vinyls enlarged 2x |
| `liveries`, `tracks` | Race liveries and trackside surfaces enlarged 2x. Nürburgring confirmed loading; other tracks, the 13 compressed liveries and a full 42-car grid are not tested in the game yet |

Recommended extra options (enabled by default in `START HERE` and `Setup.ps1`; uncheck any you don't want or pass `-Options` to `Setup.ps1`, e.g. `-Options none` for base fixes only):

| Option | Change |
|---|---|
| `colour` | Slightly deeper shadows and about 10% richer colours, with a filter the game has but never switches on. It is applied before the HUD is drawn |
| `sound` | No muffling in helmet view, own engine a little louder, rivals clearly louder, 6 rival engines at once instead of 4, and clearer tyre, road, kerb and wind audio (`carsoundconfig.xml` and `surfacesoundconfig.xml`). Updated audio settings not tested in the game yet |
| `rivals` | The game no longer changes the rivals' skill depending on your results, quick races award cash and XP, and replayed career races still earn XP. Not tested in the game yet |
| `carfixes` | Clear car data mistakes (missing values, asymmetric front suspension arms, typos) across 154 cars. Optional alternative to `driving` |
| `driving` | `carfixes` plus handling changes from the community patch. On by default in `START HERE` and `Setup.ps1`; switchable back to Original or `carfixes` anytime in F9. Install and F9 switch confirmed working on the EA edition |

```powershell
powershell -ExecutionPolicy Bypass -File Shift2Fix.ps1 -Action Install -Part colour
```
## Optional: AI pictures and real flags

**Recommended** and **Everything** do this for you. The tool enlarges pictures from your own game with [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN), matched to the original colours,
redraws the country flags from real ones, and puts the game's large track logos on most track badges. It runs on the processor, so no special graphics card is needed.

The method for each kind of surface was chosen by shrinking the game's own pictures, enlarging them again and comparing them with the originals: AI for liveries, vinyls and
lit dials; half AI and half sharpened original for interiors, drivers, car parts and trackside objects; a softer mix for grass, tarmac and gravel; the filter for fabrics.

To go back to the filter, delete `work\ai\up` and `work\ai\up3d` and install again.

## Optional: faster version

**Smoother performance** makes a copy of the game's program files that uses [DXVK](https://github.com/doitsujin/dxvk) and may use 4 GB of memory instead of 2.
Start it with `PlayFast.bat`, or run `.\Shortcut.ps1` for a desktop icon that starts the game together with the live tuner. It uses your installed game's data and saves, enables 16× anisotropic filtering in `dxvk.conf` for sharper roads at steep angles, and leaves the installed program as it is.
It worked on the one PC it was tried on (EA edition, RTX 4070). `.\Fast.ps1 -Remove` deletes it.

## With commands instead of buttons

`Setup.bat` asks the same questions in a text window, `Install.bat` installs only the default parts, and `Undo.bat` puts everything back.
Using an AI agent? Point it to [AGENTS.md](AGENTS.md).

To choose parts or point to the game folder:

```powershell
.\Shift2Fix.ps1 -Action Install -Part hud,effects
.\Shift2Fix.ps1 -Action Undo -Part effects
.\Shift2Fix.ps1 -Action Status -Game "D:\Games\SHIFT 2 UNLEASHED"
```

Needs Windows PowerShell 5.1, which Windows 10 and 11 include. Basic downloads nothing. HD, Full and the faster version download the tools listed in [AGENTS.md](AGENTS.md).

## Borderless and live tuning

Double-click `Play.bat` to start the game in borderless fullscreen with the camera tuner ready in the background. The tuner stays hidden
until you press F9 and closes with the game. It changes the helmet and cockpit cameras while you drive: helmet frame, seat position, view tilt, head movement, crash shake, speed
shake and field of view, with presets.

| Key | Action |
|---|---|
| F6 | Next setting |
| F7 / F8 | Less / more |
| F9 | Show or hide the window |
| F10 | Next preset |

- The tuner works on the running game's memory and never changes game files. Fresh installs default to the **Steady** camera preset; your last tuner settings are applied each time you use it.
- The first run of `Play.bat` turns on the game's own windowed mode in `graphicsconfig.xml`; the tuner then removes the frame and fills the screen. The first version of that file is kept in `work`.
- To go back to fullscreen, close the game, open `Tuner.bat` and click **Borderless: on**.
- `Tuner.bat` opens only the tuner, for a game that is already running.
- **Keyboard or Xbox buttons:** while the tuner runs, the menus show keyboard keys after you use the keyboard or mouse, and Xbox buttons after you use the pad. Without the tuner they always show Xbox buttons. The Autolog button has no key icon yet.
- **Driving choice:** the F9 window includes a **Driving** row (**Original** / **Car fixes** / **Community driving**) showing which option is active. `START HERE` and `Setup.ps1` install **Community driving** by default. When you pick a different option, your choice is saved and applied automatically after you close the game (Windows asks for permission), or right away with **Apply now** if the game is already closed. Confirmed working on the EA edition.
- These settings can't be rows in the game's own menus: each row calls a function inside the EXE, and there is none for the camera.

Camera tuning was confirmed in the game with the EA edition. Borderless works in the game too.

## Good to know

- Repairing or updating the game restores the original files. After a repair, just install again. Never delete `work` while the fixes are installed, or you lose the backups.
- If your game uses packs replaced by another mod, the tool stops when it can't find what it expects.
- Values are in `fixes.psd1`, so you can adjust the smoke or scaling and install again.
- A second copy of the game folder is not a separate game: the game finds its files through the install path in the Windows registry, so it always loads the installed copy. Test changes there, with `Undo.bat` at hand.
- Editing loose files under `vehicles\` has no effect while the original packs are present, because the game reads the packs.

## Contributing

Test reports are the most useful help: say which edition you have (EA, Steam or disc), your resolution, which parts you
installed, and what you saw. Run `tests\Test.ps1` before sending a change, and never commit game files.
The pack format is described in [docs/FORMAT.md](docs/FORMAT.md).

## Credits and licence

The [Unofficial Community Patch](https://github.com/ermo/s2u_ucp) (matt2380, JDougNY, ermo, pez2k and contributors) and its extraction script helped confirm the pack
format, and its changelog pointed to the collision setting. The car fix and handling values in `community.txt`, as well as the skippable video, surface/wind audio and quick-race reward values, also come from that patch's research:
no files from the patch are included here, only values converted to the game's original tuning steps. The code here is a separate implementation, under the [MIT licence](LICENSE).

Keyboard icons are from [Input Prompts](https://kenney-assets.itch.io/input-prompts) by Kenney (CC0).
Button icons are based on [Xbox Series Button Icons and Controls](https://zacksly.itch.io) by Zacksly, licensed under
[CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). The tool tints and resizes them and adds a dark background.

Flags in `assets/flags` are public domain, from [flagcdn.com](https://flagcdn.com). The optional AI step downloads the Real-ESRGAN general model (BSD 3-Clause) and uses
[Spandrel](https://github.com/chaiNNer-org/spandrel) and PyTorch; none of them are included here.

Not affiliated with or endorsed by Electronic Arts or Slightly Mad Studios. Trademarks belong to their owners.
