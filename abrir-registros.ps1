$InstallDir = Join-Path $env:LOCALAPPDATA "RegistroTeclas"
$SharedDir = "C:\Users\Public\RegistroTeclas"
$RegistrosDir = Join-Path $SharedDir "registros"
$UserDir = Join-Path $RegistrosDir $env:USERNAME
$Exe = Join-Path $InstallDir "RegistroTeclas.exe"
$Root = Split-Path -Parent $PSCommandPath
$DecifrarScript = Join-Path $Root "decifrar.ps1"
$Hoy = Get-Date -Format "yyyy-MM-dd"
$DescifradosDir = Join-Path $env:APPDATA "RegistroTeclas\descifrados\$env:USERNAME"

New-Item -ItemType Directory -Force -Path $UserDir | Out-Null

if (-not (Test-Path $Exe)) {
    Write-Host "No está instalado en este usuario."
    Write-Host "Instalá con: .\install-local.ps1"
    exit 1
}

if (-not (Get-Process -Name "RegistroTeclas" -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath $Exe -WorkingDirectory $InstallDir
    Write-Host "RegistroTeclas iniciado."
}

$archivosHoy = @(
    (Join-Path $UserDir "frases-$Hoy.log.enc"),
    (Join-Path $UserDir "pulsaciones-$Hoy.log.enc")
) | Where-Object { Test-Path $_ }

if ($archivosHoy.Count -eq 0) {
    Write-Host "No hay registros cifrados de hoy en $UserDir"
    explorer.exe $RegistrosDir
    exit 0
}

if (Test-Path $DecifrarScript) {
    try {
        powershell -ExecutionPolicy Bypass -File $DecifrarScript -Usuario $env:USERNAME -Fecha $Hoy
    } catch {
        Write-Host "Error al descifrar: $_"
        Write-Host "Probá manualmente: $DecifrarScript"
    }
} else {
    Write-Host "No se encontró decifrar.ps1 en $Root"
}

$FrasesHoy = Join-Path $DescifradosDir "frases-$Hoy.log"
if (Test-Path $FrasesHoy) {
    Start-Process notepad.exe $FrasesHoy
}

explorer.exe $RegistrosDir

Write-Host ""
Write-Host "Cifrados (disco) : $RegistrosDir"
Write-Host "Descifrados      : $DescifradosDir"
