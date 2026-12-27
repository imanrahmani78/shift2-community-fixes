# Shift 2 Unleashed Community Fixes

Sharper menus and HUD, thicker tyre smoke and more responsive gamepad steering for the PC version of
*Shift 2 Unleashed* (2011).

**This project contains no game files.** The tool reads your own installed copy, builds the improved files on your
PC and keeps a backup of every original. Please don't upload the generated packs: they contain EA's artwork.

> Status: early. The files are built and checked automatically, but in-game testing has only just started.

## What it changes

| Part | Change |
|---|---|
| `menus` | Icons, button prompts and flags enlarged 4x; upgrade pictures, car pictures and series logos 2x |
| `menuart` | Track-select pictures and small manufacturer logos rebuilt from larger versions already in the game. Track and big manufacturer logos, posters, badges, car, wheel and mode pictures enlarged 2x to 4x |
| `hud` | HUD icons, start lights, telemetry and three gauge sets (generic, Nissan GT-R, VW Scirocco) enlarged 4x |
| `effects` | Tyre smoke: 1.5x particles, 1.4x emission rate, 1.3x life, 1.25x opacity. Sharper smoke, dust, spark and tarmac skid textures. The cockpit drift smoke settings are unchanged |
| `controller` | "Custom" gamepad preset: steering dampening off, stick deadzone 32.5% to 10%, higher sensitivity, less steering reduction at speed |

Enlarging uses a sharpened bicubic filter, not AI. Edges get cleaner, but it can't invent detail that was never there.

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

Needs Windows PowerShell 5.1, which Windows 10 and 11 include. Nothing else is downloaded or installed.

## Good to know

- Repairing or updating the game restores the original files. After a repair, just install again. Never delete `work` while the fixes are installed, or you lose the backups.
- If your game uses packs replaced by another mod, the tool stops when it can't find what it expects.
- Values are in `fixes.psd1`, so you can adjust the smoke or scaling and install again.
- Editing loose files under `vehicles\` has no effect while the original packs are present, because the game reads the packs.

## Contributing

Test reports are the most useful help: say which edition you have (EA, Steam or disc), your resolution, which parts you
installed, and what you saw. Run `tests\Test.ps1` before sending a change, and never commit game files.
The pack format is described in [docs/FORMAT.md](docs/FORMAT.md).

## Credits and licence

The [Unofficial Community Patch](https://github.com/ermo/s2u_ucp) and its extraction script helped confirm the pack
format. The code here is a separate implementation, under the [MIT licence](LICENSE).

Not affiliated with or endorsed by Electronic Arts or Slightly Mad Studios. Trademarks belong to their owners.
