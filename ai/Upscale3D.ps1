<#
Optional: enlarge car interiors, bodies, liveries, drivers and tracks 2x with the AI upscaler. Run .\ai\Upscale.ps1 -Setup once first.
  .\ai\Upscale3D.ps1                            everything (6,500 pictures; about an hour on a fast processor, 12 GB free disk space)
  .\ai\Upscale3D.ps1 -Part interiors,bodies     only some of it
Then:  .\Shift2Fix.ps1 -Action Install -Part interiors,bodies,contact,hud,menuart,liveries,tracks
contact, hud and menuart are in that list because some of their packs hold cars, drivers and vinyls too.
#>
param([string]$Game, [ValidateSet('interiors','bodies','liveries','tracks')][string[]]$Part = @('interiors','bodies','liveries','tracks'), [int]$Jobs = 2, [int]$Limit, [switch]$ListOnly)
$ErrorActionPreference = 'Stop'; . "$(Split-Path $PSScriptRoot)\src\Find-Game.ps1"; if (!$Game) { $Game = Find-Game }; if (!$Game) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }; $root = Split-Path $PSScriptRoot; $ai = "$root\work\ai"; $py = "$ai\venv\Scripts\python.exe"; $model = "$ai\models\realesr-general-x4v3.pth"
if (!(Test-Path -LiteralPath $py) -or !(Test-Path -LiteralPath $model)) { throw 'Run .\ai\Upscale.ps1 -Setup first' }
Add-Type -ReferencedAssemblies System.Drawing, System.Core -Path "$root\src\Bff.cs", "$root\src\Upscale.cs", "$root\src\Surfaces.cs"
# Method and size limits for each kind of surface. The method is the one that came closest to EA's own pictures in a test (see README).
$kinds = @{ 'interior' = 'blend', 64, 512; 'interior-glow' = 'ai', 64, 512; 'drivers' = 'blend', 64, 512; 'car-parts' = 'blend', 64, 512; 'shared-parts' = 'filter', 64, 512
    'vinyls' = 'ai', 64, 512; 'livery' = 'ai', 256, 1024; 'tracks' = 'blend', 128, 512; 'ground' = 'soft', 128, 512 }
$pakdir = "$Game\Pakfiles"; $orig = "$root\work\originals\Pakfiles"
$packs = @(Get-ChildItem -LiteralPath $pakdir -Recurse -Filter *.bff | ForEach-Object { $_.FullName.Substring($pakdir.Length + 1) } | Where-Object {
    $p = if ($_ -like 'Tracks\*') { 'tracks' } elseif ($_ -match '_Livery') { 'liveries' } elseif ($_ -match '_Cockpit|CHARACTERS|Drivers|CommonVehicle|UPGRADES|VINYLS|PaintShop') { 'interiors' } elseif ($_ -like 'Vehicles\*') { 'bodies' }
    $p -and $Part -contains $p })
$threads = [Math]::Max(2, [int]([Environment]::ProcessorCount / 2)); "Reading $($packs.Count) packs..."
$rows = foreach ($l in [Surfaces]::List($pakdir, $orig, [string[]]$packs, $threads)) {
    $k, $name, $id, $size, $fmt = $l.Split("`t"); if ($fmt -notlike 'DXT*') { continue }
    $n = [IO.Path]::GetFileNameWithoutExtension($name).ToLower(); $s = ($n -split '_')[-1]
    # Only colour pictures: shine, bump and mask maps are left alone
    $kind = if ($k -match '_Cockpit') { if ($s -match '^dif+use$') { 'interior' } elseif ($s -eq 'glow') { 'interior-glow' } } elseif ($k -match '_Livery') { if ($n -match 'livery\d') { 'livery' } }
        elseif ($k -like 'Vehicles*') { if ($s -eq 'diffuse') { 'car-parts' } } elseif ($k -match 'CHARACTERS|Drivers') { if ($s -in 'd', 'diffuse') { 'drivers' } }
        elseif ($k -match 'CommonVehicle|UPGRADES') { if ($s -eq 'diffuse') { 'shared-parts' } } elseif ($k -match 'VINYLS|PaintShop') { 'vinyls' } elseif ($s -match '^(d|dif|diff|diffuse)$') { if (($n -replace 'road_?america|crossroads') -match 'grass|asphalt|tarmac|gravel|sand|dirt|road|concrete|ground|mud|kerb|curb' -and $n -notmatch 'sign|wall|light|background|backdrop|barrier|bridge|line|seat|build|house|block|post|fence|banner|advert|logo|mark|arrow|stand|tower|gate|car|truck|cone|obj|shed|tree|bush|pipe|cafe|hotel|pillar|paint') { 'ground' } else { 'tracks' } }
    if ($kind) { [pscustomobject]@{ kind = $kind; pack = $k; name = $name; id = $id; big = ($size -split 'x' | ForEach-Object { [int]$_ } | Measure-Object -Maximum).Maximum } } }
$seen = @{}; $rows = @($rows | Sort-Object { $_.kind -in 'tracks', 'ground' }, { $_.kind -eq 'livery' })   # cars first, tracks last
$list = @(foreach ($x in $rows) { $m = $kinds[$x.kind]; if (!$seen[$x.id] -and $x.big -ge $m[1] -and $x.big -le $m[2]) { $seen[$x.id] = $true; $x } })
if ($Limit) { $list = @($list | Select-Object -First $Limit) }   # for a quick test
$list | ForEach-Object { [pscustomobject]@{ file = "$($_.id)_x2.png"; method = $kinds[$_.kind][0] } } | Export-Csv "$ai\list3d.csv" -NoTypeInformation -Encoding UTF8
"$($list.Count) pictures: $(($list | Group-Object kind | ForEach-Object { "$($_.Name) $($_.Count)" }) -join ', ')"; if ($ListOnly) { return }
[void](New-Item -ItemType Directory -Force "$ai\src3d", "$ai\up3d"); $gr = @($list | Group-Object pack); $names = New-Object 'string[][]' $gr.Count; $files = New-Object 'string[][]' $gr.Count
for ($i = 0; $i -lt $gr.Count; $i++) { $names[$i] = [string[]]@($gr[$i].Group | ForEach-Object { $_.name }); $files[$i] = [string[]]@($gr[$i].Group | ForEach-Object { "$ai\src3d\$($_.id)_x2.png" }) }
"$([Surfaces]::Export($pakdir, $orig, [string[]]@($gr | ForEach-Object { $_.Name }), $names, $files, $threads)) exported"
$per = [Math]::Max(1, [int]([Environment]::ProcessorCount * 0.75 / $Jobs))
$run = foreach ($i in 0..($Jobs - 1)) { $q = Start-Process $py -PassThru -NoNewWindow -ArgumentList '-I', "`"$PSScriptRoot\upscale3d.py`"", "`"$model`"", "`"$ai\list3d.csv`"", "`"$ai\src3d`"", "`"$ai\up3d`"", $i, $Jobs, $per; [void]$q.Handle; $q }
foreach ($q in $run) { $q.WaitForExit(); if ($q.ExitCode) { throw 'Upscaling failed, see the messages above' } }
# The build reads this list. Packs from earlier runs stay on it.
$had = if (Test-Path -LiteralPath "$ai\packs3d.txt") { [IO.File]::ReadAllLines("$ai\packs3d.txt") }
[IO.File]::WriteAllLines("$ai\packs3d.txt", [string[]]@(@($had) + @($rows | Where-Object { $seen[$_.id] } | ForEach-Object { $_.pack }) | Where-Object { $_ } | Sort-Object -Unique))
'Done. Now install the parts, see the top of this file.'