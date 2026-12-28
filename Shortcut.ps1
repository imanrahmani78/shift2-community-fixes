<#
Puts a "SHIFT 2 UNLEASHED" icon on the desktop. It starts the game borderless together with the live tuner, so F9 always works.
It starts the faster version when that has been made with Fast.ps1, otherwise the normal game.
  .\Shortcut.ps1            make it (run again after making or removing the faster version)
  .\Shortcut.ps1 -Remove    delete it
#>
param([string]$Game, [switch]$Remove)
$ErrorActionPreference = 'Stop'; . "$PSScriptRoot\src\Find-Game.ps1"
$file = Join-Path ([Environment]::GetFolderPath('Desktop')) 'SHIFT 2 UNLEASHED.lnk'; $tuner = "$PSScriptRoot\Tuner.ps1"; $shell = New-Object -ComObject WScript.Shell
# Never replace or delete a shortcut that this script did not make
if ((Test-Path -LiteralPath $file) -and !$shell.CreateShortcut($file).Arguments.Contains('Tuner.ps1')) { throw "$file belongs to something else. Rename it first." }
if ($Remove) { if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file; 'Removed.' } else { 'Nothing to remove.' }; return }
if (!$Game) { $Game = Find-Game }; if (!$Game) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }
$fast = "$PSScriptRoot\work\fast"; $which = 'normal game'; if (Test-Path -LiteralPath "$fast\shift2u.exe") { $Game = $fast; $which = 'faster version' }; $Game = $Game.TrimEnd('\')
$s = $shell.CreateShortcut($file); $s.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$tuner`" -Play -Game `"$Game`""
$s.WorkingDirectory = $PSScriptRoot; $s.IconLocation = "$Game\shift2u.exe,0"; $s.WindowStyle = 7; $s.Description = 'Shift 2 Unleashed with live tuning (F9)'; $s.Save()
"Made $file ($which)"