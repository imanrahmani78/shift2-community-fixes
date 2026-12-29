<#
Shift 2 Unleashed community fixes. Builds improved files from YOUR copy of the game, then installs them.
  .\Shift2Fix.ps1 -Action Install                 build and install the default parts
  .\Shift2Fix.ps1 -Action Install -Part hud       one part: menus, menuart, prompts, hud, view, cars, contact, effects or controller
  .\Shift2Fix.ps1 -Action Install -Part colour    an extra option: colour, sound, rivals, carfixes or driving. One at a time, after the parts above
  .\Shift2Fix.ps1 -Action Undo -All               put every original file back
  .\Shift2Fix.ps1 -Action Undo -Part hud          put one part back
  .\Shift2Fix.ps1 -Action Status                  show what is installed
#>
param([ValidateSet('Build','Install','Undo','Status')][string]$Action = 'Status',
      [ValidateSet('menus','menuart','prompts','hud','view','cars','contact','effects','controller','interiors','bodies','liveries','tracks','colour','sound','rivals','carfixes','driving')][string[]]$Part = @('menus','menuart','prompts','hud','view','cars','contact','effects','controller'),
      [string]$Game, [string]$Work = (Join-Path $PSScriptRoot 'work'), [switch]$All, [switch]$Elevated,
      [ValidateSet('none','colour','sound','rivals','carfixes','driving')][string[]]$Then)   # used by Setup: exactly these extra options are on afterwards
$ErrorActionPreference = 'Stop'
$latin = [Text.Encoding]::GetEncoding(28591); $inv = [Globalization.CultureInfo]::InvariantCulture
$fix = Import-PowerShellDataFile (Join-Path $PSScriptRoot 'fixes.psd1')
$fix.Textures.contact = @{}; foreach ($c in $fix.Contact) { $fix.Textures.contact["Vehicles\$c.bff"] = @{ 'vehicles\physics\chassis\*.cdf' = 'contact', 0 } }
# Car surfaces enlarged by ai\Upscale3D.ps1. Packs that another part already changes stay in that part, so the two never overwrite each other.
$fix.Textures.interiors = @{}; $fix.Textures.bodies = @{}; $fix.Textures.liveries = @{}; $fix.Textures.tracks = @{}; $fix.Index.liveries = 'VehicleLiveries.toc'; $list3d = "$PSScriptRoot\work\ai\packs3d.txt"
if (Test-Path -LiteralPath $list3d) { foreach ($pk in [IO.File]::ReadAllLines($list3d)) {
    if ($pk -eq 'VEHICLEUPGRADES.bff') { continue }   # left out: it shares an index file with the hud part
    $home3d = if ($pk -like 'Vehicles\*_Cockpit.bff' -or $pk -notlike 'Vehicles\*') { if ($pk -like 'Tracks\*') { 'tracks' } else { 'interiors' } } elseif ($pk -like '*_Livery*.bff') { 'liveries' } else { 'bodies' }
    foreach ($o in 'contact','hud','menuart') { if ($fix.Textures[$o][$pk]) { $home3d = $o } }
    if ($pk -eq 'Dir\CHARACTERS.bff') { $home3d = 'hud' } elseif ($pk -eq 'GUIVINYLS.bff') { $home3d = 'menuart' }   # they share an index file with these parts
    if (!$fix.Textures[$home3d][$pk]) { $fix.Textures[$home3d][$pk] = @{} }; $fix.Textures[$home3d][$pk]['*3d'] = '3d', 0 } }
# Car data from community.txt: 'carfixes' = clear mistakes, 'driving' = those plus the handling. Only one of the two can be on.
$fix.Textures.carfixes = @{}; $fix.Textures.driving = @{}; $cars = @{}
foreach ($l in [IO.File]::ReadAllLines("$PSScriptRoot\community.txt")) { if ($l -match '^(#|$)') { continue }; $q = $l -split ';'
    if ($q[0] -eq 'pack') { foreach ($o in 'carfixes','driving') { if ($o -eq 'carfixes' -and $q[1] -ne 'fix') { continue }; if (!$fix.Textures[$o][$q[2]]) { $fix.Textures[$o][$q[2]] = @{} }; $fix.Textures[$o][$q[2]][$q[3]] = $(if ($q[3] -like '*.sdf') { 'suspension' } else { 'chassis' }), 0 } }
    else { if (!$cars[$q[1]]) { $cars[$q[1]] = New-Object Collections.Generic.List[object] }; $cars[$q[1]].Add($q) } }
# An extra option goes on top of whatever is installed, so it has its own backup folder
$option = @($Part | Where-Object { $fix.Options -contains $_ }); if ($option -and $Part.Count -gt 1) { throw 'Use the extra options one at a time.' }
$base = if ($option) { Join-Path $Work "options\$option" } else { $Work }
$new = Join-Path $base 'new'; $old = Join-Path $base 'originals'; $logFile = Join-Path $Work 'log.txt'
New-Item -ItemType Directory $Work -Force | Out-Null
# All icons for the button sheet: Xbox buttons in both sets of slots, keyboard keys in the empty rows at the bottom
function Get-ButtonMap($fix) {
    $map = @{}; foreach ($k in $fix.Buttons.Keys) { $map[$k] = "xbox\$($fix.Buttons[$k])" }; foreach ($k in $fix.BootButtons.Keys) { $map[$k] = "xbox\$($fix.BootButtons[$k])" }
    foreach ($v in $fix.Keys.Values) { $cell, $icon = $v -split '\|', 2; if ($map.ContainsKey($cell)) { throw "Button cell $cell is used twice" }; $map[$cell] = "keys\$icon" }; $map
}
function Say($m) { Write-Host $m; Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format s) $m" -Encoding UTF8 }
function Get-Sha($f) { (Get-FileHash -LiteralPath $f).Hash }
function Write-Bytes($f, [byte[]]$b) { New-Item -ItemType Directory (Split-Path $f) -Force | Out-Null; [IO.File]::WriteAllBytes($f, $b) }

. "$PSScriptRoot\src\Find-Game.ps1"
# Files each part changes. A pack that is indexed in a .toc file changes that file too.
function Get-Files($p) {
    if ($p -eq 'controller') { return @($fix.ControllerFiles) + @($fix.KeyboardFile) }
    $f = @($fix.Textures[$p].Keys | ForEach-Object { "Pakfiles\$_" }); if ($fix.Index[$p]) { $f += "TOCFiles\$($fix.Index[$p])" }; $f
}
# The file as it would be without the other car option, which is replaced when this one is installed
$sibling = @{ carfixes = 'driving'; driving = 'carfixes' }["$option"]
function Test-Sibling($rel) { $sibling -and (Test-Path -LiteralPath "$Work\options\$sibling\new\$rel") -and (Get-Sha "$Game\$rel") -eq (Get-Sha "$Work\options\$sibling\new\$rel") }
function Get-Current($rel) { if (Test-Sibling $rel) { "$Work\options\$sibling\originals\$rel" } else { "$Game\$rel" } }
function Get-Source($rel) { if (Test-Path -LiteralPath "$old\$rel") { "$old\$rel" } else { Get-Current $rel } }   # always build from originals

function Edit-Smoke([string]$t) {
    $c = $fix.Smoke
    $num = { param($v, $m, $cap) $x = [double]::Parse($v, $inv) * $m; if ($cap -and $x -gt $cap) { $x = $cap }; $x.ToString('0.###', $inv) }
    $pair = { param($text, $rx, $mul, $int) [regex]::Replace($text, $rx, { param($m) $a = & $num $m.Groups[2].Value $mul; $b = & $num $m.Groups[4].Value $mul
        if ($int) { $a = [string][int][double]::Parse($a, $inv); $b = [string][int][double]::Parse($b, $inv) }; $m.Groups[1].Value + $a + $m.Groups[3].Value + $b + '"' }) }
    $t = & $pair $t '(<MAXPARTICLES\s+Min=")([\d.]+)("\s+Max=")([\d.]+)"' $c.MaxParticles $true
    $t = & $pair $t '(<EMITFREQ\s+Min=")([\d.]+)("\s+Max=")([\d.]+)"' $c.EmitRate $false
    [regex]::Replace($t, '(?s)<PARTICLEPARAMS>.*?</PARTICLEPARAMS>', { param($b)
        $x = & $pair $b.Value '(<LIFE\s+Min=")([\d.]+)("\s+Max=")([\d.]+)"' $c.Life $false
        [regex]::Replace($x, '(<COLOUR\s+Min="[\d.]+ [\d.]+ [\d.]+ )([\d.]+)("\s+Max="[\d.]+ [\d.]+ [\d.]+ )([\d.]+)"', { param($m)
            $m.Groups[1].Value + (& $num $m.Groups[2].Value $c.Opacity 1) + $m.Groups[3].Value + (& $num $m.Groups[4].Value $c.Opacity 1) + '"' }) })
}
# Changes single attribute values and leaves the rest of the file as it is
function Edit-Settings([string]$t, $rules) {
    foreach ($k in $rules.Keys) {
        if ($k -match '^(\w*) : ([\w+ -]+)$') {
            $prop = $Matches[2]; $from = $t.IndexOf("<prop name=`"Name`" data=`"$($Matches[1])`""); if ($from -lt 0) { throw "Block not found: $k" }
            $m = [regex]::Matches($t.Substring($from, $t.IndexOf('</data>', $from) - $from), "<prop name=`"$([regex]::Escape($prop))`" data=`"([^`"]*)`""); if ($m.Count -ne 1) { throw "Expected one setting: $k" }
            $g = $m[0].Groups[1]; $t = $t.Remove($from + $g.Index, $g.Length).Insert($from + $g.Index, $rules[$k]); continue }
        if ($k -notmatch '^(?:(\w+) > )?(\w+)@(\w+)$') { throw "Bad setting name: $k" }
        $view, $el, $at = $Matches[1], $Matches[2], $Matches[3]; $from = 0; $to = $t.Length
        if ($view) { $from = $t.IndexOf("<view name=`"$view`">"); if ($from -lt 0) { throw "View not found: $view" }; $to = $t.IndexOf('</view>', $from) }
        $m = [regex]::Matches($t.Substring($from, $to - $from), "<$el\b[^>]*?\s$at=`"([^`"]*)`""); if ($m.Count -ne 1) { throw "Expected one setting: $k" }
        $g = $m[0].Groups[1]; $t = $t.Remove($from + $g.Index, $g.Length).Insert($from + $g.Index, $rules[$k]) }
    $t
}
# Adds one filter to the game's own list and switches it on for the picture under the HUD
function Edit-Colour([string]$t) {
    $mark = '<!-- Various Scratch filters -->'
    foreach ($s in 'preHUD="None"', $mark) { if (([regex]::Matches($t, [regex]::Escape($s))).Count -ne 1) { throw "Filter file not as expected: $s" } }
    $f = '<Filter name="Community" filter1="GREYSCALE" filter2="CONTRAST_INCREASE" filter3="NONE" >', "`t`t<Param type=`"float`" name=`"greyscale_amount`" value=`"$($fix.Colour.Greyscale)`" />",
        "`t`t<Param type=`"float`" name=`"contrastincrease_value`" value=`"$($fix.Colour.Contrast)`" />", "`t</Filter>", '', "  $mark"
    $t.Replace('preHUD="None"', 'preHUD="Community"').Replace($mark, ($f -join "`r`n"))
}
# Digital displays are drawn into a small picture that is then stretched on screen; this makes that picture larger
function Edit-HudSize([string]$t, [int]$times) {
    [regex]::Replace($t, '(<GUI file="[^"]+" width=")(\d+)(" height=")(\d+)"', { param($m) $m.Groups[1].Value + ($times * [int]$m.Groups[2].Value) + $m.Groups[3].Value + ($times * [int]$m.Groups[4].Value) + '"' })
}
# Makes career and intro videos skippable
function Edit-SkipVideo([string]$t) {
    $rx = '(<prop name="AllowVideoSkip" data=")0(")'
    if ([regex]::Matches($t, $rx).Count -lt 1) { throw 'No unskippable video settings found' }
    [regex]::Replace($t, $rx, '${1}1${2}')
}
# Changes single values in a car's chassis file. Settings are stored as a step number within a range (start, step, count), so real values are converted to the nearest step.
function Get-Number([string]$v) { [regex]::Replace(($v -replace '\s'), '-?\d*\.?\d+', { param($m) ([double]::Parse($m.Value, $inv)).ToString('0.######', $inv) }).ToLower() }
function Edit-Chassis([string]$t, [string]$car, [bool]$all) {
    $ls = $t -split '(?<=\n)'; $at = @{}; $seen = @{}; $sec = ''
    for ($i = 0; $i -lt $ls.Count; $i++) { $l = ($ls[$i] -replace '//.*', '').Trim()
        if ($l -match '^\[(.+)\]') { $sec = $Matches[1].ToUpper(); $seen[$sec]++; if ($seen[$sec] -gt 1) { $sec = "$sec#$($seen[$sec])" }; continue }
        $e = $l.IndexOf('='); if ($e -lt 1) { continue }; $k = "$sec|$($l.Substring(0, $e).Trim().ToLower())"; $u = $k; $n = 2; while ($at.ContainsKey($u)) { $u = "$k~$n"; $n++ }; $at[$u] = $i }
    $value = { param($k) (($ls[$at[$k]] -replace '//.*', '') -split '=', 2)[1].Trim() }
    foreach ($q in $cars[$car]) { if ($q[0] -ne 'fix' -and !$all) { continue }; $k = $q[2]; if (!$at.ContainsKey($k)) { throw "$car : setting not found: $k" }
        $now = & $value $k; $put = $q[4]; $rk = $k -replace 'setting', 'range'; $real = Get-Number $now
        if ($k -match 'setting' -and $at.ContainsKey($rk) -and ((& $value $rk) -replace '\s') -match '^\(([-\d.]+),([-\d.]+),(\d+)\)$') {
            $lo = [double]::Parse($Matches[1], $inv); $st = [double]::Parse($Matches[2], $inv); $cn = [int]$Matches[3]
            if ($st -ne 0 -and $cn -gt 0) {
                if ($now -ne '') { $real = [Math]::Round($lo + $st * [double]::Parse($now, $inv), 4).ToString($inv) }
                $step = [Math]::Round(([double]::Parse($put, $inv) - $lo) / $st); $put = [string][Math]::Max(0, [Math]::Min($cn - 1, $step)) } }
        if ($real -ne $q[3] -and $real -ne $q[4] -and $now -ne $put) { throw "$car : $k is $real, expected $($q[3])" }
        $ls[$at[$k]] = [regex]::Replace($ls[$at[$k]], '^([^=]+=(?:[ \t]+(?![ \t]*(?://|\r|\n|$)))?)([^\r\n/]*?)([ \t]*(?://.*)?\r?\n?)$', { param($m) $m.Groups[1].Value + $put + $m.Groups[3].Value }) }
    $ls -join ''
}
# Two suspension arms on the right front sit 2 cm off from the left side
function Edit-Suspension([string]$t) {
    foreach ($s in @('fr_fore_upper', '(-0.258,0.130,-1.802)', '(-0.258,0.110,-1.802)'), @('fr_fore_lower', '(-0.200,-0.110,-1.735)', '(-0.200,-0.130,-1.735)')) {
        $rx = "(?m)^(\s*name=$($s[0])\b[^\r\n]*?pos=)$([regex]::Escape($s[1]))"; if ([regex]::Matches($t, $rx).Count -ne 1) { throw "Suspension file not as expected: $($s[0])" }; $t = [regex]::Replace($t, $rx, "`${1}$($s[2])") }
    $t
}
function Edit-CarDetail([string]$t) {
    [regex]::Replace($t, '<ENTRY\b[^>]*>', { param($e) $v = $e.Value; $min = if ($v -match 'substring=') { $fix.CarDetail } else { $fix.CarDetailOther }
        foreach ($k in 'LODA','LODB','LODC') { $v = [regex]::Replace($v, "($k=`")([\d.]+)", { param($m) $m.Groups[1].Value + ([Math]::Max([double]::Parse($m.Groups[2].Value, $inv), $min[$k])).ToString('0.0', $inv) }) }
        $v })
}
# A picture made by ai\Upscale.ps1, if there is one for exactly this original and size
function Get-AiPicture([byte[]]$dds, [int]$times) {
    $sha = [Security.Cryptography.SHA1]::Create(); $id = ([BitConverter]::ToString($sha.ComputeHash($dds)) -replace '-', '').ToLower(); $sha.Dispose()
    $f = "$PSScriptRoot\work\ai\up\${id}_x$times.png"; if (Test-Path -LiteralPath $f) { $f }
}
function Get-AiSurface([byte[]]$dds) {
    $sha = [Security.Cryptography.SHA1]::Create(); $id = ([BitConverter]::ToString($sha.ComputeHash($dds)) -replace '-', '').ToLower(); $sha.Dispose()
    $f = "$PSScriptRoot\work\ai\up3d\${id}_x2.png"; if (Test-Path -LiteralPath $f) { $f }
}
function Build-Part($p) {
    if ($p -eq 'controller') {
        foreach ($rel in $fix.ControllerFiles) {
            $t = $latin.GetString([IO.File]::ReadAllBytes((Get-Source $rel)))
            foreach ($k in $fix.Controller.Keys) {
                $rx = "(\s$k=`")[\d.]+`""; if ([regex]::Matches($t, $rx).Count -ne 1) { throw "$rel : expected one $k setting" }
                $t = [regex]::Replace($t, $rx, "`${1}$($fix.Controller[$k])`"") }
            [void][xml]$t; Write-Bytes "$new\$rel" $latin.GetBytes($t)
        }
        $krel = $fix.KeyboardFile; $kt = $latin.GetString([IO.File]::ReadAllBytes((Get-Source $krel)))
        $krx = '(\sDampeningEnabled=")[\d.]+"'; if ([regex]::Matches($kt, $krx).Count -ne 1) { throw "$krel : expected one DampeningEnabled setting" }
        $kt = [regex]::Replace($kt, $krx, "`${1}$($fix.Controller.DampeningEnabled)`"")
        [void][xml]$kt; Write-Bytes "$new\$krel" $latin.GetBytes($kt)
        Say "[build] controller (5 gamepad presets + keyboard)"; return
    }
    if (-not ('Bff' -as [type])) { Add-Type -ReferencedAssemblies System.Drawing -Path "$PSScriptRoot\src\Bff.cs", "$PSScriptRoot\src\Upscale.cs", "$PSScriptRoot\src\Match.cs", "$PSScriptRoot\src\Prompts.cs" }
    $tocs = @{}; $changed = @{}   # several packs can share one .toc, so collect the changes
    foreach ($pk in $fix.Textures[$p].Keys) {
        $rel = "Pakfiles\$pk"; $src = [IO.File]::ReadAllBytes((Get-Source $rel)); $es = [Bff]::List($src)
        $rep = New-Object 'Collections.Generic.Dictionary[int,byte[]]'
        $lg = $fix.Larger[$pk]; $big = @{}; $used = 0; $smart = 0
        if ($lg) { $lb = [IO.File]::ReadAllBytes((Get-Source "Pakfiles\$($lg.From)")); foreach ($e in [Bff]::List($lb)) { $big[[IO.Path]::GetFileName($e.Name)] = $e } }
        foreach ($n in $fix.Textures[$p][$pk].Keys) {
            $scale, $sharp = $fix.Textures[$p][$pk][$n]
            if ($scale -eq '3d') { foreach ($e in $es) { if ($e.Ext -eq 'dds' -and !$rep.ContainsKey($e.Index)) { $x = [Bff]::Get($src, $e); $ai = Get-AiSurface $x; if ($ai) { $rep.Add($e.Index, [Hd]::FromPng($ai, $x, 2)); $smart++ } } }; continue }
            $hit = @($es | Where-Object { if ($n -eq '*') { $_.Ext -eq 'dds' } else { $_.Name -like $n } })
            if (!$hit -or (($n -notmatch '\*' -or $scale -eq 'contact') -and $hit.Count -ne 1)) { throw "$pk does not contain $n. Different game version?" }
            foreach ($e in $hit) {
                $x = [Bff]::Get($src, $e); $made = $null; $l = $big[[IO.Path]::GetFileName($e.Name)]
                if ($l) { $y = [Bff]::Get($lb, $l); $q = if ($lg.Whole) { 0, 0, [BitConverter]::ToInt32($y, 16), [BitConverter]::ToInt32($y, 12), 1 } else { [Larger]::Find($x, $y) }
                    if ($q[4] -ge $lg.Score) { $made = [Larger]::Cut($y, $q[0], $q[1], $q[2], $q[3], $lg.Width, $lg.Height, ([Dds]::Info($x) -match 'DXT1')); $used++ } }
                if (!$made) { $made = switch ($scale) {
                    'buttons' { , [Prompts]::Sheet($x, $sharp, "$PSScriptRoot\assets", (Get-ButtonMap $fix)) }
                    'settings'  { $a = $latin.GetString($x); $b = Edit-Settings $a $fix.Settings[$n]; [void][xml]([regex]::Replace($b.Substring($b.IndexOf('<')), '(?s)<!--.*?-->', '')); , $latin.GetBytes($b) }
                    'colour'    { $b = Edit-Colour $latin.GetString($x); [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'contact'   { $a = $latin.GetString($x); $rx = '(?m)^(\s*FeelerFlags=)1(?=\s)'; if ([regex]::Matches($a, $rx).Count -ne 1) { throw "$pk : collision setting not as expected" }; , $latin.GetBytes([regex]::Replace($a, $rx, '${1}0')) }
                    'chassis'   { , $latin.GetBytes((Edit-Chassis $latin.GetString($x) ([IO.Path]::GetFileName($n)) ($p -eq 'driving'))) }
                    'suspension' { , $latin.GetBytes((Edit-Suspension $latin.GetString($x))) }
                    'cardetail' { $a = $latin.GetString($x); $b = Edit-CarDetail $a; if ($a -ceq $b) { throw "No car distances found in $n" }; [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'hudsize'   { $b = Edit-HudSize $latin.GetString($x) $sharp; [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'skipvideo' { $b = Edit-SkipVideo $latin.GetString($x); [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'text'    { , [Prompts]::Text($x, $sharp) }
                    'widths'  { , [Prompts]::Widths($x, $sharp) }
                    default   { $ai = Get-AiPicture $x $scale; if ($ai) { $smart++; , [Hd]::FromPng($ai, $x, $scale) } else { , [Hd]::Make($x, $scale, $sharp) } } } }
                $rep.Add($e.Index, $made) } }
        if ($smart) { Say "[build] $pk : $smart pictures enlarged by the AI upscaler" }
        if ($lg) { Say "[build] $pk : $used of $($rep.Count) pictures taken from $($lg.From)" }
        if ($p -eq 'effects' -and $fix.Smoke.Pack -eq $pk) { foreach ($n in $fix.Smoke.Files) {
            $e = @($es | Where-Object Name -eq "effects\particles\systems\$n"); if ($e.Count -ne 1) { throw "$pk does not contain $n" }
            $a = $latin.GetString([Bff]::Get($src, $e[0])); $b = Edit-Smoke $a; if ($a -ceq $b) { throw "No smoke settings found in $n" }
            [void][xml]$b; $rep.Add($e[0].Index, $latin.GetBytes($b)) } }
        $zip = New-Object 'Collections.Generic.Dictionary[int,byte[]]'; $left = [Hd]::Fit($src, $rep, $zip, 15MB)
        if ($zip.Count) { Say "[build] $pk : $($zip.Count) pictures compressed to fit the game's 16 MB loading buffer" }
        if ($left) { Say "[build] $pk : $left pictures stay original, even compressed they do not fit in the game's 16 MB loading buffer" }
        $out = [Hd]::Rebuild($src, $rep, $zip); $chk = [Hd]::Check($src, $out, $rep)
        if ($chk -notmatch 'bad 0$') { throw "$pk failed its check: $chk" }
        Write-Bytes "$new\$rel" $out; Say "[build] $pk : $chk"
        # The game keeps a copy of some packs' file lists in TOCFiles; it must match the new pack
        $len = 0x130 + 42 * $es.Count; $key = $latin.GetString($src, 0, $len)
        foreach ($tf in Get-ChildItem -LiteralPath "$Game\TOCFiles" -Filter *.toc) {
            $trel = "TOCFiles\$($tf.Name)"; if (!$tocs[$trel]) { $tocs[$trel] = [IO.File]::ReadAllBytes((Get-Source $trel)) }; $tb = $tocs[$trel]; $at = $latin.GetString($tb).IndexOf($key, [StringComparison]::Ordinal)
            if ($at -ge 0) { if ((Get-Files $p) -notcontains $trel) { throw "$pk is unexpectedly indexed in $trel" }
                [Array]::Copy($out, 0, $tb, $at, $len); $tocs[$trel] = $tb; $changed[$trel] = $true } }
    }
    foreach ($k in $changed.Keys) { Write-Bytes "$new\$k" $tocs[$k]; Say "[build] $k" }
    foreach ($f in Get-Files $p) { if (!(Test-Path -LiteralPath "$new\$f")) { throw "Not built: $f" } }
}
function Set-File($from, $to) {
    $ro = (Get-Item -LiteralPath $to).IsReadOnly; if ($ro) { Set-ItemProperty -LiteralPath $to IsReadOnly $false }
    [IO.File]::Copy($from, $to, $true); Set-ItemProperty -LiteralPath $to IsReadOnly $ro
    if ((Get-Sha $from) -ne (Get-Sha $to)) { throw "Check failed: $to" }
}
try {
    if (!$Game) { $Game = Find-Game }
    if (!$Game -or !(Test-Path -LiteralPath "$Game\Pakfiles\MenuTextures.bff")) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }
    $Game = $Game.TrimEnd('\')
    if ($Action -eq 'Status') {
        foreach ($p in $Part) { foreach ($f in Get-Files $p) {
            $h = Get-Sha "$Game\$f"; $st = 'not installed by this tool'
            if ((Test-Path -LiteralPath "$new\$f") -and $h -eq (Get-Sha "$new\$f")) { $st = 'installed' } elseif ((Test-Path -LiteralPath "$old\$f") -and $h -eq (Get-Sha "$old\$f")) { $st = 'original' }
            Write-Host ('{0,-11} {1,-60} {2}' -f $p, $f, $st) } }
        return
    }
    if ($Action -ne 'Build' -and (Get-Process shift2u -ErrorAction SilentlyContinue)) { throw 'Shift 2 is running. Close it first.' }
    if ($option -and $Action -eq 'Install' -and !$Elevated) {   # a part was installed since: the option's backup is out of date, so set it aside and start from what is there now
        foreach ($f in Get-Files $option) { if ((Test-Path -LiteralPath "$old\$f") -and (Get-Sha (Get-Current $f)) -notin (Get-Sha "$old\$f"), $(if (Test-Path -LiteralPath "$new\$f") { Get-Sha "$new\$f" })) { Move-Item -LiteralPath $old "$old-$(Get-Date -Format yyyyMMdd-HHmmss)"; Say "[backup] older $option backup set aside"; break } } }
    if (!$option -and !$Then -and $Action -eq 'Install') { foreach ($o in $fix.Options) { foreach ($f in @($Part | ForEach-Object { Get-Files $_ })) {
        if ((Test-Path -LiteralPath "$Work\options\$o\new\$f") -and (Get-Sha "$Game\$f") -eq (Get-Sha "$Work\options\$o\new\$f")) { throw "The '$o' option is installed on top of $f. Undo it first (-Action Undo -Part $o), then install it again afterwards." } } } }
    if ($Action -ne 'Undo' -and !$Elevated) { foreach ($p in $Part) { Build-Part $p } }
    if ($Action -eq 'Build') { return }
    try { $t = "$Game\Pakfiles\shift2_write_test.tmp"; [IO.File]::WriteAllText($t, 'x'); Remove-Item -LiteralPath $t }
    catch {
        if ($Elevated) { throw 'Cannot write to the game folder.' }
        $cmd = "& '$($PSCommandPath -replace "'","''")' -Action $Action -Part $($Part -join ',') -Game '$($Game -replace "'","''")' -Work '$($Work -replace "'","''")' $(if ($All) { '-All' }) $(if ($Then) { "-Then $($Then -join ',')" }) -Elevated; exit `$LASTEXITCODE"
        $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-EncodedCommand',([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd)))
        Write-Host "Finished with code $($p.ExitCode). Log: $logFile"; exit $p.ExitCode
    }
    $files = @($Part | ForEach-Object { Get-Files $_ } | Select-Object -Unique)
    if ($Action -eq 'Undo' -and $All) {   # every backup there is; the options' backups only where there is no older one
        foreach ($b in @($old) + @(Get-ChildItem "$Work\options\*\originals" -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })) { if (Test-Path -LiteralPath $b) {
            foreach ($q in Get-ChildItem -LiteralPath $b -Recurse -File) { $f = $q.FullName.Substring($b.Length + 1)
                if (($b -eq $old -or !(Test-Path -LiteralPath "$old\$f")) -and (Test-Path -LiteralPath "$Game\$f")) { Set-File $q.FullName "$Game\$f"; Say "[undo] $f" } } } }
    } elseif ($Action -eq 'Undo') {
        $did = 0
        $built = @($files | Where-Object { Test-Path -LiteralPath "$new\$_" })
        $on = !$option -or ($built.Count -gt 0 -and @($built | Where-Object { (Get-Sha "$Game\$_") -eq (Get-Sha "$new\$_") }).Count -eq $built.Count)
        if ($on) { foreach ($f in $files) { if (Test-Path -LiteralPath "$old\$f") { Set-File "$old\$f" "$Game\$f"; Say "[undo] $f"; $did++ } } }
        if ($option -and !$did) { Say "[undo] $option is not installed" }
    } else {
        function Invoke-Option([string]$do, [string]$o) { & powershell -NoProfile -ExecutionPolicy Bypass -Command "& '$($PSCommandPath -replace "'","''")' -Action $do -Part $o -Game '$($Game -replace "'","''")' -Work '$($Work -replace "'","''")'; exit `$LASTEXITCODE"; if ($LASTEXITCODE) { throw "The $o option did not finish" } }
        if ($Then) { foreach ($o in $fix.Options) { $d = "$Work\options\$o\new"; if (Test-Path -LiteralPath $d) { $on = @(Get-ChildItem -LiteralPath $d -Recurse -File | Where-Object { (Get-Sha $_.FullName) -eq (Get-Sha "$Game\$($_.FullName.Substring($d.Length + 1))") }); if ($on) { Invoke-Option Undo $o } } } }
        if ($sibling) { foreach ($f in Get-Files $sibling) { if (Test-Sibling $f) { Set-File "$Work\options\$sibling\originals\$f" "$Game\$f"; Say "[undo] $sibling $f" } } }
        foreach ($f in $files) { if (!(Test-Path -LiteralPath "$old\$f")) { New-Item -ItemType Directory (Split-Path "$old\$f") -Force | Out-Null
            [IO.File]::Copy("$Game\$f", "$old\$f"); Set-ItemProperty -LiteralPath "$old\$f" IsReadOnly $false; if ((Get-Sha "$Game\$f") -ne (Get-Sha "$old\$f")) { throw "Backup check failed: $f" } } }
        foreach ($f in $files) { Set-File "$new\$f" "$Game\$f"; Say "[install] $f" }
        foreach ($o in $Then) { if ($o -ne 'none') { Invoke-Option Install $o } }
    }
    exit 0
} catch { Say "[FAILED] $($_.Exception.Message)"; exit 1 }
