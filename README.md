# Registro-Teclas Cifrado (Encrypted Local Input Crash-Recovery Logger)

Local-only Windows input backup utility written in Python with **Fernet symmetric encryption** (`cryptography`), designed strictly for personal crash-recovery (recovering unsaved text after browser, IDE, or OS crashes) with zero network access.

## Security & Privacy
- **100% Offline & Encrypted at Rest**: Logs are encrypted immediately on disk using a locally generated key (`setup_cifrado.py` -> gitignored `config_clave.py`).
- **On-Demand Decryption CLI**: Inspect recent buffers locally with `decifrar_logs.py` only when recovering lost text.
- **Standalone Packaging**: Includes PyInstaller `.spec` files and `build.ps1` / `uninstall.ps1` scripts.

## Setup
```powershell
pip install -r requirements.txt
python setup_cifrado.py
python registro_teclas.py
```
