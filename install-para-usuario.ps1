param(
    [Parameter(Mandatory = $true)]
    [string]$Usuario
)

$ErrorActionPreference = "Stop"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $args = @(
        "-ExecutionPolicy", "Bypass",
        "-File", $PSCommandPath,
        "-Usuario", $Usuario
    )
    Write-Host "Se necesitan permisos de Administrador. Aceptá el aviso UAC..."
    Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList $args -Wait
    exit $LASTEXITCODE
}

$Root = Split-Path -Parent $PSCommandPath
$SharedDir = "C:\Users\Public\RegistroTeclas"
$LogFile = Join-Path $SharedDir "install-$Usuario.log"
$SourceExe = Join-Path $Root "dist\RegistroTeclas.exe"
$PublicExe = Join-Path $SharedDir "RegistroTeclas.exe"

function Write-InstallLog([string]$Message) {
    $line = "[{0:yyyy-MM-dd HH:mm:ss}] {1}" -f (Get-Date), $Message
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    Write-Host $Message
}

Write-InstallLog "Iniciando instalación para $Usuario"

if (-not (Test-Path $SourceExe)) {
    $SourceExe = $PublicExe
}

if (-not (Test-Path $SourceExe)) {
    throw "No se encontró RegistroTeclas.exe. Ejecutá primero .\build.ps1"
}

$UserRoot = Join-Path "C:\Users" $Usuario
if (-not (Test-Path $UserRoot)) {
    throw "No existe el perfil C:\Users\$Usuario"
}

$InstallDir = Join-Path $UserRoot "AppData\Local\RegistroTeclas"
$RegistrosDir = Join-Path $SharedDir "registros"
$UserRegistrosDir = Join-Path $RegistrosDir $Usuario
$TargetExe = Join-Path $InstallDir "RegistroTeclas.exe"
$StartupDir = Join-Path $UserRoot "AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup"
$StartupLink = Join-Path $StartupDir "RegistroTeclas.lnk"

Get-Process -Name "RegistroTeclas" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 1

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
New-Item -ItemType Directory -Force -Path $UserRegistrosDir | Out-Null
New-Item -ItemType Directory -Force -Path $StartupDir | Out-Null

Copy-Item -Path $SourceExe -Destination $TargetExe -Force
Write-InstallLog "Copiado $SourceExe -> $TargetExe ($((Get-Item $TargetExe).Length) bytes)"

$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut($StartupLink)
$Shortcut.TargetPath = $TargetExe
$Shortcut.WorkingDirectory = $InstallDir
$Shortcut.Description = "Registro local de pulsaciones de teclado"
$Shortcut.Save()

Write-InstallLog "Instalación completada para $Usuario"
Write-InstallLog "  Ejecutable : $TargetExe"
Write-InstallLog "  Registros  : $UserRegistrosDir\*.log.enc"
Write-InstallLog "  Inicio auto: $StartupLink"
Write-InstallLog "Arrancará cuando $Usuario inicie sesión."
