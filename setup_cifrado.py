"""Inicializa el salt para el cifrado por contraseña."""

from __future__ import annotations

import sys

from crypto_log import SALT_PATH, ensure_salt


def main() -> int:
    ensure_salt()
    print("Cifrado configurado.")
    print(f"  Salt: {SALT_PATH}")
    print("  La contraseña de descifrado la define el propietario al abrir archivos.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
