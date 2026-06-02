param(
    [switch]$Clean,
    [switch]$Extreme,
    [switch]$DryRun,
    [switch]$InstallStartup,
    [switch]$UninstallStartup,
    [switch]$Report
)

. "$PSScriptRoot\Src\RAM_COLLECTOR.Core.ps1"
RC-RequireAdmin

if ($InstallStartup) {
    RC-InstallStartupTask
    Write-Host "RAM COLLECTOR startup guard installed."
    exit
}

if ($UninstallStartup) {
    RC-UninstallStartupTask
    Write-Host "RAM COLLECTOR startup guard removed."
    exit
}

if ($Report) {
    $out = RC-ExportReport
    Write-Host "Report saved: $out"
    exit
}

if ($Clean) {
    $result = RC-RunCleanup -Extreme:$Extreme -DryRun:$DryRun
    $result | Format-List
    exit
}

RC-GetCandidateProcesses -Extreme:$Extreme | Select-Object -First 40 | Format-Table -AutoSize
