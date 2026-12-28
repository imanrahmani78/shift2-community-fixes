# Turns the lines that Setup.ps1 has written so far into one plain sentence and a percentage (-1 = not known)
function Read-Progress([string[]]$lines) {
    $names = [ordered]@{ 'AI tools' = 'Downloading the picture tool'; 'Menus, HUD and dials' = 'Improving menus and dials'; 'Cars' = 'Improving cars'; 'Faster version' = 'Making the smoother version'; 'Building' = 'Building your files, then Windows asks for permission: click Yes'; 'Desktop icon' = 'Making the desktop icon' }
    $step = 'Getting ready'; $percent = -1; $canStop = $true; $minutes = -1; $shards = @{}
    foreach ($l in $lines) {
        if ($l -match '^== (.+)$') { $t = $Matches[1]; $shards = @{}; foreach ($k in $names.Keys) { if ($t.StartsWith($k)) { $step = $names[$k]; $canStop = $k -ne 'Building' -and $k -ne 'Desktop icon' } } }
        elseif ($l -match '^shard (\d+): (\d+)/(\d+) after (\d+)s') { $shards[$Matches[1]] = [int]$Matches[2], [int]$Matches[3], [int]$Matches[4] } }
    if ($shards.Count) {
        $done = 0; $all = 0; $left = 0
        foreach ($s in $shards.Values) { $done += $s[0]; $all += $s[1]; if ($s[0]) { $left = [Math]::Max($left, $s[2] / $s[0] * ($s[1] - $s[0])) } }
        if ($all) { $percent = [Math]::Min(100, [int](100 * $done / $all)); $minutes = [int][Math]::Ceiling($left / 60) } }
    $text = "$step..."; if ($percent -ge 0) { $text = "$step`: $percent% of this step, about $(if ($minutes -gt 90) { "$([Math]::Round($minutes / 60, 1)) hours" } else { "$([Math]::Max(1, $minutes)) minutes" }) left" }
    New-Object psobject -Property @{ Text = $text; Percent = $percent; CanStop = $canStop }
}
