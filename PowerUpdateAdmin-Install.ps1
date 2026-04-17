# ==============================
# POWER UPDATE ADMIN INSTALLER
# v2.0 ROBUST ENTERPRISE
# ==============================

$AppName = "PowerUpdateAdmin"

# Primary and fallback install paths
$PrimaryDir   = "C:\Program Files\$AppName"
$FallbackDir  = "$env:ProgramData\$AppName"

$LogFile = "$env:ProgramData\$AppName-Install.log"

function Log {
    param($msg)
    "$((Get-Date).ToString('HH:mm:ss')) - $msg" | Out-File $LogFile -Append -Encoding utf8
    Write-Host $msg
}

# ==============================
# ADMIN CHECK + AUTO ELEVATE
# ==============================
function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    Write-Host "[INFO] Reexecutando como administrador..."
    Start-Process powershell.exe `
        -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" `
        -Verb RunAs
    exit
}

# ==============================
# SOURCE FILE LOCATION
# ==============================
$ScriptDir = Split-Path -Parent $PSCommandPath
$SourceFile = Join-Path $ScriptDir "PowerUpdateAdmin-Tray.ps1"

if (!(Test-Path $SourceFile)) {
    Log "[ERRO] Ficheiro fonte não encontrado:"
    Log $SourceFile
    exit
}

# ==============================
# INSTALL PATH SELECTION (SMART)
# ==============================
$InstallDir = $PrimaryDir

# Try primary path first
try {
    if (!(Test-Path $InstallDir)) {
        New-Item -Path $InstallDir -ItemType Directory -Force -ErrorAction Stop | Out-Null
    }

    $testFile = Join-Path $InstallDir "__test.tmp"
    Set-Content -Path $testFile -Value "test" -ErrorAction Stop
    Remove-Item $testFile -Force

    Log "[+] Usando Program Files"
}
catch {
    Log "[WARN] Program Files bloqueado. Usando fallback ProgramData..."
    $InstallDir = $FallbackDir

    New-Item -Path $InstallDir -ItemType Directory -Force | Out-Null
}

# ==============================
# FINAL DESTINATION FILE
# ==============================
$TargetFile = Join-Path $InstallDir "PowerUpdateAdmin-Tray.ps1"

# ==============================
# COPY WITH VERIFICATION
# ==============================
Log "[+] A copiar ficheiro..."

try {
    Copy-Item -Path $SourceFile -Destination $TargetFile -Force -ErrorAction Stop
}
catch {
    Log "[ERRO] Falha na cópia:"
    Log $_.Exception.Message
    exit
}

# verify
if (!(Test-Path $TargetFile)) {
    Log "[ERRO] Ficheiro não existe após cópia"
    exit
}

# ==============================
# CREATE SCHEDULED TASK
# ==============================
Log "[+] Criando tarefa agendada..."

$Action = New-ScheduledTaskAction -Execute "powershell.exe" `
-Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$TargetFile`""

$Trigger = New-ScheduledTaskTrigger -AtLogOn

$Principal = New-ScheduledTaskPrincipal `
-UserId "$env:USERNAME" `
-RunLevel Highest

try {
    Register-ScheduledTask `
        -TaskName $AppName `
        -Action $Action `
        -Trigger $Trigger `
        -Principal $Principal `
        -Force
}
catch {
    Log "[ERRO] Falha ao criar tarefa:"
    Log $_.Exception.Message
    exit
}

# ==============================
# FINAL STATUS
# ==============================
Log "[OK] INSTALAÇÃO CONCLUÍDA"
Log "[INFO] Instalado em: $InstallDir"