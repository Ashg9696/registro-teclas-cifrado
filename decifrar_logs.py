"""Descifra los registros pidiendo contraseña por cada archivo."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from crypto_log import decrypt_file

SHARED_DATA_DIR = Path(r"C:\Users\Public\RegistroTeclas")
REGISTROS_DIR = SHARED_DATA_DIR / "registros"


def encrypted_paths_for_user(user: str, day: str | None) -> list[Path]:
    user_dir = REGISTROS_DIR / user
    if not user_dir.exists():
        return []

    if day:
        paths: list[Path] = []
        for name in (f"pulsaciones-{day}.log.enc", f"frases-{day}.log.enc"):
            path = user_dir / name
            if path.exists():
                paths.append(path)
        return paths

    return sorted(user_dir.glob("*.log.enc"))


def write_plaintext(source: Path, lines: list[str], output_dir: Path) -> Path:
    output_dir.mkdir(parents=True, exist_ok=True)
    target = output_dir / source.name.replace(".log.enc", ".log")
    content = "\n".join(lines)
    if content:
        content += "\n"
    target.write_text(content, encoding="utf-8")
    return target


def main() -> int:
    parser = argparse.ArgumentParser(description="Descifra registros de RegistroTeclas.")
    parser.add_argument("--usuario", help="Usuario de Windows (e.g. alice, admin)")
    parser.add_argument("--fecha", help="Fecha AAAA-MM-DD (opcional)")
    parser.add_argument(
        "--salida",
        default=str(Path.home() / "AppData" / "Roaming" / "RegistroTeclas" / "descifrados"),
        help="Carpeta de salida",
    )
    args = parser.parse_args()

    output_dir = Path(args.salida)
    output_dir.mkdir(parents=True, exist_ok=True)

    print(f"Registros cifrados: {REGISTROS_DIR}")
    print(f"Salida descifrada : {output_dir}")

    users = [args.usuario] if args.usuario else sorted(
        path.name for path in REGISTROS_DIR.iterdir() if path.is_dir()
    )

    if not users:
        print("No hay registros cifrados.")
        return 0

    total = 0
    for user in users:
        for enc_path in encrypted_paths_for_user(user, args.fecha):
            print(f"\nAbriendo: {enc_path}")
            lines = decrypt_file(enc_path, "", ask_password=True)
            if not lines:
                print(f"AVISO: {enc_path.name} no tiene líneas legibles con esa clave.")
            out_path = write_plaintext(enc_path, lines, output_dir / user)
            print(f"OK -> {out_path} ({len(lines)} líneas)")
            total += 1

    if total == 0:
        print("No se encontraron archivos .log.enc para descifrar.")
        return 1

    print(f"\nListo. Archivos en: {output_dir}")
    for user in users:
        user_dir = output_dir / user
        if user_dir.exists():
            print(f"  {user}: {user_dir}")
    if getattr(sys, "frozen", False):
        input("\nPresioná Enter para cerrar...")
    return 0


if __name__ == "__main__":
    sys.exit(main())
