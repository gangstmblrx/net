# DARKNET - Network Intelligence: 7/24 Arka Plan Servisi Kurulumu (Windows Acilisinda Otomatik)
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$taskName = "DARKNET-Background-Service"
$root = $PSScriptRoot
$pyw = Join-Path $root "backend\.venv\Scripts\pythonw.exe"
$svc = Join-Path $root "backend\service.py"
$work = Join-Path $root "backend"

# Eski ornegi durdur
Get-NetTCPConnection -LocalPort 8765 -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.OwningProcess -gt 0) { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
}
Start-Sleep -Seconds 1

Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

$action = New-ScheduledTaskAction -Execute $pyw -Argument "`"$svc`"" -WorkingDirectory $work
$trigger = New-ScheduledTaskTrigger -AtStartup
$principal = New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -StartWhenAvailable

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "DARKNET Network Intelligence 7/24 Arka Plan Izleme Servisi (Npcap + LAN DNS Proxy)" | Out-Null

# Windows Guvenlik Duvari (LocalSubnet UDP+TCP 53)
Remove-NetFirewallRule -DisplayName "DARKNET-LAN-DNS-*" -ErrorAction SilentlyContinue
New-NetFirewallRule -DisplayName "DARKNET-LAN-DNS-UDP-53" -Direction Inbound -Action Allow -Protocol UDP -LocalPort 53 -RemoteAddress LocalSubnet -Profile Any | Out-Null
New-NetFirewallRule -DisplayName "DARKNET-LAN-DNS-TCP-53" -Direction Inbound -Action Allow -Protocol TCP -LocalPort 53 -RemoteAddress LocalSubnet -Profile Any | Out-Null

Start-ScheduledTask -TaskName $taskName
Start-Sleep -Seconds 3
Write-Host "[OK] DARKNET 7/24 arka plan servisi kuruldu ve baslatildi." -ForegroundColor Green
