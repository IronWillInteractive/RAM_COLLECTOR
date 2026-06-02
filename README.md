# 🛡️ RAM COLLECTOR 🧹

<div align="center">

### Aggressive RAM Recovery & Background Process Guard for Windows 11 Workstations

[![Company](https://img.shields.io/badge/Iron%20Will%20Interactive-Official%20Tool-00ffaa?style=for-the-badge)](https://gamedev44.github.io/IronWill/)
[![Author](https://img.shields.io/badge/Author-Asterisk-ff0055?style=for-the-badge)](https://gamedev44.github.io/IronWill/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2011-0078d4?style=for-the-badge\&logo=windows11\&logoColor=white)](#)
[![PowerShell](https://img.shields.io/badge/PowerShell-Core%20Engine-5391FE?style=for-the-badge\&logo=powershell\&logoColor=white)](#)
[![Batch](https://img.shields.io/badge/Batch-Launcher%20Scripts-222222?style=for-the-badge\&logo=windowsterminal\&logoColor=white)](#)
[![UE5](https://img.shields.io/badge/Unreal%20Engine%205-Optimized-0E1128?style=for-the-badge\&logo=unrealengine\&logoColor=white)](#)
[![Blender](https://img.shields.io/badge/Blender-Workflow%20Ready-F5792A?style=for-the-badge\&logo=blender\&logoColor=white)](#)
[![Discord](https://img.shields.io/badge/Discord-Allowlisted-5865F2?style=for-the-badge\&logo=discord\&logoColor=white)](#)
[![Chrome](https://img.shields.io/badge/Chrome-Allowlisted-4285F4?style=for-the-badge\&logo=googlechrome\&logoColor=white)](#)
[![Opera GX](https://img.shields.io/badge/Opera%20GX-Allowlisted-FF1B2D?style=for-the-badge\&logo=opera\&logoColor=white)](#)
[![WIN-VIPER](https://img.shields.io/badge/Pairs%20With-WIN--VIPER-39ff14?style=for-the-badge)](https://github.com/IronWillInteractive/WIN-VIPER)

### ⚙️ Built by Iron Will Interactive

**Author:** Asterisk
**Company:** Iron Will Interactive

🌐 Website: https://gamedev44.github.io/IronWill/
🐍 Companion Tool: https://github.com/IronWillInteractive/WIN-VIPER

</div>

---

# 📚 Table of Contents

* [Overview](#overview)
* [Main Goal](#main-goal)
* [Recommended Usage Order](#recommended-usage-order)
* [Daily Usage](#daily-usage)
* [Generate Reports](#generate-reports)
* [Removing Startup Guard](#removing-startup-guard)
* [Files](#files)
* [Safety Model](#safety-model)
* [Never Kill](#never-kill)
* [Allowed Work Apps](#allowed-work-apps)
* [Known Bloat / Background](#known-bloat--background)
* [Extreme Review Mode](#extreme-review-mode)
* [Logs](#logs)
* [WIN-VIPER Integration](#win-viper-integration)
* [Credits](#credits)

---

# Overview

RAM COLLECTOR is a Windows 11 workstation cleanup and startup guard designed specifically for creators, developers, Unreal Engine users, Blender artists, and power users.

Its purpose is simple:

**Recover RAM. Eliminate workstation bloat. Protect productivity.**

RAM COLLECTOR scans, classifies, logs, disables, trims, and removes unnecessary background applications while preserving critical Windows services and developer workflows.

---

# Main Goal

Keep as much RAM available as possible while actively working in:

* Unreal Engine 5
* Blender
* Discord
* Google Chrome
* Opera
* Opera GX
* Epic Games Launcher
* Visual Studio
* VS Code
* Rider
* Build Tools

---

# Recommended Usage Order

## First Time Setup

### Step 1

Run:

```text
RAM_COLLECTOR.bat
```

### Step 2

Click:

```text
SCAN
```

### Step 3

Click:

```text
DRY RUN
```

### Step 4

Click:

```text
CLEAN NOW
```

### Step 5

Install persistent protection:

```text
INSTALL_STARTUP_GUARD.bat
```

---

# Daily Usage

Most users only need:

```text
CLEAN_NOW.bat
```

or:

```text
RAM_COLLECTOR.bat
```

Then:

```text
SCAN
CLEAN NOW
```

---

# Generate Reports

Run:

```text
EXPORT_REPORT.bat
```

RAM COLLECTOR will generate workstation analysis reports including:

* RAM usage
* Free memory
* Startup entries
* Service states
* Top memory consumers
* Optimization recommendations

---

# Removing Startup Guard

Run:

```text
UNINSTALL_STARTUP_GUARD.bat
```

to completely remove the login protection service.

---

# Files

```text
RAM_COLLECTOR.bat
CLEAN_NOW.bat
INSTALL_STARTUP_GUARD.bat
UNINSTALL_STARTUP_GUARD.bat
EXPORT_REPORT.bat

Src/
 ├─ RAM_COLLECTOR.Core.ps1
 └─ RAM_COLLECTOR_Guard.ps1

Config/
 └─ RAM_COLLECTOR.default.json
```

---

# Safety Model

RAM COLLECTOR does NOT blindly kill random processes.

Processes are categorized into:

1. Never Kill
2. Allowed Work Apps
3. Known Bloat
4. Extreme Review Candidates

---

# Never Kill

Protected components include:

* Windows Kernel
* Explorer
* Defender
* DWM
* Audio Services
* NVIDIA Display Containers
* AMD Display Containers
* Secure System
* Memory Compression

---

# Allowed Work Apps

Applications intentionally protected:

* Unreal Engine 5
* Blender
* Discord
* Chrome
* Opera
* Opera GX
* Epic Games Launcher
* Visual Studio
* VS Code
* Rider
* Git
* Python
* NodeJS
* Rust Toolchain

---

# Known Bloat / Background

Examples include:

* HP / OMEN utilities
* Dell utilities
* Lenovo utilities
* ASUS utilities
* MSI utilities
* Acer utilities
* Phone Link
* Widgets
* OneDrive
* PowerToys
* CmdPal
* NVIDIA Overlay Cache
* Adobe Background Services
* CyberLink
* Wondershare
* Reallusion
* OEM Telemetry

---

# Extreme Review Mode

Extreme Review Mode identifies:

* Large memory consumers
* Unknown applications
* Potential workstation bloat

Recommended workflow:

```text
SCAN
DRY RUN
REVIEW RESULTS
CLEAN NOW
```

---

# Logs

RAM COLLECTOR stores logs here:

```text
C:\ProgramData\RAM_COLLECTOR\Logs
```

Configuration:

```text
C:\ProgramData\RAM_COLLECTOR\Config
```

---

# WIN-VIPER Integration

RAM COLLECTOR focuses on:

```text
RAM Recovery
Background Process Management
Startup Optimization
```

WIN-VIPER focuses on:

```text
Windows Debloating
Windows Tuning
Service Optimization
Telemetry Removal
```

Recommended deployment order:

```text
1. Install WIN-VIPER
2. Reboot
3. Run RAM COLLECTOR
4. Install Startup Guard
```

---

# Credits

**Project:** RAM COLLECTOR
**Author:** Asterisk
**Company:** Iron Will Interactive

🌐 https://gamedev44.github.io/IronWill/

**Companion Project:**

🐍 WIN-VIPER
https://github.com/IronWillInteractive/WIN-VIPER

---

> Built for developers, creators, modders, artists, and workstation users who want Windows working for them instead of against them.

© Iron Will Interactive
