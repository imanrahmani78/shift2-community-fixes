# -Play starts the game borderless, keeps the window hidden until F9, and closes with the game.
# Live camera tuning window for a running SHIFT 2. Changes the running game only, never a game file.
param([string]$Game = 'C:\Program Files (x86)\Electronic Arts\SHIFT 2 UNLEASHED', [switch]$Play, [switch]$LoadOnly)
$ErrorActionPreference = 'Stop'
Add-Type -ReferencedAssemblies System.Drawing -Path "$PSScriptRoot\src\Bff.cs"
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms -Path "$PSScriptRoot\src\Tuner.cs"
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
if ($LoadOnly) { return $cams }
[void][Native.Dpi]::SetProcessDPIAware(); [Windows.Forms.Application]::EnableVisualStyles()
$dir = "$PSScriptRoot\work"; [void](New-Item -ItemType Directory -Force $dir)
$display = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SHIFT 2 UNLEASHED\graphicsconfig.xml'
if ($Play -and !(Get-Process shift2u -ErrorAction SilentlyContinue)) {
    # Only the first time, so the game's own Windowed option stays in charge afterwards
    if ((Test-Path -LiteralPath $display) -and !(Test-Path -LiteralPath "$dir\graphicsconfig.before.xml")) { [Borderless]::Set($display, "$dir\graphicsconfig.before.xml", $true) }
    Start-Process -FilePath "$Game\shift2u.exe" -WorkingDirectory $Game
}
# One tuner at a time: a second copy could not use the keys. Checked after the game is started, so Play.bat still starts it.
$first = $false; $lock = New-Object Threading.Mutex $true, 'Local\Shift2FixTuner', ([ref]$first); if (!$first) { return }
[Windows.Forms.Application]::Run((New-Object TunerForm ([CamBase[]]$cams), "$dir\tuner.txt", $display, ([bool]$Play)))