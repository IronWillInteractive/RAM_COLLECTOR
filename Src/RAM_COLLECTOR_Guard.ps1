. "$PSScriptRoot\RAM_COLLECTOR.Core.ps1"

RC-RequireAdmin
RC-Log "Startup guard boot window started." | Out-Null

# Startup guard repeats for a few minutes to catch respawns.
$end = (Get-Date).AddMinutes(5)
while ((Get-Date) -lt $end) {
    RC-RunCleanup -Extreme:$false -SkipStartupRemoval:$false | Out-Null
    Start-Sleep -Seconds 10
}

RC-Log "Startup guard boot window finished." | Out-Null
