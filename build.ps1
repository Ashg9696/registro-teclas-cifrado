$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

Set-Location $Root

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    throw "Python no está disponible en PATH."
}

python -m pip install -r requirements.txt

$commonArgs = @(
    "--noconfirm",
    "--onefile",
    "--hidden-import", "crypto_log",
    "--hidden-import", "config_clave",
    "--hidden-import", "pynput.keyboard._win32",
    "--hidden-import", "pynput._util.win32",
    "--collect-submodules", "cryptography"
)

python -m PyInstaller @commonArgs --noconsole --name RegistroTeclas registro_teclas.py
python -m PyInstaller @commonArgs --console --name DecifrarLogs decifrar_logs.py

Write-Host "EXE generado en: $Root\dist\RegistroTeclas.exe"
Write-Host "EXE generado en: $Root\dist\DecifrarLogs.exe"
