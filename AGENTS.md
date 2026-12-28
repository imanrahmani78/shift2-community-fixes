# Guide for AI agents

This project improves the PC game *Shift 2 Unleashed* (2011). It holds scripts and settings only. The improved files are built on the
user's PC from their own copy of the game. People should read [README.md](README.md); this file tells an agent how to install, check, change and undo things safely.

## Rules

1. **Ask the user before** installing, undoing, downloading, or starting or closing the game. Say what will change. Agreement to one step is not agreement to the next.
2. **The game must be closed** for Install and Undo. The scripts check this; never end the game's process yourself.
3. **Windows shows a permission prompt** (UAC) when the game is in Program Files. Only the user can approve it. Tell them it is coming.
4. **Never delete `work\originals` or `work\options`.** They are the only backups of the user's game files.
5. **Never delete `work\fast`, or any folder containing links, recursively.** Its subfolders are junctions to the real game, so the real game could be deleted. Use `.\Fast.ps1 -Remove`.
6. **Never commit or upload game files**: no `.bff`, `.toc`, `.dds`, `.exe`, `.dll`, and no original or enlarged pictures. `work/` is ignored by git; keep it so.
7. Do not work around copy protection. If the 4 GB copy does not start, use the normal game.
8. Do not invent setting names or values. Look in the game's own file first, and write the original value in a comment.
9. Report only what you checked. "Built" is not "installed", and "installed" is not "works in the game": only the user can see that.

## Install for a user

Use Windows PowerShell 5.1 (`powershell.exe`), not PowerShell 7. Start with a check, which changes nothing:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Setup.ps1 -Check
```

Then ask which version they want:

| Mode | Contains | Time | Free space |
|---|---|---|---|
| `Basic` | All default fixes, pictures enlarged with a filter | Minutes, no downloads | 3 GB |
| `HD` | Basic plus AI pictures for menus, HUD, dials, cars, drivers | About an hour or more | 10 GB |
| `Full` | HD plus tracks and liveries | Several hours | 25 GB |

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Setup.ps1 -Mode HD -Fast -Yes
```

- `-Yes` answers every question, including installing Python with winget and accepting its terms. Use it only after the user agreed to that.
- `-Fast` also makes the DXVK + 4 GB version, started with `PlayFast.bat`. `Shortcut.ps1` makes a desktop icon that starts the game and the tuner together; F9 only works while the tuner runs.
- `-Game "D:\path"` if the game is not found. `-NoInstall` builds without installing.
- HD and Full take longer than most agent command limits. Run them in the background and wait for the end; do not start a second one.
- If it stops, run the same command again. Finished pictures are kept.

What gets downloaded, and only for HD, Full or `-Fast`: Python 3.13 (winget, if missing), the packages in `ai/requirements.txt` (pypi.org), the Real-ESRGAN model and
DXVK 3.2.1 (both from their GitHub releases). The model and DXVK are checked against a fixed SHA-256.

## Check, change and undo

```powershell
.\Shift2Fix.ps1 -Action Status                       # default parts; add -Part for others
.\Shift2Fix.ps1 -Action Build   -Part hud            # writes only to work\new
.\Shift2Fix.ps1 -Action Install -Part hud,effects    # build, back up, install, verify
.\Shift2Fix.ps1 -Action Undo    -Part effects        # one part
.\Shift2Fix.ps1 -Action Undo    -All                 # everything, same as Undo.bat
```

- **Default parts:** `menus menuart prompts hud view cars contact effects controller`
- **AI pictures only:** `interiors bodies liveries tracks`. Empty until `ai\Upscale3D.ps1` has run. Install `contact`, `hud` and `menuart` with them, because some of their packs also hold cars, drivers and vinyls.
- **Extra options:** `colour sound rivals`. One per command, and only after the default parts: an option is built on top of what is installed and keeps its own backup in `work\options`. If `prompts` is installed again, install `sound` again too, since both change `BOOTFLOW.bff`.
- Several parts in one command from outside PowerShell need `-Command`, not `-File`: `powershell -Command "& '.\Shift2Fix.ps1' -Action Status -Part hud,effects"`.
- Every pack must report `bad 0`. A failed check stops the run before anything is installed. The log is `work\log.txt`.

## Files

| Path | Purpose |
|---|---|
| `Setup.ps1` | One-step setup; calls the scripts below |
| `Shift2Fix.ps1` | Builds, installs, undoes, shows status |
| `fixes.psd1` | Every value and which pack it belongs to. Most changes only need this file |
| `Fast.ps1` | DXVK + 4 GB copy in `work\fast` |
| `START HERE.bat`, `Window.ps1`, `src/Read-Progress.ps1` | Setup window for people. Runs `Setup.ps1 -Yes` with the chosen options and reads its output, so keep the `== title` and `shard n: a/b after Ns` lines as they are |
| `src/LiveButtons.cs` | Keyboard or Xbox prompts by last used device. Moves the picture position of menu buttons in memory. `Keys` and `KeyTags` in `fixes.psd1` list the slots; tags and the element marker belong to program version 1.02 |
| `Tuner.ps1`, `src/Tuner.cs` | Borderless window and live camera tuner. Changes the running game's memory, never its files |
| `ai/Upscale.ps1`, `upscale.py`, `repaint.py` | AI pictures for menus, HUD, dials; real flags and track logos |
| `ai/Upscale3D.ps1`, `upscale3d.py` | AI pictures for cars, drivers, tracks, liveries. `-ListOnly` counts them, `-Limit 50` is a quick test |
| `src/Bff.cs` | Reads packs and DDS pictures. Format: `docs/FORMAT.md` |
| `src/Upscale.cs` | Enlarges, saves and rebuilds packs, and checks the result |
| `tests/Test.ps1` | Tests; need no game files |
| `work/` | Everything made on this PC: backups, built packs, pictures, downloads |

## Facts that are easy to get wrong

- The game reads its folder from the registry. A copied game folder still loads the packs of the **installed** game, so a copy is not a safe place to test packs. To test the scripts, use `-Game` with a copied folder and look at the files, not the game.
- Loose files beside the packs are ignored while the packs exist.
- Building always starts from the backups in `work\originals`, never from an already changed pack.
- `DirPaks.toc`, `GuiPaks.toc` and `VehicleLiveries.toc` repeat the file lists of some packs and must match them. Only one part may own each of these files (`Index` in `fixes.psd1`).
- Packs with group lists must update their group sizes and stay under the game's 16 MB loading buffer (see docs/FORMAT.md). Enlarged career posters previously froze until group sizes and LZX compression were fixed.
- The game is a 32-bit program: 2 GB of memory by default, 4 GB at most. Larger pictures use that up. Measure before enlarging more.
- With Windows scaling above 100%, the game runs at a lower resolution and looks blurry unless it is started with `__COMPAT_LAYER=HighDpiAware`. `Tuner.ps1 -Play` does this.
- Shine, bump and mask maps (`_spec`, `_nm` and similar) are never enlarged with AI. Only colour pictures are.
- DLSS and RTX Remix do not fit this game's DirectX 9 shaders.

## Before you commit

1. Run `powershell -NoProfile -ExecutionPolicy Bypass -File tests\Test.ps1`. It must end with `All passed`.
2. Check the staged files: no game files, no pictures except `assets/flags`, `assets/xbox` and `assets/keys`, no user names, e-mail addresses or local paths.
3. Save scripts that contain non-English characters as UTF-8 with BOM, or PowerShell 5.1 misreads them. C# must compile as C# 5.
4. Update README.md when a part or value changes, and say what was tested in the game and what was not.