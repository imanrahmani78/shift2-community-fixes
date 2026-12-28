# Self-contained checks. Uses made-up data only, no game files needed.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Add-Type -ReferencedAssemblies System.Drawing -Path "$root\src\Bff.cs", "$root\src\Upscale.cs", "$root\src\Match.cs", "$root\src\Prompts.cs"
$script:bad = 0
function Assert($name, $ok) { if ($ok) { "PASS $name" } else { "FAIL $name"; $script:bad++ } }
function Put([byte[]]$b, [int]$at, [byte[]]$v) { [Array]::Copy($v, 0, $b, $at, $v.Length) }

# A small uncompressed 8x8 RGBA image: left half white, right half black, fully opaque
$dds = New-Object byte[] (128 + 256)
Put $dds 0 ([Text.Encoding]::ASCII.GetBytes('DDS '))
foreach ($p in @(4,124),@(12,8),@(16,8),@(76,32),@(80,0x41),@(88,32),@(92,0xFF0000)) { Put $dds $p[0] ([BitConverter]::GetBytes([int]$p[1])) }
for ($i = 0; $i -lt 64; $i++) { $v = if ($i % 8 -lt 4) { 255 } else { 0 }; Put $dds (128 + 4 * $i) ([byte[]]($v, $v, $v, 255)) }

$big = [Hd]::Make($dds, 4, 1.8)
Assert 'enlarged to 32x32 DXT5' ([Dds]::Info($big) -eq '32x32 DXT5 mips 0')
$w = 0; $h = 0; $px = [Dds]::Dec($big, [ref]$w, [ref]$h)
Assert 'colours and opacity kept' ($px[0] -gt 245 -and $px[31 * 4] -lt 10 -and $px[3] -eq 255)
Assert 'CRC-32 standard value' ([Bff]::Crc([Text.Encoding]::ASCII.GetBytes('123456789'), 0, 9) -eq 3421780262)

# A picture cut from a larger one must be found again at the right place
$W0 = 320; $H0 = 180; $raw = New-Object byte[] ($W0 * $H0 * 4)
for ($y = 0; $y -lt $H0; $y++) { for ($x = 0; $x -lt $W0; $x++) { $v = [byte](128 + 60 * [Math]::Sin($x / 17) + 55 * [Math]::Cos($y / 11 + $x / 40)); $z = ($y * $W0 + $x) * 4; $raw[$z] = $v; $raw[$z + 1] = $v; $raw[$z + 2] = $v; $raw[$z + 3] = 255 } }
$large = [Hd]::Save($raw, $W0, $H0, $false, $true); Assert 'opaque pictures saved as DXT1' ([Dds]::Info($large) -eq '320x180 DXT1 mips 0')
$cut = [Larger]::Cut($large, 60, 20, 120, 140, 60, 70, $true); $q = [Larger]::Find($cut, $large)
Assert 'crop is found' ($q[4] -gt 0.97 -and [Math]::Abs($q[0] - 60) -le 3 -and [Math]::Abs($q[1] - 20) -le 3)

# A made-up pack with two stored files
$n = 2; $toc = 42 * $n; $nb = 0x438 + $toc; $first = 4096
$names = 'gui\a.dds', 'gui\b.txt'; $data = $dds, [Text.Encoding]::ASCII.GetBytes('hello')
$pack = New-Object byte[] ($first + 2048 + 5)
Put $pack 0 ([Text.Encoding]::ASCII.GetBytes(' KAP')); Put $pack 8 ([BitConverter]::GetBytes($n))
Put $pack 0x118 ([BitConverter]::GetBytes($toc)); Put $pack 0x120 ([BitConverter]::GetBytes(0x308 + 64))
$at = 0
for ($i = 0; $i -lt $n; $i++) {
    $o = 0x130 + 42 * $i; $off = $first + 2048 * $i
    Put $pack ($o + 8) ([BitConverter]::GetBytes([long]$off)); Put $pack ($o + 16) ([BitConverter]::GetBytes($data[$i].Length)); Put $pack ($o + 20) ([BitConverter]::GetBytes($data[$i].Length))
    Put $pack ($o + 34) ([BitConverter]::GetBytes([uint32](4294967295 - [Bff]::Crc($data[$i], 0, $data[$i].Length))))
    Put $pack ($o + 38) ([Text.Encoding]::ASCII.GetBytes($names[$i].Substring($names[$i].Length - 3)))
    Put $pack $off $data[$i]
    Put $pack ($nb + 16 * $i) ([BitConverter]::GetBytes([long]$at)); $s = $nb + 16 * $n + $at
    $pack[$s] = $names[$i].Length; Put $pack ($s + 1) ([Text.Encoding]::ASCII.GetBytes($names[$i])); $at += 1 + $names[$i].Length
}
$es = [Bff]::List($pack)
Assert 'names read' ((@($es | ForEach-Object Name) -join ',') -eq 'gui\a.dds,gui\b.txt')
$rep = New-Object 'Collections.Generic.Dictionary[int,byte[]]'; $rep.Add(0, $big)
$out = [Hd]::Rebuild($pack, $rep)
Assert 'rebuilt pack is consistent' ([Hd]::Check($pack, $out, $rep) -eq 'unchanged 1, replaced 1, bad 0')
$out[[int][Bff]::List($out)[1].Off] = 0
Assert 'damage is detected' ([Hd]::Check($pack, $out, $rep) -match 'bad 1$')

# Text: the letter edge stays in place and gets steeper
$fd = New-Object byte[] (128 + 4); foreach ($p in @(12,2),@(16,2),@(88,8)) { Put $fd $p[0] ([BitConverter]::GetBytes([int]$p[1])) }; Put $fd 128 ([byte[]](0, 107, 127, 147))
Assert 'text edge steeper, not moved' (([Prompts]::Text($fd, 1.5)[128..131] -join ',') -eq '0,97,127,157')
# Buttons: right size, replaced cell differs, neighbouring cell does not
$sheet = New-Object byte[] (512 * 512 * 4); $sd = [Hd]::Save($sheet, 512, 512, $false, $false); $sb = [Prompts]::Sheet($sd, 2, "$root\assets\xbox", @{ '1,0' = 'A|6CC24A|0.8' })
$px = [Dds]::Dec($sb, [ref]$w, [ref]$h); Assert 'button drawn in its own cell only' ($w -eq 1024 -and $px[(48 * 1024 + 96 + 48 - 20) * 4 + 3] -gt 200 -and $px[(48 * 1024 + 48) * 4 + 3] -eq 0)

$cfg = Import-PowerShellDataFile "$root\fixes.psd1"
Assert 'settings file loads' ($cfg.Textures.Count -eq 10 -and !($cfg.Options | Where-Object { !$cfg.Textures[$_] }) -and $cfg.Smoke.Files.Count -eq 6 -and $cfg.Controller.Count -eq 6)
# Settings: only the named view changes; car distances are never lowered
$ast = [Management.Automation.Language.Parser]::ParseFile("$root\Shift2Fix.ps1", [ref]$null, [ref]$null)
$ast.FindAll({ param($a) $a -is [Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -in 'Edit-Settings','Edit-CarDetail','Edit-HudSize','Edit-Colour','Get-ButtonMap' }, $true) | ForEach-Object { . ([scriptblock]::Create($_.Extent.Text)) }
$inv = [Globalization.CultureInfo]::InvariantCulture; $fix = $cfg
Assert 'only the named view changes' ((Edit-Settings '<v><view name="a"><range value="1" /></view><view name="b"><range value="1" /></view></v>' @{ 'b > range@value' = '9' }) -ceq '<v><view name="a"><range value="1" /></view><view name="b"><range value="9" /></view></v>')
Assert 'only the named block changes' ((Edit-Settings '<d><prop name="Name" data="A" /><prop name="S" data="1" /></data><prop name="Name" data="B" /><prop name="S" data="1" /></data>' @{ 'B : S' = '9' }) -ceq '<d><prop name="Name" data="A" /><prop name="S" data="1" /></data><prop name="Name" data="B" /><prop name="S" data="9" /></data>')
Assert 'digital displays drawn larger' ((Edit-HudSize '<Object width="5"><GUI file="a" width="256" height="128" replace="B" /></Object>' 3) -ceq '<Object width="5"><GUI file="a" width="768" height="384" replace="B" /></Object>')
Assert 'setting names with signs and spaces' ((Edit-Settings '<prop name="Name" data="" /><prop name="First 10+s" data="6" /><prop name="First 10" data="1" /></data>' @{ ' : First 10+s' = '0' }) -ceq '<prop name="Name" data="" /><prop name="First 10+s" data="0" /><prop name="First 10" data="1" /></data>')
$fix = $cfg; $colour = Edit-Colour '<Filters><Defaults default="None" preHUD="None" /><!-- Various Scratch filters --></Filters>'
Assert 'colour filter is switched on and defined' ($colour -match 'default="None" preHUD="Community"' -and ([xml]$colour).Filters.Filter.name -eq 'Community')
Assert 'contact list has no repeats' (@($cfg.Contact | Select-Object -Unique).Count -eq 42)
Assert 'car distances only go up' ((Edit-CarDetail '<ENTRY substring="X" LODA="10.0" LODB="60.0" LODC="500.0" />') -ceq '<ENTRY substring="X" LODA="100.0" LODB="200.0" LODC="500.0" />')
$map = Get-ButtonMap $cfg; $icons = $map.Values | ForEach-Object { "$root\assets\$(($_ -split '\|')[0]).png" }
Assert 'keyboard icons have their own cells' ($map.Count -eq $cfg.Buttons.Count + $cfg.BootButtons.Count + $cfg.Keys.Count -and !($cfg.Keys.Values | Where-Object { [int]($_ -split '[,|]')[1] -lt 7 }))
Assert 'every button icon exists' (!($icons | Where-Object { !(Test-Path -LiteralPath $_) }))
# Tuner: the display switch changes one character and can be put back
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms -Path "$root\src\Tuner.cs", "$root\src\LiveButtons.cs"
$tmp = Join-Path ([IO.Path]::GetTempPath()) "shift2fix-test-$PID"; [void](New-Item -ItemType Directory -Force $tmp); $gc = "$tmp\g.xml"; $line = '<prop name="Windowed" type="Fct" /><prop name="Windowed" windowed="0" />'
[IO.File]::WriteAllText($gc, $line); [Borderless]::Set($gc, "$tmp\b.xml", $true)
Assert 'borderless switch on' ([Borderless]::IsOn($gc) -and [IO.File]::ReadAllText($gc) -ceq $line.Replace('windowed="0"', 'windowed="1"') -and [IO.File]::ReadAllText("$tmp\b.xml") -ceq $line)
[Borderless]::Set($gc, "$tmp\b.xml", $false); Assert 'borderless switch off' ([IO.File]::ReadAllText($gc) -ceq $line)
Remove-Item "$tmp\g.xml", "$tmp\b.xml"; Remove-Item $tmp
Assert 'presets stay in range' (!(@(foreach ($p in [TunerForm]::PresetValues) { for ($i = 0; $i -lt 4; $i++) { if ($p[$i] -lt [TunerForm]::Min[$i] -or $p[$i] -gt [TunerForm]::Max[$i]) { 1 } } }).Count))
# Live buttons, on a made-up element in this process: a real one changes and changes back, one with another tag stays as it is
Add-Type -Namespace T -Name Mem -MemberDefinition '[DllImport("kernel32")] public static extern IntPtr VirtualAlloc(IntPtr a, IntPtr n, uint t, uint p);'
Assert 'every key has a slot tag that exists' (!($cfg.KeyTags.Keys | Where-Object { !$cfg.Keys[$_] }))
$at = [T.Mem]::VirtualAlloc([IntPtr]0x2A000000, [IntPtr]65536, 0x3000, 4)
if ($at -ne [IntPtr]::Zero) {
    $slots = New-Object 'Collections.Generic.Dictionary[uint32,LiveButtons+Slot]'; [LiveButtons]::Add($slots, 'C9ACD1A5', '8,2', '6,7')
    $pad = [single[]](0.75, 0.1875, 0.84375, 0.28125)
    foreach ($o in 256, 512) { $a = [long]$at + $o; [Runtime.InteropServices.Marshal]::WriteInt32([IntPtr]$a, 0xE124C8); [Runtime.InteropServices.Marshal]::WriteInt32([IntPtr]($a + 8), [int]($a - 0x78))
        [Runtime.InteropServices.Marshal]::Copy($pad, 0, [IntPtr]($a + 16), 4); [Runtime.InteropServices.Marshal]::WriteInt32([IntPtr]($a + 52), $(if ($o -eq 256) { 0xC9ACD1A5 } else { 0x11111111 })) }
    function Get-Rect($o) { $v = New-Object single[] 4; [Runtime.InteropServices.Marshal]::Copy([IntPtr]([long]$at + $o + 16), $v, 0, 4); $v -join ';' }
    $live = New-Object LiveButtons $PID, $slots; $n = $live.Scan(); [void]$live.Show($true); $k = Get-Rect 256; $other = Get-Rect 512; [void]$live.Show($false)
    Assert 'live buttons switch and switch back' ($n -eq 1 -and $k -eq '0.5625;0.65625;0.65625;0.75' -and (Get-Rect 256) -eq ($pad -join ';'))
    Assert 'other pictures are left alone' ($other -eq ($pad -join ';')); $live.Dispose()
} else { 'SKIP live buttons: test memory not available' }
$scr = New-Object Drawing.Rectangle 0, 0, 3840, 2160; Assert 'game fills the screen exactly unless the tuner is open' ([TunerForm]::Area($scr, $false) -eq $scr -and [TunerForm]::Area($scr, $true).Height -eq 2161)
$kr = New-Object TunerForm+KeyRepeat; Assert 'F9 counts once per press, F8 repeats while held' ((@($kr.Step(4, $true, 0), $kr.Step(4, $true, 900), $kr.Step(4, $false, 950), $kr.Step(4, $true, 1000), $kr.Step(3, $true, 0), $kr.Step(3, $true, 100), $kr.Step(3, $true, 500)) -join ',') -eq 'True,False,False,True,True,False,True')
Assert 'tuner keys do not count as keyboard use' (![LastInput]::Counts(0x78) -and [LastInput]::Counts(13))
if ($script:bad) { "$($script:bad) failed"; exit 1 } else { 'All passed'; exit 0 }
