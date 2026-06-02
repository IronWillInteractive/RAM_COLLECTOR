Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. "$PSScriptRoot\Src\RAM_COLLECTOR.Core.ps1"

if (-not (RC-IsAdmin)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "RAM COLLECTOR - UE5 / Blender Workstation RAM Guard"
$form.Size = New-Object System.Drawing.Size(1100, 760)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(13,17,23)
$form.ForeColor = [System.Drawing.Color]::White
$form.Font = New-Object System.Drawing.Font("Segoe UI", 10)

$title = New-Object System.Windows.Forms.Label
$title.Text = "RAM COLLECTOR"
$title.Font = New-Object System.Drawing.Font("Consolas", 28, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(0, 255, 170)
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(20, 15)
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "Aggressive workstation cleanup for Unreal Engine 5, Blender, Chrome/Opera, and Discord."
$subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$subtitle.ForeColor = [System.Drawing.Color]::FromArgb(180, 190, 200)
$subtitle.AutoSize = $true
$subtitle.Location = New-Object System.Drawing.Point(25, 65)
$form.Controls.Add($subtitle)

$memLabel = New-Object System.Windows.Forms.Label
$memLabel.Font = New-Object System.Drawing.Font("Consolas", 14, [System.Drawing.FontStyle]::Bold)
$memLabel.ForeColor = [System.Drawing.Color]::FromArgb(255, 214, 102)
$memLabel.AutoSize = $true
$memLabel.Location = New-Object System.Drawing.Point(25, 100)
$form.Controls.Add($memLabel)

$list = New-Object System.Windows.Forms.ListView
$list.View = "Details"
$list.FullRowSelect = $true
$list.GridLines = $true
$list.BackColor = [System.Drawing.Color]::FromArgb(22,27,34)
$list.ForeColor = [System.Drawing.Color]::White
$list.Location = New-Object System.Drawing.Point(25, 150)
$list.Size = New-Object System.Drawing.Size(1030, 360)
$list.Columns.Add("Action", 120) | Out-Null
$list.Columns.Add("Category", 190) | Out-Null
$list.Columns.Add("Process", 250) | Out-Null
$list.Columns.Add("PID", 80) | Out-Null
$list.Columns.Add("RAM MB", 100) | Out-Null
$list.Columns.Add("Path", 520) | Out-Null
$form.Controls.Add($list)

$output = New-Object System.Windows.Forms.TextBox
$output.Multiline = $true
$output.ScrollBars = "Vertical"
$output.ReadOnly = $true
$output.BackColor = [System.Drawing.Color]::FromArgb(5,8,12)
$output.ForeColor = [System.Drawing.Color]::FromArgb(200,255,220)
$output.Font = New-Object System.Drawing.Font("Consolas", 9)
$output.Location = New-Object System.Drawing.Point(25, 530)
$output.Size = New-Object System.Drawing.Size(1030, 145)
$form.Controls.Add($output)

function UI-Log($msg) {
    $output.AppendText("$(Get-Date -Format HH:mm:ss)  $msg`r`n")
}

function UI-Refresh {
    $mem = RC-GetMemorySnapshot
    $cacheText = if ($null -ne $mem.CacheGB) { " | Cache: $($mem.CacheGB) GB" } else { "" }
    $memLabel.Text = "RAM: Used $($mem.UsedGB)/$($mem.TotalGB) GB ($($mem.UsedPercent)%) | Free: $($mem.FreeGB) GB$cacheText"

    $list.Items.Clear()
    $rows = RC-GetCandidateProcesses -Extreme:$chkExtreme.Checked -ExtremeMinMB ([int]$numExtreme.Value) | Select-Object -First 90
    foreach ($p in $rows) {
        $item = New-Object System.Windows.Forms.ListViewItem($p.Action)
        $item.SubItems.Add($p.Category) | Out-Null
        $item.SubItems.Add($p.Name) | Out-Null
        $item.SubItems.Add([string]$p.Id) | Out-Null
        $item.SubItems.Add([string]$p.RAM_MB) | Out-Null
        $item.SubItems.Add([string]$p.Path) | Out-Null

        if ($p.Action -eq "Kill") { $item.BackColor = [System.Drawing.Color]::FromArgb(80,25,25) }
        elseif ($p.Action -eq "Review/Kill") { $item.BackColor = [System.Drawing.Color]::FromArgb(80,60,20) }
        elseif ($p.Action -eq "Keep") { $item.BackColor = [System.Drawing.Color]::FromArgb(20,55,35) }
        elseif ($p.Action -eq "Never Kill") { $item.BackColor = [System.Drawing.Color]::FromArgb(28,35,48) }

        $list.Items.Add($item) | Out-Null
    }
}

$btnScan = New-Object System.Windows.Forms.Button
$btnScan.Text = "SCAN"
$btnScan.Location = New-Object System.Drawing.Point(25, 690)
$btnScan.Size = New-Object System.Drawing.Size(115, 32)
$btnScan.Add_Click({ UI-Refresh; UI-Log "Scan complete." })
$form.Controls.Add($btnScan)

$btnClean = New-Object System.Windows.Forms.Button
$btnClean.Text = "CLEAN NOW"
$btnClean.Location = New-Object System.Drawing.Point(150, 690)
$btnClean.Size = New-Object System.Drawing.Size(130, 32)
$btnClean.BackColor = [System.Drawing.Color]::FromArgb(0,120,80)
$btnClean.ForeColor = [System.Drawing.Color]::White
$btnClean.Add_Click({
    UI-Log "Cleanup started..."
    $r = RC-RunCleanup -Extreme:$chkExtreme.Checked
    UI-Log "Done. Free RAM gain: $($r.FreeGainGB) GB | Killed: $($r.KilledCount) | Trimmed: $($r.TrimmedCount) | Services: $($r.ServiceCount)"
    UI-Refresh
})
$form.Controls.Add($btnClean)

$btnDry = New-Object System.Windows.Forms.Button
$btnDry.Text = "DRY RUN"
$btnDry.Location = New-Object System.Drawing.Point(290, 690)
$btnDry.Size = New-Object System.Drawing.Size(115, 32)
$btnDry.Add_Click({
    UI-Log "Dry run started..."
    $r = RC-RunCleanup -Extreme:$chkExtreme.Checked -DryRun
    UI-Log "Dry run done. Would kill: $($r.KilledCount) | Would trim: $($r.TrimmedCount) | Would touch services: $($r.ServiceCount)"
    UI-Refresh
})
$form.Controls.Add($btnDry)

$btnInstall = New-Object System.Windows.Forms.Button
$btnInstall.Text = "INSTALL STARTUP GUARD"
$btnInstall.Location = New-Object System.Drawing.Point(415, 690)
$btnInstall.Size = New-Object System.Drawing.Size(190, 32)
$btnInstall.Add_Click({ RC-InstallStartupTask; UI-Log "Startup guard installed." })
$form.Controls.Add($btnInstall)

$btnUninstall = New-Object System.Windows.Forms.Button
$btnUninstall.Text = "REMOVE GUARD"
$btnUninstall.Location = New-Object System.Drawing.Point(615, 690)
$btnUninstall.Size = New-Object System.Drawing.Size(135, 32)
$btnUninstall.Add_Click({ RC-UninstallStartupTask; UI-Log "Startup guard removed." })
$form.Controls.Add($btnUninstall)

$btnReport = New-Object System.Windows.Forms.Button
$btnReport.Text = "EXPORT REPORT"
$btnReport.Location = New-Object System.Drawing.Point(760, 690)
$btnReport.Size = New-Object System.Drawing.Size(135, 32)
$btnReport.Add_Click({ $p = RC-ExportReport; UI-Log "Report saved: $p" })
$form.Controls.Add($btnReport)

$btnWinViper = New-Object System.Windows.Forms.Button
$btnWinViper.Text = "WIN-VIPER"
$btnWinViper.Location = New-Object System.Drawing.Point(905, 690)
$btnWinViper.Size = New-Object System.Drawing.Size(115, 32)
$btnWinViper.Add_Click({ Start-Process "https://github.com/IronWillInteractive/WIN-VIPER" })
$form.Controls.Add($btnWinViper)

$chkExtreme = New-Object System.Windows.Forms.CheckBox
$chkExtreme.Text = "Extreme review mode"
$chkExtreme.Checked = $false
$chkExtreme.AutoSize = $true
$chkExtreme.Location = New-Object System.Drawing.Point(760, 105)
$chkExtreme.ForeColor = [System.Drawing.Color]::FromArgb(255, 180, 90)
$form.Controls.Add($chkExtreme)

$numExtreme = New-Object System.Windows.Forms.NumericUpDown
$numExtreme.Minimum = 80
$numExtreme.Maximum = 2000
$numExtreme.Value = 180
$numExtreme.Increment = 20
$numExtreme.Location = New-Object System.Drawing.Point(925, 103)
$numExtreme.Width = 70
$form.Controls.Add($numExtreme)

$lblExtreme = New-Object System.Windows.Forms.Label
$lblExtreme.Text = "MB+"
$lblExtreme.Location = New-Object System.Drawing.Point(1000, 107)
$lblExtreme.AutoSize = $true
$lblExtreme.ForeColor = [System.Drawing.Color]::FromArgb(255, 180, 90)
$form.Controls.Add($lblExtreme)

UI-Log "RAM COLLECTOR loaded. Use DRY RUN first on unknown PCs."
UI-Log "Allowed work apps: UE5, Blender, Discord, Chrome, Opera/Opera GX, Epic, common IDE/build tools."
UI-Refresh

[void]$form.ShowDialog()
