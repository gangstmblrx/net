param(
    [switch]$NoUac
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$pyi = Join-Path $root "backend\.venv\Scripts\pyinstaller.exe"
$distDir = Join-Path $root "release"
$workDir = Join-Path $root "build_tmp"
$specDir = Join-Path $root "build_tmp"

$argsList = @(
    "--noconfirm",
    "--clean",
    "--onefile",
    "--windowed",
    "--name", "DARKNET",
    "--icon", (Join-Path $root "darknet.ico"),
    "--distpath", $distDir,
    "--workpath", $workDir,
    "--specpath", $specDir,
    "--paths", (Join-Path $root "backend"),
    "--add-data", "$(Join-Path $root 'frontend\dist');frontend_dist",
    "--add-data", "$(Join-Path $root 'backend\data\oui.csv');bundled_data",
    "--collect-all", "webview",
    "--collect-all", "clr_loader",
    "--collect-all", "pythonnet",
    "--collect-submodules", "uvicorn",
    "--collect-submodules", "websockets",
    "--collect-submodules", "scapy.layers",
    "--collect-submodules", "scapy.arch.windows",
    "--hidden-import", "darknet.app",
    "--hidden-import", "darknet.dns_server",
    "--hidden-import", "darknet.router_upnp",
    "--hidden-import", "darknet.web_categories",
    "--hidden-import", "multipart"
)

if (-not $NoUac) {
    $argsList += "--uac-admin"
}

$argsList += (Join-Path $root "backend\desktop.py")

& $pyi @argsList
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$exe = Join-Path $distDir "DARKNET.exe"
$sizeMB = [math]::Round((Get-Item $exe).Length / 1MB, 1)
Write-Host "[OK] Built: $exe ($sizeMB MB)" -ForegroundColor Green
