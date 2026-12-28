# Shift 2 Unleashed Community Fixes

Sharper menus and HUD, thicker tyre smoke and more responsive gamepad steering for the PC version of
*Shift 2 Unleashed* (2011).

**This project contains no game files.** The tool reads your own installed copy, builds the improved files on your
PC and keeps a backup of every original. Please don't upload the generated packs or enlarged pictures: they contain EA's artwork.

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
| `menuart` | Track-select pictures and small manufacturer logos rebuilt from larger versions already in the game. Track and big manufacturer logos, badges, car, wheel and mode pictures enlarged 2x to 4x. Posters stay original: enlarged career posters freeze the game while loading |
| `prompts` | Xbox Series button icons instead of Xbox 360 ones, crisper text edges and corrected letter spacing. `menus`, `menuart`, `hud` and `view` hold copies of the same buttons and fonts, so install them together |
| `view` | No blur near the car at speed, less blur in helmet view and after crashes. Head movement in helmet view cut by more than half. Reflections reach 400 m instead of 100 m; mirrors, reflections and wet roads show more detailed models. Also holds the in-race buttons and text |
| `cars` | Detailed car models stay visible to 100 m instead of about 10 m, and wheels no longer disappear at about 60 m. Costs performance with many cars |
| `hud` | HUD icons, start lights and telemetry enlarged 4x. Dials of all cars enlarged 2x or 4x, digital display fonts 4x, and digital displays drawn at three times the size inside the game |
| `contact` | 42 cars use a collision setting that can make cars stick together on contact. They now use the same value as the other 81 |
| `effects` | Tyre smoke: 1.5x particles, 1.4x emission rate, 1.3x life, 1.25x opacity. Sharper smoke, dust, spark and tarmac skid textures. The cockpit drift smoke settings are unchanged |
| `controller` | "Custom" gamepad preset: steering dampening off, stick deadzone 32.5% to 10%, higher sensitivity, less steering reduction at speed |

By default, enlarging uses a sharpened bicubic filter. For smoother dials and pictures, use the optional AI step below.

## Optional: AI pictures and real flags

This enlarges the gauges, HUD and menu pictures from your own game with [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN), matched to the original colours.
It also redraws the country flags from real ones, and puts the game's large track logos on most track badges. It needs Python 3.12 or newer, about 1 GB of disk space and no special graphics card.

```powershell
powershell -ExecutionPolicy Bypass -File ai\Upscale.ps1 -Setup
```

```powershell
powershell -ExecutionPolicy Bypass -File ai\Upscale.ps1
```

Then run `Install.bat`. The second command took roughly ten minutes on the PC it was made on. To go back to the filter, delete `work\ai\up` and install again.

## Use

1. Download this project, extract it to a normal folder such as Documents, and close the game.
2. Double-click `Install.bat` and approve the admin prompt.
3. For the controller part, pick another preset in the game's controller menu, then pick **Custom** again.

`Undo.bat` puts everything back. Keep the `work` folder: it holds your original files.

To choose parts or point to the game folder:

```powershell
.\Shift2Fix.ps1 -Action Install -Part hud,effects
.\Shift2Fix.ps1 -Action Undo -Part effects
.\Shift2Fix.ps1 -Action Status -Game "D:\Games\SHIFT 2 UNLEASHED"
```

Needs Windows PowerShell 5.1, which Windows 10 and 11 include. Nothing else is downloaded or installed, unless you use the optional AI step.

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

- The tuner works on the running game's memory and never changes game files. Your last tuner settings are applied each time you use it.
- The first run of `Play.bat` turns on the game's own windowed mode in `graphicsconfig.xml`; the tuner then removes the frame and fills the screen. The first version of that file is kept in `work`.
- To go back to fullscreen, close the game, open `Tuner.bat` and click **Borderless: on**.
- `Tuner.bat` opens only the tuner, for a game that is already running.
- These settings can't be rows in the game's own menus: each row calls a function inside the EXE, and there is none for the camera.

Camera tuning was confirmed in the game with the EA edition. Borderless and `Play.bat` have only been tested outside the game so far.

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

The [Unofficial Community Patch](https://github.com/ermo/s2u_ucp) and its extraction script helped confirm the pack
format, and its changelog pointed to the collision setting. The code here is a separate implementation, under the [MIT licence](LICENSE).

Button icons are based on [Xbox Series Button Icons and Controls](https://zacksly.itch.io) by Zacksly, licensed under
[CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). The tool tints and resizes them and adds a dark background.

Flags in `assets/flags` are public domain, from [flagcdn.com](https://flagcdn.com). The optional AI step downloads the Real-ESRGAN general model (BSD 3-Clause) and uses
[Spandrel](https://github.com/chaiNNer-org/spandrel) and PyTorch; none of them are included here.

Not affiliated with or endorsed by Electronic Arts or Slightly Mad Studios. Trademarks belong to their owners.
