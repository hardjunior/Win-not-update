Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$LogFile = "$env:ProgramData\PowerUpdateAdmin.log"

function Write-Log {
    param($msg)
    "$((Get-Date).ToString('HH:mm:ss')) - $msg" | Out-File $LogFile -Append -Encoding utf8
}

function Get-Status {
    $p = Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -ErrorAction SilentlyContinue
    if ($p.NoAutoUpdate -eq 1) { return "DISABLED" }
    return "ENABLED"
}

function Disable-Updates {
    Write-Log "[+] OFF"

    Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
    Stop-Service bits -Force -ErrorAction SilentlyContinue

    New-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
    Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" NoAutoUpdate 1 -Type DWord
}

function Enable-Updates {
    Write-Log "[+] ON"

    Set-Service wuauserv -StartupType Manual
    Set-Service bits -StartupType Manual

    Start-Service wuauserv -ErrorAction SilentlyContinue

    Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Recurse -ErrorAction SilentlyContinue
}

$notify = New-Object System.Windows.Forms.NotifyIcon
$notify.Icon = [System.Drawing.SystemIcons]::Shield
$notify.Visible = $true
$notify.Text = "Power Update Admin v4"

$menu = New-Object System.Windows.Forms.ContextMenuStrip

$statusItem = New-Object System.Windows.Forms.ToolStripMenuItem
$statusItem.Text = "Status: " + (Get-Status)
$statusItem.Enabled = $false

$disableItem = New-Object System.Windows.Forms.ToolStripMenuItem
$disableItem.Text = "Desativar Updates"
$disableItem.Add_Click({
    Disable-Updates
    $statusItem.Text = "Status: " + (Get-Status)
})

$enableItem = New-Object System.Windows.Forms.ToolStripMenuItem
$enableItem.Text = "Ativar Updates"
$enableItem.Add_Click({
    Enable-Updates
    $statusItem.Text = "Status: " + (Get-Status)
})

$exitItem = New-Object System.Windows.Forms.ToolStripMenuItem
$exitItem.Text = "Sair"
$exitItem.Add_Click({
    $notify.Visible = $false
    [System.Windows.Forms.Application]::Exit()
})

$menu.Items.Add($statusItem) | Out-Null
$menu.Items.Add("-") | Out-Null
$menu.Items.Add($disableItem) | Out-Null
$menu.Items.Add($enableItem) | Out-Null
$menu.Items.Add("-") | Out-Null
$menu.Items.Add($exitItem) | Out-Null

$notify.ContextMenuStrip = $menu

$notify.Add_Click({
    $statusItem.Text = "Status: " + (Get-Status)
})

Write-Log "Tray iniciado"

[System.Windows.Forms.Application]::Run()