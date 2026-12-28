<#
Shift 2 Unleashed community fixes. Builds improved files from YOUR copy of the game, then installs them.
  .\Shift2Fix.ps1 -Action Install                 build and install everything
  .\Shift2Fix.ps1 -Action Install -Part hud       one part: menus, menuart, prompts, hud, view, cars, contact, effects or controller
  .\Shift2Fix.ps1 -Action Undo                    put the original files back
  .\Shift2Fix.ps1 -Action Status                  show what is installed
#>
param([ValidateSet('Build','Install','Undo','Status')][string]$Action = 'Status',
      [ValidateSet('menus','menuart','prompts','hud','view','cars','contact','effects','controller')][string[]]$Part = @('menus','menuart','prompts','hud','view','cars','contact','effects','controller'),
      [string]$Game, [string]$Work = (Join-Path $PSScriptRoot 'work'), [switch]$Elevated)
$ErrorActionPreference = 'Stop'
$padRel = 'ControllerDefaults\PC\vehicleset_pc_custom_pad.xml'
$latin = [Text.Encoding]::GetEncoding(28591); $inv = [Globalization.CultureInfo]::InvariantCulture
$fix = Import-PowerShellDataFile (Join-Path $PSScriptRoot 'fixes.psd1')
$fix.Textures.contact = @{}; foreach ($c in $fix.Contact) { $fix.Textures.contact["Vehicles\$c.bff"] = @{ 'vehicles\physics\chassis\*.cdf' = 'contact', 0 } }
$new = Join-Path $Work 'new'; $old = Join-Path $Work 'originals'; $logFile = Join-Path $Work 'log.txt'
New-Item -ItemType Directory $Work -Force | Out-Null
function Say($m) { Write-Host $m; Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format s) $m" -Encoding UTF8 }
function Get-Sha($f) { (Get-FileHash -LiteralPath $f).Hash }
function Write-Bytes($f, [byte[]]$b) { New-Item -ItemType Directory (Split-Path $f) -Force | Out-Null; [IO.File]::WriteAllBytes($f, $b) }

function Find-Game {
    $roots = @()
    foreach ($k in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $p = Get-ItemProperty $k -ErrorAction SilentlyContinue
        foreach ($s in $p.SteamPath, $p.InstallPath) { if ($s) {
            $roots += $s; $v = Join-Path $s 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $v) { [regex]::Matches([IO.File]::ReadAllText($v), '"path"\s+"([^"]+)"') | ForEach-Object { $roots += $_.Groups[1].Value -replace '\\\\','\' } } } }
    }
    $parents = @($roots | ForEach-Object { "$_\steamapps\common" })
    foreach ($pf in $env:ProgramFiles, ${env:ProgramFiles(x86)}) { if ($pf) { $parents += "$pf\EA Games", "$pf\Electronic Arts", "$pf\Origin Games" } }
    foreach ($p in $parents) { if (Test-Path -LiteralPath $p) { foreach ($d in Get-ChildItem -LiteralPath $p -Directory) {
        if ((Test-Path -LiteralPath "$($d.FullName)\Pakfiles\MenuTextures.bff") -and (Test-Path -LiteralPath "$($d.FullName)\shift2u.exe")) { return $d.FullName } } } }
}
# Files each part changes. A pack that is indexed in a .toc file changes that file too.
function Get-Files($p) {
    if ($p -eq 'controller') { return $padRel }
    $f = @($fix.Textures[$p].Keys | ForEach-Object { "Pakfiles\$_" }); if ($fix.Index[$p]) { $f += "TOCFiles\$($fix.Index[$p])" }; $f
}
function Get-Source($rel) { if (Test-Path -LiteralPath "$old\$rel") { "$old\$rel" } else { "$Game\$rel" } }   # always build from originals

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
        if ($k -match '^(\w+) : (\w+)$') {
            $prop = $Matches[2]; $from = $t.IndexOf("<prop name=`"Name`" data=`"$($Matches[1])`""); if ($from -lt 0) { throw "Block not found: $k" }
            $m = [regex]::Matches($t.Substring($from, $t.IndexOf('</data>', $from) - $from), "<prop name=`"$prop`" data=`"([^`"]*)`""); if ($m.Count -ne 1) { throw "Expected one setting: $k" }
            $g = $m[0].Groups[1]; $t = $t.Remove($from + $g.Index, $g.Length).Insert($from + $g.Index, $rules[$k]); continue }
        if ($k -notmatch '^(?:(\w+) > )?(\w+)@(\w+)$') { throw "Bad setting name: $k" }
        $view, $el, $at = $Matches[1], $Matches[2], $Matches[3]; $from = 0; $to = $t.Length
        if ($view) { $from = $t.IndexOf("<view name=`"$view`">"); if ($from -lt 0) { throw "View not found: $view" }; $to = $t.IndexOf('</view>', $from) }
        $m = [regex]::Matches($t.Substring($from, $to - $from), "<$el\b[^>]*?\s$at=`"([^`"]*)`""); if ($m.Count -ne 1) { throw "Expected one setting: $k" }
        $g = $m[0].Groups[1]; $t = $t.Remove($from + $g.Index, $g.Length).Insert($from + $g.Index, $rules[$k]) }
    $t
}
# Digital displays are drawn into a small picture that is then stretched on screen; this makes that picture larger
function Edit-HudSize([string]$t, [int]$times) {
    [regex]::Replace($t, '(<GUI file="[^"]+" width=")(\d+)(" height=")(\d+)"', { param($m) $m.Groups[1].Value + ($times * [int]$m.Groups[2].Value) + $m.Groups[3].Value + ($times * [int]$m.Groups[4].Value) + '"' })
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
function Build-Part($p) {
    if ($p -eq 'controller') {
        $t = $latin.GetString([IO.File]::ReadAllBytes((Get-Source $padRel)))
        foreach ($k in $fix.Controller.Keys) {
            $rx = "(\s$k=`")[\d.]+`""; if ([regex]::Matches($t, $rx).Count -ne 1) { throw "Controller file: expected one $k setting" }
            $t = [regex]::Replace($t, $rx, "`${1}$($fix.Controller[$k])`"") }
        Write-Bytes "$new\$padRel" $latin.GetBytes($t); Say "[build] controller"; return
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
            $hit = @($es | Where-Object { if ($n -eq '*') { $_.Ext -eq 'dds' } else { $_.Name -like $n } })
            if (!$hit -or (($n -notmatch '\*' -or $scale -eq 'contact') -and $hit.Count -ne 1)) { throw "$pk does not contain $n. Different game version?" }
            foreach ($e in $hit) {
                $x = [Bff]::Get($src, $e); $made = $null; $l = $big[[IO.Path]::GetFileName($e.Name)]
                if ($l) { $y = [Bff]::Get($lb, $l); $q = if ($lg.Whole) { 0, 0, [BitConverter]::ToInt32($y, 16), [BitConverter]::ToInt32($y, 12), 1 } else { [Larger]::Find($x, $y) }
                    if ($q[4] -ge $lg.Score) { $made = [Larger]::Cut($y, $q[0], $q[1], $q[2], $q[3], $lg.Width, $lg.Height, ([Dds]::Info($x) -match 'DXT1')); $used++ } }
                if (!$made) { $made = switch ($scale) {
                    'buttons' { , [Prompts]::Sheet($x, $sharp, "$PSScriptRoot\assets\xbox", $fix.Buttons) }
                    'bootbuttons' { , [Prompts]::Sheet($x, $sharp, "$PSScriptRoot\assets\xbox", ($fix.Buttons + $fix.BootButtons)) }
                    'settings'  { $a = $latin.GetString($x); $b = Edit-Settings $a $fix.Settings[$n]; [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'contact'   { $a = $latin.GetString($x); $rx = '(?m)^(\s*FeelerFlags=)1(?=\s)'; if ([regex]::Matches($a, $rx).Count -ne 1) { throw "$pk : collision setting not as expected" }; , $latin.GetBytes([regex]::Replace($a, $rx, '${1}0')) }
                    'cardetail' { $a = $latin.GetString($x); $b = Edit-CarDetail $a; if ($a -ceq $b) { throw "No car distances found in $n" }; [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
                    'hudsize'   { $b = Edit-HudSize $latin.GetString($x) $sharp; [void][xml]$b.Substring($b.IndexOf('<')); , $latin.GetBytes($b) }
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
        $out = [Hd]::Rebuild($src, $rep); $chk = [Hd]::Check($src, $out, $rep)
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
    if ($Action -ne 'Build' -and (Get-Process shift2u -ErrorAction SilentlyContinue | Where-Object { !$_.Path -or $_.Path -like "$([Management.Automation.WildcardPattern]::Escape($Game))\*" })) { throw 'Shift 2 is running. Close it first.' }
    if ($Action -ne 'Undo' -and !$Elevated) { foreach ($p in $Part) { Build-Part $p } }
    if ($Action -eq 'Build') { return }
    try { $t = "$Game\shift2_write_test.tmp"; [IO.File]::WriteAllText($t, 'x'); Remove-Item -LiteralPath $t }
    catch {
        if ($Elevated) { throw 'Cannot write to the game folder.' }
        $cmd = "& '$($PSCommandPath -replace "'","''")' -Action $Action -Part $($Part -join ',') -Game '$($Game -replace "'","''")' -Work '$($Work -replace "'","''")' -Elevated; exit `$LASTEXITCODE"
        $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-EncodedCommand',([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd)))
        Write-Host "Finished with code $($p.ExitCode). Log: $logFile"; exit $p.ExitCode
    }
    $files = @($Part | ForEach-Object { Get-Files $_ } | Select-Object -Unique)
    if ($Action -eq 'Undo') {
        foreach ($f in $files) { if (Test-Path -LiteralPath "$old\$f") { Set-File "$old\$f" "$Game\$f"; Say "[undo] $f" } }
    } else {
        foreach ($f in $files) { if (!(Test-Path -LiteralPath "$old\$f")) { New-Item -ItemType Directory (Split-Path "$old\$f") -Force | Out-Null
            [IO.File]::Copy("$Game\$f", "$old\$f"); Set-ItemProperty -LiteralPath "$old\$f" IsReadOnly $false; if ((Get-Sha "$Game\$f") -ne (Get-Sha "$old\$f")) { throw "Backup check failed: $f" } } }
        foreach ($f in $files) { Set-File "$new\$f" "$Game\$f"; Say "[install] $f" }
    }
    exit 0
} catch { Say "[FAILED] $($_.Exception.Message)"; exit 1 }
