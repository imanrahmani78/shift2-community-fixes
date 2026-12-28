<#
Optional: enlarge the gauges, HUD and menu pictures with an AI upscaler (Real-ESRGAN) instead of the built-in filter.
  .\ai\Upscale.ps1 -Setup     once: downloads PyTorch, Spandrel, Pillow, NumPy and the model into work\ai (about 800 MB on disk). Needs Python 3.12 or newer.
  .\ai\Upscale.ps1            enlarges the pictures from YOUR copy of the game. Then run Install.bat as usual.
Delete work\ai\up and install again to go back to the built-in filter. Run this before installing, or keep the work folder so it can read the originals.
#>
param([string]$Game, [string[]]$Part = @('hud','menus','menuart'), [int]$Jobs = 2, [switch]$Setup)
$ErrorActionPreference = 'Stop'; . "$(Split-Path $PSScriptRoot)\src\Find-Game.ps1"; if (!$Game) { $Game = Find-Game }; if (!$Game) { throw 'Shift 2 not found. Add -Game "C:\path\to\the game".' }; $ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot; $ai = "$root\work\ai"; $py = "$ai\venv\Scripts\python.exe"; $model = "$ai\models\realesr-general-x4v3.pth"
. "$root\src\Find-Python.ps1"
if ($Setup) {
    [void](New-Item -ItemType Directory -Force "$ai\models")
    if (!(Test-Path -LiteralPath $py)) { $base = Find-Python; if (!$base) { throw 'Python 3.12 or newer (64-bit) not found. Run Setup.bat, or install it from python.org.' }; & $base -m venv "$ai\venv"; if ($LASTEXITCODE) { throw 'Creating the Python environment failed' } }
    & $py -m pip install --only-binary=:all: --index-url https://pypi.org/simple -r "$PSScriptRoot\requirements.txt"; if ($LASTEXITCODE) { throw 'Installing the Python packages failed' }
    if (!(Test-Path -LiteralPath $model)) { Invoke-WebRequest 'https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/realesr-general-x4v3.pth' -OutFile $model -UseBasicParsing }
    if ((Get-FileHash -LiteralPath $model).Hash -ne '8DC7EDB9AC80CCDC30C3A5DCA6616509367F05FBC184AD95B731F05BECE96292') { Remove-Item -LiteralPath $model; throw 'The model file is not the expected one' }
    'Ready. Now run .\ai\Upscale.ps1'; return
}
if (!(Test-Path -LiteralPath $py) -or !(Test-Path -LiteralPath $model)) { throw 'Run .\ai\Upscale.ps1 -Setup first' }
Add-Type -ReferencedAssemblies System.Drawing -Path "$root\src\Bff.cs", "$root\src\Upscale.cs"
$index = New-Object Collections.ArrayList; $fix = Import-PowerShellDataFile "$root\fixes.psd1"; $sha = [Security.Cryptography.SHA1]::Create()
[void](New-Item -ItemType Directory -Force "$ai\src", "$ai\up", "$ai\ai_only")
foreach ($p in $Part) { foreach ($pk in $fix.Textures[$p].Keys) {
    if ($fix.Larger[$pk]) { continue }   # rebuilt from larger originals in the game, which is better
    $file = "$root\work\originals\Pakfiles\$pk"; if (!(Test-Path -LiteralPath $file)) { $file = "$Game\Pakfiles\$pk" }
    $b = [IO.File]::ReadAllBytes($file); $es = [Bff]::List($b)
    foreach ($n in $fix.Textures[$p][$pk].Keys) {
        $scale = $fix.Textures[$p][$pk][$n][0]; if ($scale -isnot [int]) { continue }
        foreach ($e in $es | Where-Object { if ($n -eq '*') { $_.Ext -eq 'dds' } else { $_.Name -like $n } }) {
            $d = [Bff]::Get($b, $e); $id = ([BitConverter]::ToString($sha.ComputeHash($d)) -replace '-', '').ToLower()
            [void]$index.Add([pscustomobject]@{ id = "${id}_x$scale"; pack = $pk; name = $e.Name })
            $f = "$ai\src\${id}_x$scale.png"; if (!(Test-Path -LiteralPath $f)) { [Hd]::ToPng($d, $f) } } } } }
$threads = [Math]::Max(1, [int]([Environment]::ProcessorCount * 0.75 / $Jobs))
$run = foreach ($i in 0..($Jobs - 1)) { $q = Start-Process $py -PassThru -NoNewWindow -ArgumentList '-I', "`"$PSScriptRoot\upscale.py`"", "`"$model`"", "`"$ai\src`"", "`"$ai\up`"", $i, $Jobs, $threads; [void]$q.Handle; $q }
foreach ($q in $run) { $q.WaitForExit(); if ($q.ExitCode) { throw 'Upscaling failed, see the messages above' } }
# Flags and track badges: real pictures instead of guesses. The flags are in assets\flags.
$index | Export-Csv "$ai\index.csv" -NoTypeInformation -Encoding UTF8
foreach ($e in $index) { if ($e.pack -match 'BADGES' -or $e.name -match 'regionflags000') { if ((Test-Path -LiteralPath "$ai\up\$($e.id).png") -and !(Test-Path -LiteralPath "$ai\ai_only\$($e.id).png")) { Copy-Item -LiteralPath "$ai\up\$($e.id).png" "$ai\ai_only" } } }
if ($Part -contains 'menuart') {
    & $py -I "$PSScriptRoot\repaint.py" flags $ai; if ($LASTEXITCODE) { throw 'Repainting flags failed' }
    $n = [Math]::Max(1, [Math]::Min(5, [int]([Environment]::ProcessorCount / 3))); $env:OPENBLAS_NUM_THREADS = '2'
    $run = foreach ($i in 0..($n - 1)) { $q = Start-Process $py -PassThru -NoNewWindow -ArgumentList '-I', "`"$PSScriptRoot\repaint.py`"", 'badges', "`"$ai`"", $i, $n; [void]$q.Handle; $q }
    foreach ($q in $run) { $q.WaitForExit(); if ($q.ExitCode) { throw 'Repainting badges failed' } }
}
if ($Part -contains 'menus') { & $py -I "$PSScriptRoot\repaint.py" sheet $ai; if ($LASTEXITCODE) { throw 'Repainting the flag sheet failed' } }
& $py -I "$PSScriptRoot\repaint.py" smooth $ai; if ($LASTEXITCODE) { throw 'Repainting failed' }
"Done: $(@(Get-ChildItem "$ai\up\*.png").Count) pictures. Now run Install.bat."