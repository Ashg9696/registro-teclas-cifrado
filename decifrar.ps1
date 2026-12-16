param(
    [string]$Usuario,
    [string]$Fecha
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSCommandPath
Set-Location $Root

$argsList = @()
if ($Usuario) { $argsList += @("--usuario", $Usuario) }
if ($Fecha) { $argsList += @("--fecha", $Fecha) }

$Exe = Join-Path $Root "DecifrarLogs.exe"
$Script = Join-Path $Root "decifrar_logs.py"

if (Test-Path $Exe) {
    Write-Host "Descifrando con DecifrarLogs.exe..."
    & $Exe @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "El descifrado falló (código $LASTEXITCODE)."
    }
    exit 0
}

if (Test-Path $Script) {
    python -m pip install cryptography -q
    python $Script @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "El descifrado falló (código $LASTEXITCODE)."
    }
    exit 0
}

throw "No se encontró DecifrarLogs.exe en $Root"
