# 🛡️ win-not-update

![Windows](https://img.shields.io/badge/Windows-10%2F11-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![Status](https://img.shields.io/badge/status-active-success)

**Windows Update Control Tool (Advanced Sysadmin Utility)**  
By **hardjunior**

---

## ⚠️ Disclaimer

This tool is intended for **educational, testing and system administration environments only**.

Disabling Windows Update may:
- reduce system security
- block critical system updates
- affect Microsoft Store functionality
- impact system stability

Use at your own responsibility.

---

## 🚀 Overview

`win-not-update` is a PowerShell automation tool designed to control Windows Update behavior in a structured and reversible way.

It is designed for:
- system administrators
- IT professionals
- testing environments
- advanced Windows users

---

## 🧰 Features

### 🔴 HARDCORE MODE (Disable Updates)
- Stops Windows Update service (`wuauserv`)
- Disables Background Intelligent Transfer Service (`bits`)
- Disables Delivery Optimization (`dosvc`)
- Stops update-related services
- Applies registry-based policy restrictions
- Optional scheduled task blocking

---

### 🟢 RESTORE MODE (Enable Updates)
- Restores all Windows Update services
- Removes registry restrictions
- Re-enables scheduled tasks
- Restores default system behavior

---

### ⚙️ Installer System
- Automatic administrator elevation (UAC)
- Write-access validation
- Smart installation path selection:
  - `C:\Program Files\win-not-update` (preferred)
  - `C:\ProgramData\win-not-update` (fallback)
- Task Scheduler integration
- Auto-start on login (hidden execution)

---

## 📁 Project Structure
win-not-update/
│
├── Install-Autostart.ps1
├── PowerUpdateAdmin-Tray.ps1
├── README.md
└── logs/

---

## 🖥️ Requirements

- Windows 10 / Windows 11
- PowerShell 5.1 or higher
- Administrator privileges

---

## ⚙️ Installation

### 1. Clone repository

```bash
git clone https://github.com/hardjunior/win-not-update.git
cd win-not-update

### 2. Run installer (as Administrator)

```powershell
.\Install-Autostart.ps1

OU como adminstrador

```powershell
PowerShell -ExecutionPolicy Bypass -File "C:\pasta\PowerUpdateAdmin-Tray.ps1"

🔐 How it works
Checks administrator privileges
Validates system write access
Selects installation path:
Program Files (preferred)
ProgramData (fallback)
Copies core files
Creates scheduled task
Enables auto-start at system login
🔄 Modes
🔴 Disable Updates (HARDCORE MODE)

Applies system-level restrictions:

Stops update services
Applies registry policies
Blocks scheduled tasks (optional)
🟢 Enable Updates (RESTORE MODE)

Restores:

Windows Update services
Default registry configuration
Scheduled tasks
System update behavior
📊 Logs

Installation logs are stored at:

C:\ProgramData\win-not-update-Install.log
``` id="logs_001"

Logs include:
- installation steps
- errors (if any)
- execution status

---

## 📝 Error

Você pode verificar a política atual:

Get-ExecutionPolicy

Se retornar Restricted ou AllSigned, execute o script apenas para a sessão atual:

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

Depois tente novamente:

.\PowerUpdateAdmin-Install.ps1

Ou execute diretamente:

powershell.exe -ExecutionPolicy Bypass -File .\PowerUpdateAdmin-Install.ps1

Também pode ser necessário desbloquear o arquivo baixado da internet:

Unblock-File .\PowerUpdateAdmin-Install.ps1

## 🧠 Design Philosophy

This tool is built with:

- reliability over complexity
- safe failure handling
- fallback mechanisms
- real Windows environment behavior
- minimal dependency design

---

## ⚠️ Known Limitations

- Some enterprise policies may override changes
- Windows Defender Controlled Folder Access may block writes
- Group Policy may re-enable updates
- Major Windows upgrades may restore default settings

---

## 🛠️ Future Improvements

- GUI installer (modern interface)
- EXE packaging (no PowerShell exposure)
- auto-repair system
- update persistence module
- service-based architecture
- one-click install/repair/uninstall panel

---

## 👨‍💻 Author

**hardjunior**

GitHub: https://github.com/hardjunior

---

## 📜 License

MIT License
