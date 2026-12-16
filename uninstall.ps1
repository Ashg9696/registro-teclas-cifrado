$ErrorActionPreference = "Stop"

$InstallDir = Join-Path $env:LOCALAPPDATA "RegistroTeclas"
$StartupDir = [Environment]::GetFolderPath("Startup")
$StartupLink = Join-Path $StartupDir "RegistroTeclas.lnk"

Get-Process -Name "RegistroTeclas" -ErrorAction SilentlyContinue | Stop-Process -Force

if (Test-Path $StartupLink) {
    Remove-Item $StartupLink -Force
}

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
}

Write-Host "RegistroTeclas desinstalado."
