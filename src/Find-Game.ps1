# Finds the installed game: the game's own registry entry first, then Steam libraries and the usual EA folders
function Find-Game {
    $dirs = @(); $k = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Electronic Arts\SHIFT 2 UNLEASHED' -ErrorAction SilentlyContinue; if ($k.'Install Dir') { $dirs += $k.'Install Dir'.TrimEnd('\') }
    $roots = @()
    foreach ($k in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $p = Get-ItemProperty $k -ErrorAction SilentlyContinue
        foreach ($s in $p.SteamPath, $p.InstallPath) { if ($s) {
            $roots += $s; $v = Join-Path $s 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $v) { [regex]::Matches([IO.File]::ReadAllText($v), '"path"\s+"([^"]+)"') | ForEach-Object { $roots += $_.Groups[1].Value -replace '\\\\','\' } } } }
    }
    $parents = @($roots | ForEach-Object { "$_\steamapps\common" })
    foreach ($pf in $env:ProgramFiles, ${env:ProgramFiles(x86)}) { if ($pf) { $parents += "$pf\EA Games", "$pf\Electronic Arts", "$pf\Origin Games" } }
    foreach ($p in $parents) { if (Test-Path -LiteralPath $p) { $dirs += @(Get-ChildItem -LiteralPath $p -Directory | ForEach-Object { $_.FullName }) } }
    foreach ($d in $dirs) { if ((Test-Path -LiteralPath "$d\Pakfiles\MenuTextures.bff") -and (Test-Path -LiteralPath "$d\shift2u.exe")) { return $d } }
}