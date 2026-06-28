# TallerSync Mobile — preparar y correr en emulador Android
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\run-emulador.ps1

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

function Require-Command($name) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: '$name' no está instalado o no está en el PATH." -ForegroundColor Red
        Write-Host "Instalá Flutter: https://docs.flutter.dev/get-started/install/windows"
        exit 1
    }
}

Require-Command flutter

Write-Host "==> Flutter doctor" -ForegroundColor Cyan
flutter doctor

if (-not (Test-Path "android")) {
    Write-Host "==> Generando carpetas android/ios..." -ForegroundColor Cyan
    flutter create . --org com.tallersync --project-name taller_sync_mobile
}

$manifest = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifest) {
    $xml = Get-Content $manifest -Raw
    if ($xml -notmatch "usesCleartextTraffic") {
        Write-Host "==> Habilitando HTTP (cleartext) para la API local..." -ForegroundColor Cyan
        $xml = $xml -replace '<application', '<application android:usesCleartextTraffic="true"'
        Set-Content $manifest $xml -NoNewline
    }
}

Write-Host "==> Descargando dependencias..." -ForegroundColor Cyan
flutter pub get

Write-Host "==> Emuladores disponibles:" -ForegroundColor Cyan
flutter emulators

$devices = flutter devices 2>&1 | Out-String
if ($devices -notmatch "emulator|android") {
    Write-Host ""
    Write-Host "No hay emulador corriendo. Iniciá uno desde Android Studio:" -ForegroundColor Yellow
    Write-Host "  Device Manager -> Play en un dispositivo virtual"
    Write-Host ""
    Write-Host "O desde consola (reemplazá el ID):" -ForegroundColor Yellow
    Write-Host "  flutter emulators --launch <emulator_id>"
    Write-Host ""
    Read-Host "Presioná Enter cuando el emulador esté abierto"
}

Write-Host "==> API configurada en lib/config/api_config.dart" -ForegroundColor Cyan
Write-Host "    Emulador Android -> http://10.0.2.2:65091"
Write-Host "    Asegurate de tener la API .NET corriendo en el puerto 65091"
Write-Host ""
Write-Host "==> Ejecutando app..." -ForegroundColor Cyan
flutter run
