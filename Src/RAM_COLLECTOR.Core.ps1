# RAM COLLECTOR Core
# Windows 11 workstation RAM recovery / process guard for UE5 + Blender workflows.
# Built-in dependencies only: PowerShell + .NET WinForms.

$Global:RC_Root = Split-Path -Parent $PSScriptRoot
if (-not $Global:RC_Root) { $Global:RC_Root = Split-Path -Parent $PSCommandPath }
$Global:RC_Data = "$env:ProgramData\RAM_COLLECTOR"
$Global:RC_LogDir = Join-Path $Global:RC_Data "Logs"
$Global:RC_ConfigDir = Join-Path $Global:RC_Data "Config"
New-Item -ItemType Directory -Force -Path $Global:RC_LogDir | Out-Null
New-Item -ItemType Directory -Force -Path $Global:RC_ConfigDir | Out-Null

$Global:RC_LogFile = Join-Path $Global:RC_LogDir ("RAM_COLLECTOR_" + (Get-Date -Format "yyyy-MM-dd") + ".log")

function RC-IsAdmin {
    return ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )
}

function RC-RequireAdmin {
    if (-not (RC-IsAdmin)) {
        Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        exit
    }
}

function RC-Log([string]$Message) {
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $Message"
    Add-Content -Path $Global:RC_LogFile -Value $line -Encoding UTF8
    return $line
}

function RC-LoadConfig {
    $userCfg = Join-Path $Global:RC_ConfigDir "profile.json"
    if (-not (Test-Path $userCfg)) {
        $defaultCfg = Join-Path $Global:RC_Root "Config\RAM_COLLECTOR.default.json"
        if (Test-Path $defaultCfg) {
            Copy-Item $defaultCfg $userCfg -Force
        }
    }
    return Get-Content $userCfg -Raw | ConvertFrom-Json
}

function RC-SaveConfig($Config) {
    $userCfg = Join-Path $Global:RC_ConfigDir "profile.json"
    $Config | ConvertTo-Json -Depth 8 | Set-Content $userCfg -Encoding UTF8
}

function RC-GetMemorySnapshot {
    $os = Get-CimInstance Win32_OperatingSystem
    $cs = Get-CimInstance Win32_ComputerSystem
    $total = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
    $free = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    $used = [math]::Round($total - $free, 2)
    $pct = [math]::Round(($used / $total) * 100, 1)
    $cache = $null
    try { $cache = [math]::Round((Get-Counter '\Memory\Cache Bytes').CounterSamples.CookedValue / 1GB, 2) } catch {}
    [pscustomobject]@{
        TotalGB = $total
        UsedGB = $used
        FreeGB = $free
        UsedPercent = $pct
        CacheGB = $cache
        Time = Get-Date
    }
}

function RC-GetProtectedProcessNames {
    # Hard safety list. These are never killed by RAM Collector.
    return @(
        "System","Idle","Registry","smss","csrss","wininit","winlogon","services","lsass","LsaIso",
        "svchost","fontdrvhost","WUDFHost","dwm","explorer","conhost","OpenConsole","WindowsTerminal",
        "cmd","powershell","pwsh","Taskmgr","ShellHost","sihost","taskhostw","RuntimeBroker",
        "audiodg","ctfmon","TextInputHost","StartMenuExperienceHost",
        "SecurityHealthSystray","SecurityHealthService","MsMpEng","MpDefenderCoreService","NisSrv","smartscreen",
        "NVDisplay.Container","nvcontainer","RtkAudUService64","atieclxx","atiesrxx","amdfendrsr",
        "Memory Compression","Secure System","WmiPrvSE","unsecapp","ApplicationFrameHost"
    )
}

function RC-GetAllowedWorkApps {
    return @(
        "UnrealEditor","UnrealEditor-Cmd","ShaderCompileWorker","UnrealBuildTool","LiveCodingConsole",
        "blender","blender-launcher",
        "chrome","opera","opera_gx","launcher","Discord","Update",
        "EpicGamesLauncher","EpicWebHelper","CrashReportClient",
        "devenv","Code","Code - Insiders","rider64","clion64","idea64","webstorm64","pycharm64",
        "MSBuild","cl","link","node","npm","pnpm","bun","python","pythonw","rustc","cargo","git"
    )
}

function RC-GetKnownBloatProcesses {
    return @(
        # HP / OMEN
        "OmenCommandCenterBackground","OmenInstallMonitor","OmenCap","OverlayHelper","AppHelperCap","NetworkCap",
        "SysInfoCap","DiagsCap","HPMediaNetwork","HPSystemEventUtilityHost","HPSystemEventUtilityBackground",
        "HpseuHostLauncher","HPSEU_Host_Launcher","HPJumpStartBridge","HPWuSchd2","HPCommRecovery","HPNotifications",
        # Dell
        "DellSupportAssistRemedationService","SupportAssistAgent","Dell.TechHub","Dell.DCF.UA.Bradbury.API.SubAgent",
        "DellDataManager","Dell.Update.SubAgent","DellOptimizer","DellInstrumentation",
        # Lenovo
        "LenovoVantageService","Lenovo.Modern.ImController","LenovoUtility","LenovoHotkeys","LenovoVantage",
        # ASUS / MSI / Acer / RGB
        "ArmouryCrate.UserSessionHelper","ArmourySocketServer","ArmourySwAgent","LightingService","ROG Live Service",
        "MSI.CentralServer","MSI_Central_Service","MSICompanion","Mystic_Light_Service","Aac3572DramHal_x64",
        "AcerCareCenter","ACCStd","QuickAccessService",
        # Microsoft consumer background
        "PhoneExperienceHost","CrossDeviceService","CrossDeviceResume","BridgeCommunication","WidgetBoard","WidgetService",
        "MicrosoftStartFeedProvider","YourPhone","OneDrive","FileCoAuth","SearchHost",
        # PowerToys / CmdPal
        "PowerToys","PowerToys.PowerLauncher","PowerToys.ColorPickerUI","PowerToys.Peek.UI","PowerToys.Awake",
        "PowerToys.FancyZones","PowerToys.KeyboardManager","PowerToys.AlwaysOnTop","PowerToys.CropAndLock","Microsoft.CmdPal.UI",
        # NVIDIA non-driver utilities / overlay
        "NvOAWrapperCache","NVIDIA Broadcast","NVIDIA Share","NVIDIA Web Helper","NVIDIA App","nvsphelper64",
        # Launchers/social/updaters/browsers commonly unwanted at workstation boot
        "Revolt","GameRanger","Xfire","CCleanerBrowser","CCleanerBrowserCrashHandler","Vpn","CLMediaServer",
        "PowerDVD20Agent","WSUpdateHelper","Elements Auto Creations 2025","AdobePSE25AutoAnalyzer","Otter",
        "com.otterai.desktop","Creative Cloud","CCXProcess","Adobe Desktop Service","AdobeIPCBroker",
        "Teams","ms-teams","Steam","steamwebhelper","EADesktop","EABackgroundService","Battle.net","Battle.net Helper",
        "GalaxyClient","GOG Galaxy Notifications Renderer","RiotClientServices","EpicOnlineServices"
    )
}

function RC-GetKnownBloatServices {
    return @(
        "HPAppHelperCap","HPDiagsCap","HPNetworkCap","HPSysInfoCap",
        "SysMain","WSearch","PhoneSvc","WpnService","OneSyncSvc","CDPUserSvc",
        "DellClientManagementService","SupportAssistAgent","DellTechHub","DellOptimizer",
        "LenovoVantageService","ImControllerService","LenovoVantageService",
        "LightingService","ArmouryCrateService","ROG Live Service","MSI_Central_Service",
        "AdobeARMservice","AGMService","AGSService","ClickToRunSvc"
    )
}

function RC-TestNameMatch([string]$Name, [string[]]$List) {
    foreach ($item in $List) {
        if ($Name -ieq $item) { return $true }
    }
    return $false
}

function RC-GetCandidateProcesses {
    param(
        [switch]$Extreme,
        [int]$ExtremeMinMB = 120
    )

    $protected = RC-GetProtectedProcessNames
    $allowed = RC-GetAllowedWorkApps
    $bloat = RC-GetKnownBloatProcesses

    Get-Process | ForEach-Object {
        $name = $_.ProcessName
        $ram = [math]::Round($_.WS / 1MB, 1)
        $category = "Unknown"
        $action = "Keep"

        if (RC-TestNameMatch $name $protected) {
            $category = "Windows/Core"
            $action = "Never Kill"
        } elseif (RC-TestNameMatch $name $allowed) {
            $category = "Allowed Work App"
            $action = "Keep"
        } elseif (RC-TestNameMatch $name $bloat) {
            $category = "Known Bloat/Background"
            $action = "Kill"
        } elseif ($Extreme -and $ram -ge $ExtremeMinMB) {
            $category = "Extreme Candidate"
            $action = "Review/Kill"
        }

        [pscustomobject]@{
            Name = $name
            Id = $_.Id
            RAM_MB = $ram
            Category = $category
            Action = $action
            Path = try { $_.Path } catch { "" }
        }
    } | Sort-Object RAM_MB -Descending
}

function RC-KillKnownBloat {
    param(
        [switch]$Extreme,
        [int]$ExtremeMinMB = 180,
        [switch]$DryRun
    )

    $candidates = RC-GetCandidateProcesses -Extreme:$Extreme -ExtremeMinMB $ExtremeMinMB
    $targets = $candidates | Where-Object {
        $_.Action -eq "Kill" -or ($Extreme -and $_.Action -eq "Review/Kill")
    }

    $killed = @()
    foreach ($t in $targets) {
        if ($DryRun) {
            RC-Log "DRY RUN would kill: $($t.Name) PID $($t.Id) RAM $($t.RAM_MB) MB Category $($t.Category)" | Out-Null
            $killed += $t
            continue
        }
        try {
            Stop-Process -Id $t.Id -Force -ErrorAction Stop
            RC-Log "Killed: $($t.Name) PID $($t.Id) RAM $($t.RAM_MB) MB Category $($t.Category)" | Out-Null
            $killed += $t
        } catch {
            RC-Log "Failed kill: $($t.Name) PID $($t.Id) $($_.Exception.Message)" | Out-Null
        }
    }
    return $killed
}

function RC-DisableKnownServices {
    param([switch]$DryRun)
    $services = RC-GetKnownBloatServices
    $changed = @()

    foreach ($svc in $services) {
        $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
        if ($s) {
            if ($DryRun) {
                RC-Log "DRY RUN would stop/disable service: $svc status=$($s.Status)" | Out-Null
                $changed += [pscustomobject]@{Name=$svc;Status=$s.Status;Action="Would Stop/Disable"}
            } else {
                Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
                Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
                RC-Log "Stopped/disabled service: $svc" | Out-Null
                $changed += [pscustomobject]@{Name=$svc;Status=$s.Status;Action="Stopped/Disabled"}
            }
        }
    }
    return $changed
}

function RC-TrimWorkingSets {
    param([switch]$DryRun)

    $sig = @"
using System;
using System.Runtime.InteropServices;
public static class RamCollectorNative {
    [DllImport("psapi.dll")]
    public static extern bool EmptyWorkingSet(IntPtr hProcess);
}
"@
    try { Add-Type $sig -ErrorAction SilentlyContinue } catch {}

    $protected = RC-GetProtectedProcessNames
    $allowed = RC-GetAllowedWorkApps
    $trimmed = @()

    Get-Process | Sort-Object WS -Descending | ForEach-Object {
        $name = $_.ProcessName
        if ((RC-TestNameMatch $name $protected) -or (RC-TestNameMatch $name $allowed)) { return }
        if ($_.WS -lt 50MB) { return }

        if ($DryRun) {
            $trimmed += [pscustomobject]@{Name=$name;Id=$_.Id;RAM_MB=[math]::Round($_.WS/1MB,1);Action="Would Trim"}
        } else {
            try {
                [RamCollectorNative]::EmptyWorkingSet($_.Handle) | Out-Null
                $trimmed += [pscustomobject]@{Name=$name;Id=$_.Id;RAM_MB=[math]::Round($_.WS/1MB,1);Action="Trimmed"}
                RC-Log "Trimmed working set: $name PID $($_.Id)" | Out-Null
            } catch {}
        }
    }
    return $trimmed
}

function RC-RemoveStartupBloat {
    param([switch]$DryRun)

    $names = @(
        "Opera GX Stable","com.otterai.desktop","CCleanerBrowserAutoLaunch_12CBC2A19E1762F02CFF7AAF03CDEB5B",
        "AVG Secure VPN","CyberlinkPowerPlayerMediaServer","PowerDVD20Agent","WSUpdateHelper","AdobePSE25AutoAnalyzer",
        "HPSEU_Host_Launcher","OneDrive","GameRanger","Xfire","Reallusion Hub","Send to OneNote","NVIDIA Broadcast",
        "Revolt","StartRLCMS","PowerToys","Microsoft PowerToys","CmdPal","Command Palette","Teams","Microsoft Teams",
        "Creative Cloud","Adobe Creative Cloud","Steam","EA app","Battle.net","Riot Client"
    )

    $runPaths = @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
    )

    $removed = @()
    foreach ($path in $runPaths) {
        foreach ($name in $names) {
            try {
                $prop = Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
                if ($prop) {
                    if (-not $DryRun) { Remove-ItemProperty -Path $path -Name $name -Force -ErrorAction SilentlyContinue }
                    $removed += [pscustomobject]@{Name=$name;Location=$path;Action= if($DryRun){"Would Remove"}else{"Removed"}}
                    RC-Log "$($removed[-1].Action) startup: $name from $path" | Out-Null
                }
            } catch {}
        }
    }

    return $removed
}

function RC-SetPerformancePlan {
    param([switch]$DryRun)
    if (-not $DryRun) {
        powercfg /setactive SCHEME_MIN | Out-Null
        RC-Log "Set power plan: High Performance" | Out-Null
    }
}

function RC-RunCleanup {
    param(
        [switch]$Extreme,
        [switch]$DryRun,
        [switch]$SkipServiceDisable,
        [switch]$SkipStartupRemoval
    )

    $before = RC-GetMemorySnapshot
    RC-Log "Cleanup start. Extreme=$Extreme DryRun=$DryRun BeforeUsed=$($before.UsedGB)GB Free=$($before.FreeGB)GB" | Out-Null

    RC-SetPerformancePlan -DryRun:$DryRun
    if (-not $SkipServiceDisable) { $svc = RC-DisableKnownServices -DryRun:$DryRun }
    if (-not $SkipStartupRemoval) { $startup = RC-RemoveStartupBloat -DryRun:$DryRun }
    $killed = RC-KillKnownBloat -Extreme:$Extreme -DryRun:$DryRun
    Start-Sleep -Milliseconds 600
    $trimmed = RC-TrimWorkingSets -DryRun:$DryRun

    Start-Sleep -Seconds 1
    $after = RC-GetMemorySnapshot

    $gain = [math]::Round($after.FreeGB - $before.FreeGB, 2)
    $result = [pscustomobject]@{
        Before = $before
        After = $after
        FreeGainGB = $gain
        KilledCount = @($killed).Count
        TrimmedCount = @($trimmed).Count
        ServiceCount = @($svc).Count
        StartupRemovedCount = @($startup).Count
    }

    RC-Log "Cleanup done. AfterUsed=$($after.UsedGB)GB Free=$($after.FreeGB)GB Gain=$gain GB Killed=$($result.KilledCount) Trimmed=$($result.TrimmedCount)" | Out-Null
    return $result
}

function RC-InstallStartupTask {
    RC-RequireAdmin
    $target = Join-Path $Global:RC_Data "RAM_COLLECTOR_Guard.ps1"
    $guardSrc = Join-Path $Global:RC_Root "Src\RAM_COLLECTOR_Guard.ps1"
    Copy-Item $guardSrc $target -Force
    schtasks /Create /TN "RAM COLLECTOR Startup Guard" /SC ONLOGON /RL HIGHEST /F /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$target`"" | Out-Null
    RC-Log "Installed startup guard task." | Out-Null
}

function RC-UninstallStartupTask {
    RC-RequireAdmin
    schtasks /Delete /TN "RAM COLLECTOR Startup Guard" /F | Out-Null
    RC-Log "Uninstalled startup guard task." | Out-Null
}

function RC-ExportReport {
    $stamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $out = Join-Path ([Environment]::GetFolderPath("Desktop")) "RAM_COLLECTOR_Report_$stamp.txt"
    $mem = RC-GetMemorySnapshot
    $procs = RC-GetCandidateProcesses | Select-Object -First 60 | Format-Table -AutoSize | Out-String
    $startup = Get-CimInstance Win32_StartupCommand | Select-Object Name,Command | Format-Table -AutoSize | Out-String
    $services = RC-GetKnownBloatServices | ForEach-Object { Get-Service $_ -ErrorAction SilentlyContinue } | Select-Object Name,Status,StartType | Format-Table -AutoSize | Out-String

    @"
RAM COLLECTOR REPORT
Time: $(Get-Date)

MEMORY
Total: $($mem.TotalGB) GB
Used:  $($mem.UsedGB) GB
Free:  $($mem.FreeGB) GB
Cache: $($mem.CacheGB) GB

DIRECT READ
$(
if ($mem.FreeGB -ge 10) { "Excellent. Plenty of RAM free for UE5/Blender." }
elseif ($mem.FreeGB -ge 8) { "Good. You can work, but keep browser tabs reasonable." }
elseif ($mem.FreeGB -ge 6) { "Usable. UE5/Blender will work, but heavy projects may choke." }
else { "Bad. Too much RAM is already gone before the work starts." }
)

TOP PROCESSES / CLASSIFICATION
$procs

KNOWN SERVICES
$services

STARTUP ITEMS
$startup

Pair with WIN-VIPER for deeper Windows debloating:
https://github.com/IronWillInteractive/WIN-VIPER
"@ | Set-Content $out -Encoding UTF8

    return $out
}
