# Contributing to Shift 2 Unleashed Community Fixes

Thanks for helping modernize *Shift 2 Unleashed* (2011) on PC! This project is open source and collects scripts, settings, and verified values only — every improved pack is built locally on each player's PC from their own copy of the game.

## Easiest ways to help right now

- **Test reports:** Try the fixes on **Steam** or **disc** editions, different resolutions/GPUs, and share what worked or broke using the [Bug or test report](.github/ISSUE_TEMPLATE/bug_report.md) template.
- **In-game checks:** Verify tracks beyond Nürburgring, compressed liveries (e.g. Audi RS4, Toyota Supra), full 42-car grids, and wheel/gamepad steering feel.
- **Verified fixes:** Suggest clearly documented XML/data fixes (with original values and where they live) using the [Fix or feature idea](.github/ISSUE_TEMPLATE/feature_request.md) template.
- **Docs & screenshots:** Clear before/after screenshots and plain-language setup tips are always welcome.

## Strict project rules

1. **No game files or copyrighted assets in PRs:** Never commit `.bff`, `.toc`, `.dds`, `.exe`, `.dll`, original or enlarged EA artwork, or decoded/decompiled game code. `work/` is ignored by git — keep it that way.
2. **No personal info:** Don't commit usernames, e-mail addresses, or local machine paths.
3. **Never guess setting names or values:** Always inspect the game's own file first and write the original value in a comment.
4. **Leave copy protection alone:** We do not crack, bypass, or replace `shift2u.exe`.

## Where things live

| Path | Purpose |
|---|---|
| `fixes.psd1` | Most settings, texture rules, controller presets, and pack mappings |
| `community.txt` | Car fix and handling values (numbers only, credited to the Unofficial Community Patch) |
| `Shift2Fix.ps1` | Builds, checks, backs up, installs, and undoes fixes |
| `Setup.ps1`, `Window.ps1`, `START HERE.bat` | One-step command-line and GUI installers |
| `Tuner.ps1`, `src/Tuner.cs`, `src/LiveButtons.cs` | Borderless fullscreen, live F9 camera/driving window, and dynamic button prompts |
| `Fast.ps1` | Optional 4 GB + DXVK setup (`work\fast`) |
| `docs/FORMAT.md` | BFF pack format, group size rules, and LZX notes |
| `tests/Test.ps1` | Self-contained unit tests (no game files needed) |

## Technical rules & checks

- **PowerShell:** Target **Windows PowerShell 5.1** (`powershell.exe`), not PowerShell 7. Save `.ps1` files that contain non-ASCII characters as **UTF-8 with BOM**.
- **C#:** Keep `src/*.cs` compatible with **C# 5** (compiled at runtime by `Add-Type`).
- **Keep backups & undo safe:** Every new part or option must build from originals, verify `bad 0` on packs, and restore cleanly on `-Action Undo`.
- **Run tests before opening a PR:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tests\Test.ps1
  ```
  It must end with `All passed`.

## Credits & licence

Code in this repository is licensed under the [MIT licence](LICENSE). Community patch credits are listed in [README.md](README.md#credits-and-licence).
