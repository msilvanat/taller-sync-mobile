# Instala Flutter SDK en %USERPROFILE%\flutter (solo si no existe)
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\instalar-flutter.ps1

$ErrorActionPreference = "Stop"
$FlutterDir = Join-Path $env:USERPROFILE "flutter"

if (Test-Path (Join-Path $FlutterDir "bin\flutter.bat")) {
    Write-Host "Flutter ya existe en $FlutterDir"
} else {
    Write-Host "Clonando Flutter stable en $FlutterDir ..."
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 $FlutterDir
}

$bin = Join-Path $FlutterDir "bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$bin", "User")
    $env:Path = "$env:Path;$bin"
    Write-Host "Agregado al PATH de usuario: $bin"
    Write-Host "Cerrá y reabrí la terminal para que tome efecto."
}

& (Join-Path $bin "flutter.bat") doctor

Write-Host ""
Write-Host "Siguiente paso: instalá Android Studio y un emulador AVD."
Write-Host "https://docs.flutter.dev/get-started/install/windows"
