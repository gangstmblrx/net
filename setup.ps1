# DARKNET - Network Intelligence: Automated Local Setup (Windows 10/11)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$backendDir = Join-Path $root "backend"
$frontendDir = Join-Path $root "frontend"
$venvDir = Join-Path $backendDir ".venv"
$venvPy = Join-Path $venvDir "Scripts\python.exe"
$venvPip = Join-Path $venvDir "Scripts\pip.exe"
$binDir = Join-Path $root "bin"

Write-Host "=== DARKNET - Network Intelligence Kurulumu ===" -ForegroundColor Green

# 1. Check Python & Node.js
$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pyCmd) {
    throw "Python 3.11+ bulunamadi. Lutfen https://www.python.org/downloads/ adresinden kurun."
}
$npmCmd = Get-Command npm.cmd -ErrorAction SilentlyContinue
if (-not $npmCmd) {
    throw "Node.js / npm bulunamadi. Lutfen https://nodejs.org/ adresinden kurun."
}

# 2. Backend venv & dependencies
if (-not (Test-Path $venvPy)) {
    Write-Host "[1/4] Python sanal ortami olusturuluyor (backend\.venv)..." -ForegroundColor Cyan
    & python -m venv $venvDir
}
Write-Host "[2/4] Python bagimliliklari yukleniyor..." -ForegroundColor Cyan
& $venvPip install --upgrade pip
& $venvPip install -r (Join-Path $backendDir "requirements.txt")

# 3. Frontend dependencies & production build
Write-Host "[3/4] Frontend bagimliliklari yukleniyor ve derleniyor..." -ForegroundColor Cyan
Push-Location $frontendDir
try {
    if (Test-Path (Join-Path $frontendDir "package-lock.json")) {
        & npm.cmd ci
    } else {
        & npm.cmd install
    }
    & npm.cmd run build
} finally {
    Pop-Location
}

# 4. Add bin\ to User PATH for global `darknet` CLI
Write-Host "[4/4] Global 'darknet' CMD komutu yapilandiriliyor..." -ForegroundColor Cyan
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
$parts = $userPath -split ";" | Where-Object { $_ -and $_.Trim() -ne "" }
if ($parts -notcontains $binDir) {
    $newPath = ($parts + $binDir) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Write-Host "  + User PATH'e eklendi: $binDir (yeni CMD penceresinde gecerli olur)" -ForegroundColor Green
} else {
    Write-Host "  = User PATH zaten yapilandirilmis." -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "[OK] DARKNET kurulumu tamamlandi!" -ForegroundColor Green
Write-Host "Sonraki adimlar:" -ForegroundColor Cyan
Write-Host "  1. (Onerilen) Paket yakalama ve ARP taramasi icin Npcap kurun: https://npcap.com/#download"
Write-Host "  2. Masaustu penceresiyle acmak icin: DARKNET-Admin.bat"
Write-Host "  3. 7/24 arka plan servisi (Acilista otomatik) icin Yonetici PowerShell'de: .\install_service.ps1"
Write-Host "  4. Herhangi bir CMD'den yonetmek icin: darknet | darknet start | darknet stop | darknet restart"
