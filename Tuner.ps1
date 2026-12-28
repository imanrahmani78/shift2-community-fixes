# -Play starts the game borderless, keeps the window hidden until F9, and closes with the game.
# Live camera tuning window for a running SHIFT 2. Changes the running game only, never a game file.
param([string]$Game, [switch]$Play, [switch]$LoadOnly)
$ErrorActionPreference = 'Stop'
# Play.bat runs this without a window, so a problem has to be shown in a message
trap { if ($Play) { Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show("The live tuner (F9) could not start.`n`n$($_.Exception.Message)", 'Shift 2 community fixes') }; break }
. "$PSScriptRoot\src\Find-Game.ps1"; if (!$Game) { $Game = Find-Game }; if (!$Game) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }
Add-Type -ReferencedAssemblies System.Drawing -Path "$PSScriptRoot\src\Bff.cs", "$PSScriptRoot\src\Upscale.cs"
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms -Path "$PSScriptRoot\src\Tuner.cs", "$PSScriptRoot\src\LiveButtons.cs"
Add-Type -Namespace Native -Name Dpi -MemberDefinition '[DllImport("user32")] public static extern bool SetProcessDPIAware();'
# 100% = what is installed, read from the game's own race pack
$b = [IO.File]::ReadAllBytes("$Game\Pakfiles\IGPHASEACTIVATE.bff")
$t = [Text.Encoding]::GetEncoding(28591).GetString([Bff]::Get($b, ([Bff]::List($b) | Where-Object Name -eq 'cameras\cameraconfig.xml' | Select-Object -First 1)))
$inv = [Globalization.CultureInfo]::InvariantCulture
$cams = foreach ($n in 'HelmetCam', 'CockpitCam') {
    $from = $t.IndexOf("<prop name=`"Name`" data=`"$n`""); if ($from -lt 0) { throw "Camera not found: $n" }
    $s = $t.Substring($from, $t.IndexOf('</data>', $from) - $from)
    function Get-Prop([string]$p, [int]$count) { $m = [regex]::Matches($s, "<prop name=`"$p`" data=`"([^`"]*)`""); if ($m.Count -ne 1) { throw "Expected one $p in $n" }
        $v = [single[]]@($m[0].Groups[1].Value -split ';' | ForEach-Object { [single]::Parse($_, $inv) }); if ($v.Count -ne $count) { throw "Unexpected $p in $n" }; , $v }
    $c = New-Object CamBase; $c.Name = $n; $c.Pos = Get-Prop PosOffset 3; $c.Ori = Get-Prop OriOffset 3; $c.Head = Get-Prop HeadPhysicsScale 3; $c.Fov = (Get-Prop FOV 1)[0]; $c.FovMax = (Get-Prop FOVMax 1)[0]
    $c.ImpactPos = Get-Prop ImpactShakePositionalExtents 3; $c.ImpactOri = Get-Prop ImpactShakeOrientationalExtents 3
    $c.SpeedPos = Get-Prop SpeedShakePositionalExtents 3; $c.SpeedOri = Get-Prop SpeedShakeOrientationalExtents 3; $c }
# Keyboard keys in the menus: only when the installed button sheet has them, otherwise the prompts would be empty
$slots = $null; $cfg = Import-LocalizedData -BaseDirectory $PSScriptRoot -FileName fixes.psd1
$b = [IO.File]::ReadAllBytes("$Game\Pakfiles\BOOTFLOW.bff"); $e = [Bff]::List($b) | Where-Object Name -eq 'gui\consolebuttons000.dds' | Select-Object -First 1
if ($e) { $w = 0; $h = 0; $px = [Dds]::Dec([Bff]::Get($b, $e), [ref]$w, [ref]$h); $u = $w / 512   # the middle of the first key's cell: column 0, row 7
    if ($px[4 * ([int](360 * $u) * $w + [int](24 * $u)) + 3] -gt 128) {
        $slots = New-Object 'Collections.Generic.Dictionary[uint32,LiveButtons+Slot]'
        foreach ($k in $cfg.KeyTags.Keys) { [LiveButtons]::Add($slots, $cfg.KeyTags[$k], $k, ($cfg.Keys[$k] -split '\|')[0]) } } }
if ($LoadOnly) { return $cams }
[void][Native.Dpi]::SetProcessDPIAware(); [Windows.Forms.Application]::EnableVisualStyles()
$dir = "$PSScriptRoot\work"; [void](New-Item -ItemType Directory -Force $dir)
$display = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SHIFT 2 UNLEASHED\graphicsconfig.xml'
if ($Play -and !(Get-Process shift2u -ErrorAction SilentlyContinue)) {
    # Only the first time, so the game's own Windowed option stays in charge afterwards
    if ((Test-Path -LiteralPath $display) -and !(Test-Path -LiteralPath "$dir\graphicsconfig.before.xml")) { [Borderless]::Set($display, "$dir\graphicsconfig.before.xml", $true) }
    # Without this, Windows with 125% scaling or more runs the game at a lower resolution and stretches it
    $env:__COMPAT_LAYER = 'HighDpiAware'
    Start-Process -FilePath "$Game\shift2u.exe" -WorkingDirectory $Game
    Remove-Item Env:__COMPAT_LAYER
}
# One tuner at a time: a second copy could not use the keys. Checked after the game is started, so Play.bat still starts it.
$first = $false; $lock = New-Object Threading.Mutex $true, 'Local\Shift2FixTuner', ([ref]$first); if (!$first) { return }
$realGame = $Game.TrimEnd('\')
$pak = Get-Item -LiteralPath "$realGame\Pakfiles" -Force -ErrorAction SilentlyContinue
if ($pak -and ($pak.Attributes -band [IO.FileAttributes]::ReparsePoint) -and $pak.Target) {
    $realGame = Split-Path ($pak.Target | Select-Object -First 1)
} elseif ($realGame -ieq "$PSScriptRoot\work\fast") {
    $f = Find-Game; if ($f) { $realGame = $f.TrimEnd('\') }
}
$form = New-Object TunerForm ([CamBase[]]$cams), "$dir\tuner.txt", $display, ([bool]$Play); $form.Buttons = $slots; $form.Vulkan = Test-Path -LiteralPath "$Game\d3d9.dll"; $form.InitDriving($realGame, "$PSScriptRoot\Shift2Fix.ps1", $dir); [Windows.Forms.Application]::Run($form)