$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceExe = Join-Path $Root "RegistroTeclas.exe"

if (-not (Test-Path $SourceExe)) {
    throw "No se encontró $SourceExe en esta carpeta."
}

$InstallDir = Join-Path $env:LOCALAPPDATA "RegistroTeclas"
$TargetExe = Join-Path $InstallDir "RegistroTeclas.exe"
$StartupDir = [Environment]::GetFolderPath("Startup")
$StartupLink = Join-Path $StartupDir "RegistroTeclas.lnk"
$SharedDir = "C:\Users\Public\RegistroTeclas"
$RegistrosDir = Join-Path $SharedDir "registros"
$UserRegistrosDir = Join-Path $RegistrosDir $env:USERNAME

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
New-Item -ItemType Directory -Force -Path $UserRegistrosDir | Out-Null

Get-Process -Name "RegistroTeclas" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 1

Copy-Item -Path $SourceExe -Destination $TargetExe -Force

$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut($StartupLink)
$Shortcut.TargetPath = $TargetExe
$Shortcut.WorkingDirectory = $InstallDir
$Shortcut.Description = "Registro local de pulsaciones de teclado"
$Shortcut.Save()

Start-Process -FilePath $TargetExe -WorkingDirectory $InstallDir

Write-Host ""
Write-Host "Instalación completada para: $env:USERNAME"
Write-Host "  Ejecutable : $TargetExe"
Write-Host "  Registros  : $RegistrosDir\<usuario>\pulsaciones-AAAA-MM-DD.log"
Write-Host "  Tu carpeta : $UserRegistrosDir"
Write-Host "  Inicio auto: $StartupLink"
