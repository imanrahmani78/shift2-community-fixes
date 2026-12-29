<#
One-step setup: checks the PC, downloads what is missing, builds the improved files from your own game and installs them with backups.
  .\Setup.ps1                  asks what you want
  .\Setup.ps1 -Mode Basic      the fixes with the built-in sharpening filter. A few minutes, no downloads
  .\Setup.ps1 -Mode HD         plus AI pictures for menus, HUD, dials, cars, interiors and drivers. Allow about an hour, or several on a slower PC
  .\Setup.ps1 -Mode Full       plus tracks and liveries. Allow several hours
  .\Setup.ps1 -Check           only shows what is there and what is missing
Add -Options colour,sound,rivals,driving (the recommended combo, installed by default; use -Options none for base fixes only), -Shortcut for a desktop icon. For buttons instead of commands, use "START HERE.bat".
Add -Fast for the DXVK + 4 GB version (see Fast.ps1), -Yes to answer yes to every question. Safe to run again: finished pictures are kept.
No special graphics card is needed.
#>
param([ValidateSet('Basic','HD','Full')][string]$Mode, [string]$Game, [switch]$Fast, [switch]$Yes, [switch]$Check, [switch]$NoInstall, [int]$Limit,
      [ValidateSet('none','colour','sound','rivals','carfixes','driving')][string[]]$Options = @('colour','sound','rivals','driving'), [switch]$Shortcut)
$ErrorActionPreference = 'Stop'; . "$PSScriptRoot\src\Find-Game.ps1"; . "$PSScriptRoot\src\Find-Python.ps1"
function Confirm-Step([string]$q) { if ($Yes) { return $true }; (Read-Host "$q [y/n]") -match '^\s*y' }
# Each step runs on its own, so a failure stops the setup before anything is installed
function Invoke-Step([string]$title, [string]$file, [string]$with) {
    Write-Host "`n== $title" -ForegroundColor Cyan
    & powershell -NoProfile -ExecutionPolicy Bypass -Command "& '$("$PSScriptRoot\$file" -replace "'","''")' $with; if (`$null -ne `$LASTEXITCODE) { exit `$LASTEXITCODE }"; if ($LASTEXITCODE) { throw "$title did not finish. See the messages above; you can run Setup again to continue." } }
try {
    if ($PSVersionTable.PSVersion.Major -ne 5) { throw 'Please run this in Windows PowerShell 5.1 (powershell.exe), or double-click Setup.bat.' }
    if ($Options -contains 'carfixes' -and $Options -contains 'driving') { throw 'Choose either carfixes or driving, not both.' }
    if (!$Game) { $Game = Find-Game }; if (!$Game -or !(Test-Path -LiteralPath "$Game\Pakfiles\MenuTextures.bff")) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }; $Game = $Game.TrimEnd('\')
    $free = [int]((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($PSScriptRoot))).AvailableFreeSpace / 1GB); $python = Find-Python; $ready = (Test-Path -LiteralPath "$PSScriptRoot\work\ai\venv\Scripts\python.exe") -and (Test-Path -LiteralPath "$PSScriptRoot\work\ai\models\realesr-general-x4v3.pth")
    "Game:        $Game"; "Free space:  $free GB"; "Python:      $(if ($python) { $python } else { 'not found (needed for HD and Full)' })"; "AI tools:    $(if ($ready) { 'installed' } else { 'not installed yet' })"
    $physx = ((Test-Path -LiteralPath "${env:ProgramFiles(x86)}\NVIDIA Corporation\PhysX\Common\PhysXLoader.dll") -or (Test-Path -LiteralPath "$env:SystemRoot\SysWOW64\PhysXLoader.dll")) -and [bool](Get-ChildItem -LiteralPath "${env:ProgramFiles(x86)}\NVIDIA Corporation\PhysX\Engine" -Directory -Filter 'v2.8*' -ErrorAction SilentlyContinue)
    "Vulkan:      $(if (Test-Path -LiteralPath "$env:SystemRoot\SysWOW64\vulkan-1.dll") { 'available' } else { 'missing (needed for the fast version)' })"; "PhysX 2.8:   $(if ($physx) { 'installed' } else { 'missing (install NVIDIA PhysX Legacy if Career mode crashes on Windows 10/11)' })"; "Game running: $(if (Get-Process shift2u -ErrorAction SilentlyContinue) { 'yes, close it before installing' } else { 'no' })"
    if ($Check) { exit 0 }
    if (!$Mode) { Write-Host "`n1  Basic  fixes and sharpening, a few minutes`n2  HD     plus AI pictures for menus and cars, about an hour or more`n3  Full   plus tracks and liveries, several hours"; $Mode = switch (Read-Host 'Choose 1, 2 or 3') { '1' { 'Basic' } '2' { 'HD' } '3' { 'Full' } default { throw 'Nothing chosen.' } }
        if (!$Fast) { $Fast = Confirm-Step 'Also make the faster version (downloads DXVK, 18 MB)?' } }
    $need = @{ Basic = 3; HD = 10; Full = 25 }[$Mode]; if ($free -lt $need) { throw "$Mode needs about $need GB of free space here." }
    if (Get-Process shift2u -ErrorAction SilentlyContinue) { throw 'Shift 2 is running. Close it first.' }
    $g = "-Game '$($Game -replace "'","''")'"; $parts = 'menus,menuart,prompts,hud,view,cars,contact,effects,controller'
    if ($Mode -ne 'Basic') {
        if (!$ready) {
            if (!$python) {
                if (!(Get-Command winget -ErrorAction SilentlyContinue)) { throw 'Install Python 3.13 (64-bit) from https://www.python.org/downloads/ and run Setup again.' }
                if (!(Confirm-Step 'Python is missing. Install Python 3.13 with winget, for this user only, and accept its licence and the winget source terms?')) { throw 'Python is needed for the AI pictures. Basic works without it.' }
                & winget install --id Python.Python.3.13 --exact --scope user --source winget --accept-package-agreements --accept-source-agreements
                if (!(Find-Python)) { throw 'Python was not found after installing it. Close this window and run Setup again.' } }
            if (!(Confirm-Step 'Download the AI tools into work\ai (about 1 GB on disk)?')) { throw 'The AI tools are needed for HD and Full. Basic works without them.' }
            Invoke-Step 'AI tools' 'ai\Upscale.ps1' '-Setup' }
        Invoke-Step 'Menus, HUD and dials' 'ai\Upscale.ps1' $g
        $p3 = if ($Mode -eq 'Full') { 'interiors,bodies,liveries,tracks' } else { 'interiors,bodies' }; $parts += ",$p3"
        Invoke-Step "Cars$(if ($Mode -eq 'Full') { ', tracks and liveries' })" 'ai\Upscale3D.ps1' "$g -Part $p3$(if ($Limit) { " -Limit $Limit" })" }
    if ($Fast) { Invoke-Step 'Faster version' 'Fast.ps1' $g }
    if ($NoInstall) { Invoke-Step 'Building, without installing' 'Shift2Fix.ps1' "-Action Build -Part $parts $g"; "`nBuilt in work\new. Nothing was installed."; exit 0 }
    Invoke-Step 'Building and installing (Windows asks for permission)' 'Shift2Fix.ps1' "-Action Install -Part $parts -Then $($Options -join ',') $g"
    if ($Shortcut) { Invoke-Step 'Desktop icon' 'Shortcut.ps1' $g }
    "`nDone. Start the game as usual, or with Play.bat$(if ($Fast) { ' or PlayFast.bat' }). Undo.bat puts everything back. Keep the work folder: it holds your original files."; exit 0
} catch { Write-Host "`n$($_.Exception.Message)" -ForegroundColor Yellow; exit 1 }