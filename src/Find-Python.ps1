# Path of a working 64-bit Python 3.12 or newer. The 'python' that Windows ships only opens the Store, so each one is tried.
function Find-Python {
    $c = @('py', 'python', 'python3') + @(Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:ProgramFiles\Python3*\python.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object { $_.FullName })
    foreach ($p in $c) { if (Get-Command $p -ErrorAction SilentlyContinue) {
        try { $o = & $p -c 'import sys,struct;print(sys.executable if sys.version_info>=(3,12) and struct.calcsize(chr(80))==8 else str())' 2>$null } catch { $o = $null }
        if ($o -and (Test-Path -LiteralPath "$o".Trim())) { return "$o".Trim() } } }
}