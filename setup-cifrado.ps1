$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSCommandPath

Set-Location $Root
python -m pip install cryptography -q
python setup_cifrado.py
