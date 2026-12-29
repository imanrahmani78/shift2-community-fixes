# The setup window behind "START HERE.bat". It only collects choices and runs Setup.ps1, Shift2Fix.ps1 and Tuner.ps1.
param([string]$Game, [string]$Preview, [string]$PreviewState, [int]$ScreenHeight)   # -Preview saves a picture of the window and closes it, for tests
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace Native -Name Screen -MemberDefinition '[DllImport("user32")] public static extern bool SetProcessDPIAware();'
[void][Native.Screen]::SetProcessDPIAware(); [Windows.Forms.Application]::EnableVisualStyles()
. "$PSScriptRoot\src\Find-Game.ps1"; . "$PSScriptRoot\src\Find-Python.ps1"; . "$PSScriptRoot\src\Read-Progress.ps1"
$work = "$PSScriptRoot\work"; $log = "$work\window-log.txt"; [void](New-Item -ItemType Directory -Force $work)
$dark = [Drawing.Color]::FromArgb(24, 26, 30); $panel = [Drawing.Color]::FromArgb(38, 41, 47); $white = [Drawing.Color]::White; $grey = [Drawing.Color]::FromArgb(190, 194, 200); $gold = [Drawing.Color]::FromArgb(255, 196, 46)
function Test-Game([string]$d) { $d -and (Test-Path -LiteralPath "$d\Pakfiles\MenuTextures.bff") -and (Test-Path -LiteralPath "$d\shift2u.exe") }
function Test-Same([string]$a, [string]$b) { (Test-Path -LiteralPath $a) -and (Test-Path -LiteralPath $b) -and (Get-FileHash -LiteralPath $a).Hash -eq (Get-FileHash -LiteralPath $b).Hash }
function Show-Message([string]$text, [string]$buttons = 'OK', [string]$icon = 'Information') { [Windows.Forms.MessageBox]::Show($form, $text, 'Shift 2 Community Fixes', $buttons, $icon) }
if (!$Game) { $Game = Find-Game }

$form = New-Object Windows.Forms.Form; $form.Text = 'Shift 2 Community Fixes'; $form.BackColor = $dark; $form.ForeColor = $white; $form.Font = New-Object Drawing.Font 'Segoe UI', 10.5
$form.FormBorderStyle = 'FixedSingle'; $form.MaximizeBox = $false; $form.StartPosition = 'CenterScreen'; $form.AutoSize = $true; $form.AutoSizeMode = 'GrowAndShrink'
$em = $form.Font.Height; $wide = $em * 34
$page = New-Object Windows.Forms.FlowLayoutPanel; $page.FlowDirection = 'TopDown'; $page.WrapContents = $false; $page.AutoSize = $true; $page.AutoSizeMode = 'GrowAndShrink'; $page.Padding = New-Object Windows.Forms.Padding ($em); $form.Controls.Add($page)
function Add-Text($to, [string]$text, $color = $white, [single]$size = 10.5, [string]$style = 'Regular') {
    $l = New-Object Windows.Forms.Label; $l.Text = $text; $l.ForeColor = $color; $l.AutoSize = $true; $l.MaximumSize = New-Object Drawing.Size $wide, 0; $l.Font = New-Object Drawing.Font 'Segoe UI', $size, ([Drawing.FontStyle]$style); $l.Margin = New-Object Windows.Forms.Padding 0, 0, 0, ([int]($em * .35)); $to.Controls.Add($l); $l }
function Add-Choice($to, [string]$kind, [string]$text, [string]$more, [bool]$on) {
    $c = New-Object "Windows.Forms.$kind"; $c.Text = $text; $c.Checked = $on; $c.AutoSize = $true; $c.Font = New-Object Drawing.Font 'Segoe UI', 11, ([Drawing.FontStyle]::Bold); $c.Margin = New-Object Windows.Forms.Padding 0; $to.Controls.Add($c)
    $l = Add-Text $to $more $grey 9.5; $l.Margin = New-Object Windows.Forms.Padding ([int]($em * 1.1)), 0, 0, ([int]($em * .5)); $l.MaximumSize = New-Object Drawing.Size ($wide - $em * 3), 0; $c }
function Add-Group([string]$title) {
    [void](Add-Text $page $title $gold 11 'Bold'); $g = New-Object Windows.Forms.FlowLayoutPanel; $g.FlowDirection = 'TopDown'; $g.WrapContents = $false; $g.BackColor = $panel; $g.AutoSize = $true; $g.AutoSizeMode = 'GrowAndShrink'
    $g.MinimumSize = New-Object Drawing.Size $wide, 0; $g.Padding = New-Object Windows.Forms.Padding ([int]($em * .6)); $g.Margin = New-Object Windows.Forms.Padding 0, 0, 0, ([int]($em * .7)); $page.Controls.Add($g); $g }
function Add-Button($to, [string]$text, [bool]$main, [scriptblock]$do) {
    $b = New-Object Windows.Forms.Button; $b.Text = $text; $b.AutoSize = $true; $b.FlatStyle = 'Flat'; $b.Padding = New-Object Windows.Forms.Padding ([int]($em * .5)), ([int]($em * .15)), ([int]($em * .5)), ([int]($em * .15)); $b.Margin = New-Object Windows.Forms.Padding 0, 0, ([int]($em * .5)), 0
    if ($main) { $b.BackColor = $gold; $b.ForeColor = [Drawing.Color]::Black; $b.Font = New-Object Drawing.Font 'Segoe UI', 11, ([Drawing.FontStyle]::Bold) } else { $b.BackColor = $panel }; $b.Add_Click($do); $to.Controls.Add($b); $b }
function Add-Row { $f = New-Object Windows.Forms.FlowLayoutPanel; $f.AutoSize = $true; $f.WrapContents = $false; $f.Margin = New-Object Windows.Forms.Padding 0, 0, 0, ([int]($em * .4)); $page.Controls.Add($f); $f }

[void](Add-Text $page 'Shift 2 Community Fixes' $white 18 'Bold')
$found = Add-Text $page '' $grey; $pick = Add-Button (Add-Row) 'Choose the game folder...' $false { Select-Game }
$g1 = Add-Group '1.  How much do you want to improve?'
$hd = Add-Choice $g1 RadioButton 'Recommended' 'Sharper menus, dials, car interiors and cars, new button icons, less blur, more smoke. Takes an hour or more while your PC works by itself. Needs 10 GB.' $true
$basic = Add-Choice $g1 RadioButton 'Quick' 'The same fixes with simpler sharpening and no car pictures. Takes a few minutes. Needs 3 GB.' $false
$full = Add-Choice $g1 RadioButton 'Everything' 'Recommended, plus race liveries and track surfaces. Takes several hours. Needs 25 GB. Still new, so less tested.' $false
$g2 = Add-Group '2.  Extras'
$fast = Add-Choice $g2 CheckBox 'Smoother performance' 'Makes a second way to start the game that uses modern graphics software (DXVK) and more memory. Your installed game stays as it is.' $true
$icon = Add-Choice $g2 CheckBox 'Desktop icon' 'Starts the game full screen, with the F9 settings window and button icons that follow your keyboard or gamepad.' $true
$colour = Add-Choice $g2 CheckBox 'Richer colours' 'Slightly deeper shadows and stronger colours.' $true
$sound = Add-Choice $g2 CheckBox 'Louder engines' 'No muffled sound in the helmet view, and you hear your rivals better.' $true
$rivals = Add-Choice $g2 CheckBox 'Consistent rivals' 'Keeps your chosen AI difficulty steady instead of rubber-banding.' $true
$driving = Add-Choice $g2 CheckBox 'Community driving & car fixes' 'Fixes data mistakes across 154 cars and adds community handling. Switchable back to Original or Car fixes anytime in F9.' $true
$bar = New-Object Windows.Forms.ProgressBar; $bar.Width = $wide; $bar.Height = [int]($em * .8); $bar.Visible = $false; $bar.Margin = New-Object Windows.Forms.Padding 0, 0, 0, ([int]($em * .4)); $page.Controls.Add($bar)
$state = Add-Text $page '' $white 11; $row = Add-Row
$go = Add-Button $row 'Install' $true { Start-Install }; $play = Add-Button $row 'Play' $false { Start-Game }; $undo = Add-Button $row 'Undo everything' $false { Start-Undo }; $stop = Add-Button $row 'Stop' $false { Stop-Work }; $stop.Visible = $false
$details = Add-Button $row 'Details' $false { if (Test-Path -LiteralPath $log) { Start-Process notepad.exe "`"$log`"" } }

$script:job = $null; $script:kind = ''; $script:began = $null
function Update-Window([string]$message) {
    $ok = Test-Game $Game; $busy = $null -ne $script:job; $installed = $ok -and (Test-Same "$work\new\Pakfiles\MenuTextures.bff" "$Game\Pakfiles\MenuTextures.bff")
    $found.Text = if ($ok) { "Your game: $Game" } else { 'Shift 2 Unleashed was not found on this PC. Click the button and choose the folder that holds shift2u.exe.' }
    $pick.Visible = !$ok -and !$busy; $g1.Enabled = $g2.Enabled = !$busy; $go.Enabled = $ok -and !$busy; $go.Text = if ($installed) { 'Install again' } else { 'Install' }
    $play.Enabled = $ok -and !$busy; $undo.Enabled = $ok -and !$busy -and (Test-Path -LiteralPath "$work\originals"); $bar.Visible = $busy; $stop.Visible = $busy -and $script:kind -eq 'install'; $details.Visible = Test-Path -LiteralPath $log
    $state.Text = if ($message) { $message } elseif (!$ok) { '' } elseif ($installed) { 'The fixes are installed. Click Play.' } else { 'Ready. Choose what you want and click Install. Every original file is kept, so you can always go back.' } }
function Select-Game { $d = New-Object Windows.Forms.FolderBrowserDialog; $d.Description = 'Choose the folder that holds shift2u.exe'; if ($d.ShowDialog($form) -eq 'OK') { if (Test-Game $d.SelectedPath) { $script:Game = $d.SelectedPath } else { [void](Show-Message 'That folder does not hold Shift 2 Unleashed. Look for the folder with shift2u.exe and Pakfiles in it.' OK Warning) } }; Update-Window }
function Test-Closed { if (Get-Process shift2u -ErrorAction SilentlyContinue) { [void](Show-Message 'Shift 2 is running. Close the game first, then try again.' OK Warning); return $false }; $true }
function Start-Work([string]$what, [string]$command) {
    $script:kind = $what; $script:began = Get-Date; $code = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes("`$ProgressPreference = 'SilentlyContinue'; $command; exit `$LASTEXITCODE"))
    $script:job = Start-Process powershell.exe -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError "$work\window-errors.txt" -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $code; $null = $script:job.Handle
    $bar.Style = 'Marquee'; Update-Window 'Starting...'; $timer.Start() }
function Get-Quoted([string]$s) { "'" + ($s -replace "'", "''") + "'" }
function Start-Install {
    if (!(Test-Closed)) { return }; $mode = if ($basic.Checked) { 'Basic' } elseif ($full.Checked) { 'Full' } else { 'HD' }; $need = @{ Basic = 3; HD = 10; Full = 25 }[$mode]
    $free = [int]((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($PSScriptRoot))).AvailableFreeSpace / 1GB); if ($free -lt $need) { [void](Show-Message "This choice needs about $need GB of free space, and there is $free GB left. Free some space or choose Quick." OK Warning); return }
    $get = @()
    if ($mode -ne 'Basic' -and !(Test-Path -LiteralPath "$work\ai\venv\Scripts\python.exe")) { if (!(Find-Python)) { $get += '- Python 3.13, a free program that runs the picture tool. It is installed for your Windows account only. Clicking Yes accepts its licence and the terms of the Windows package source (winget).' }; $get += '- The picture tool, from python.org''s package site and GitHub (about 1 GB on disk).' }
    if ($fast.Checked -and !(Test-Path -LiteralPath "$work\dxvk\dxvk-3.2.1.tar.gz")) { $get += '- DXVK, from GitHub (18 MB).' }
    $physx = ((Test-Path -LiteralPath "${env:ProgramFiles(x86)}\NVIDIA Corporation\PhysX\Common\PhysXLoader.dll") -or (Test-Path -LiteralPath "$env:SystemRoot\SysWOW64\PhysXLoader.dll")) -and [bool](Get-ChildItem -LiteralPath "${env:ProgramFiles(x86)}\NVIDIA Corporation\PhysX\Engine" -Directory -Filter 'v2.8*' -ErrorAction SilentlyContinue)
    $text = "This changes files in your game folder and keeps a copy of every original.`n`n"; if ($get) { $text += "It downloads:`n$($get -join "`n")`n`n" }
    if (!$physx) { $text += "Note: NVIDIA PhysX Legacy (2.8) was not found. If Career mode crashes on Windows 10/11, install NVIDIA PhysX Legacy System Software from nvidia.com.`n`n" }
    $text += "Near the end, Windows asks for permission. Click Yes there. Keep the PC on and do not start the game until it is finished.`n`nStart now?"; if ((Show-Message $text YesNo Question) -ne 'Yes') { return }
    $o = @($(if ($colour.Checked) { 'colour' }), $(if ($sound.Checked) { 'sound' }), $(if ($rivals.Checked) { 'rivals' }), $(if ($driving.Checked) { 'driving' }) | Where-Object { $_ }); if (!$o) { $o = @('none') }
    Start-Work install "& $(Get-Quoted "$PSScriptRoot\Setup.ps1") -Mode $mode -Yes -Options $($o -join ',') -Game $(Get-Quoted $Game)$(if ($fast.Checked) { ' -Fast' })$(if ($icon.Checked) { ' -Shortcut' })" }
function Start-Undo { if (!(Test-Closed)) { return }; if ((Show-Message "This puts every original game file back. Windows asks for permission: click Yes.`n`nYour saved games are not touched. Continue?" YesNo Question) -eq 'Yes') { Start-Work undo "& $(Get-Quoted "$PSScriptRoot\Shift2Fix.ps1") -Action Undo -All -Game $(Get-Quoted $Game)" } }
function Start-Game { $d = if (Test-Path -LiteralPath "$work\fast\shift2u.exe") { "$work\fast" } else { $Game }; Start-Process powershell.exe -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\Tuner.ps1`" -Play -Game `"$d`""; $state.Text = 'Starting the game. In the game, press F9 for the settings window.' }
function Stop-Work { if ((Show-Message 'Stop now? Finished pictures are kept, and Install continues from there next time.' YesNo Question) -eq 'Yes' -and $script:job -and !$script:job.HasExited) { $script:kind = 'stopped'; & "$env:SystemRoot\System32\taskkill.exe" /PID $script:job.Id /T /F 2>&1 | Out-Null } }
function Read-Log { if (!(Test-Path -LiteralPath $log)) { return @() }; $s = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite'); try { $r = New-Object IO.StreamReader $s; @($r.ReadToEnd() -split "`r?`n" | Where-Object { $_.Trim() }) } finally { $s.Dispose() } }
$timer = New-Object Windows.Forms.Timer; $timer.Interval = 1500
$timer.Add_Tick({
    $lines = Read-Log
    if ($script:job.HasExited) { $timer.Stop(); $code = $script:job.ExitCode; $what = $script:kind; $script:job = $null; $script:kind = ''
        if ($what -eq 'stopped') { Update-Window 'Stopped. Click Install to continue where it left off.' }
        elseif ($code -eq 0) { Update-Window $(if ($what -eq 'undo') { 'Done. Your game is back to how it was.' } else { "Finished. Click Play to start the game." }) }
        else { $why = $lines | Where-Object { $_ -match '^\[FAILED\]' } | Select-Object -Last 1; if (!$why) { $why = $lines | Select-Object -Last 1 }; Update-Window "It did not finish. $($why -replace '^\[FAILED\]\s*')`nYou can click the button again to continue. Details shows the full report." }
        return }
    $p = Read-Progress $lines; if ($script:kind -eq 'undo') { $state.Text = 'Putting your original files back...'; return }
    $stop.Enabled = $p.CanStop; if ($p.Percent -ge 0) { $bar.Style = 'Continuous'; $bar.Value = $p.Percent } else { $bar.Style = 'Marquee' }; $state.Text = $p.Text })
$form.Add_FormClosing({ if ($script:job -and !$script:job.HasExited) { [void](Show-Message 'Work is still going on. Click Stop first, or wait until it is finished.' OK Warning); $_.Cancel = $true } })
Update-Window
# Small screens: a fixed height with a scroll bar
$tall = if ($ScreenHeight) { $ScreenHeight } else { [Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Height }
if ($form.PreferredSize.Height -gt $tall) { $size = $form.PreferredSize; $form.AutoSize = $false; $form.AutoScroll = $true; $form.Size = New-Object Drawing.Size ($size.Width + [Windows.Forms.SystemInformation]::VerticalScrollBarWidth), $tall }
if ($Preview) { if ($PreviewState) { $bar.Visible = $true; $bar.Value = 42; $state.Text = $PreviewState; $stop.Visible = $true; $go.Enabled = $play.Enabled = $undo.Enabled = $false }
    $form.ShowInTaskbar = $false; $form.StartPosition = 'Manual'; $form.Location = New-Object Drawing.Point -20000, -20000; $form.Show(); [Windows.Forms.Application]::DoEvents(); $b = New-Object Drawing.Bitmap $form.Width, $form.Height; $form.DrawToBitmap($b, (New-Object Drawing.Rectangle 0, 0, $form.Width, $form.Height)); $b.Save($Preview); $form.Dispose(); return }
[void]$form.ShowDialog()
