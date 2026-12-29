<#
Optional faster version, made in work\fast. The installed game is not changed.
  .\Fast.ps1            make it: a copy of the game's program files that may use 4 GB of memory instead of 2, plus DXVK (DirectX 9 through Vulkan)
  .\Fast.ps1 -Play      start it, borderless, with the camera tuner on F9
  .\Fast.ps1 -Remove    delete it again
It uses the installed game's data, saves and fixes. Needs a graphics card with Vulkan 1.3. If the copy does not start, use the normal game:
the copy protection may not accept the changed file on every edition, and this project does not work around that.
#>
param([string]$Game, [switch]$Play, [switch]$Remove)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; . "$PSScriptRoot\src\Find-Game.ps1"
$dir = "$PSScriptRoot\work\fast"; $dx = "$PSScriptRoot\work\dxvk"
$url = 'https://github.com/doitsujin/dxvk/releases/download/v3.2.1/dxvk-3.2.1.tar.gz'; $hash = '18798917339C189A6B310F7F72A52FB85BBFFC3B2C947B7934B5D271E522405C'
if (Get-Process shift2u -ErrorAction SilentlyContinue) { throw 'Shift 2 is running. Close it first.' }
if ($Remove) {
    if (!(Test-Path -LiteralPath $dir)) { 'Nothing to remove.'; return }
    # The folders in here are links to the real game. Delete only the links, never what they point to.
    foreach ($d in Get-ChildItem -LiteralPath $dir -Directory -Force) { if (!($d.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "$($d.FullName) is not a link. Nothing deleted, please look at it." } }
    foreach ($d in Get-ChildItem -LiteralPath $dir -Directory -Force) { [IO.Directory]::Delete($d.FullName, $false) }
    foreach ($f in Get-ChildItem -LiteralPath $dir -File -Force) { $f.IsReadOnly = $false; $f.Delete() }
    [IO.Directory]::Delete($dir, $false); 'Removed.'; return
}
if ($Play -and !(Test-Path -LiteralPath "$dir\shift2u.exe")) { 'The faster version is not made yet. Making it now.'; & $PSCommandPath -Game $Game }
if ($Play) {
    if (!(Test-Path -LiteralPath "$dir\shift2u.exe")) { throw 'Run .\Fast.ps1 first.' }
    Start-Process powershell -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\Tuner.ps1`" -Play -Game `"$dir`""; return
}
if (!$Game) { $Game = Find-Game }; if (!$Game) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }; $Game = $Game.TrimEnd('\')
if (!(Test-Path -LiteralPath "$env:SystemRoot\SysWOW64\vulkan-1.dll")) { throw 'Vulkan is missing. Update your graphics driver first.' }
$dll = "$dx\dxvk-3.2.1\x32\d3d9.dll"; $tar = "$dx\dxvk-3.2.1.tar.gz"; [void](New-Item -ItemType Directory -Force $dx, $dir)
if (!(Test-Path -LiteralPath $tar)) { 'Downloading DXVK 3.2.1 (18 MB)...'; [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; Invoke-WebRequest $url -OutFile $tar -UseBasicParsing }
if ((Get-FileHash -LiteralPath $tar).Hash -ne $hash) { Remove-Item -LiteralPath $tar; throw 'The DXVK download is not the expected file' }
& "$env:SystemRoot\System32\tar.exe" -xzf $tar -C $dx dxvk-3.2.1/x32/d3d9.dll; if ($LASTEXITCODE -or !(Test-Path -LiteralPath $dll)) { throw 'Unpacking DXVK failed' }
foreach ($f in Get-ChildItem -LiteralPath $Game -File) { if ($f.Name -notin 'd3d9.dll', 'DinputLog.txt') { $t = "$dir\$($f.Name)"; if (Test-Path -LiteralPath $t) { Set-ItemProperty -LiteralPath $t IsReadOnly $false }; Copy-Item -LiteralPath $f.FullName $t -Force; Set-ItemProperty -LiteralPath $t IsReadOnly $false } }
foreach ($d in Get-ChildItem -LiteralPath $Game -Directory) { if (!(Test-Path -LiteralPath "$dir\$($d.Name)")) { [void](New-Item -ItemType Junction -Path "$dir\$($d.Name)" -Target $d.FullName) } }
# One flag in the program's header tells Windows that it can use addresses above 2 GB
$exe = "$dir\shift2u.exe"; $b = [IO.File]::ReadAllBytes($exe); $pe = [BitConverter]::ToInt32($b, 0x3C)
if ([BitConverter]::ToUInt32($b, $pe) -ne 0x4550 -or [BitConverter]::ToUInt16($b, $pe + 4) -ne 0x14C) { throw 'shift2u.exe is not the expected 32-bit program' }
$b[$pe + 22] = $b[$pe + 22] -bor 0x20; [IO.File]::WriteAllBytes($exe, $b)
Copy-Item -LiteralPath $dll "$dir\d3d9.dll" -Force
if (!(Test-Path -LiteralPath "$dir\dxvk.conf")) { [IO.File]::WriteAllText("$dir\dxvk.conf", "# Force full 16x anisotropic filtering on roads and track surfaces`r`nd3d9.samplerAnisotropy = 16`r`n# d3d9.maxFrameRate = 120   # uncomment on 144 Hz+ monitors if very high FPS causes physics glitches`r`n# remove the # below to show the frame rate and memory in a corner`r`n# dxvk.hud = fps,memory`r`n") }
'Ready. Start it with PlayFast.bat'