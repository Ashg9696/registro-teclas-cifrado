"""Cifrado AES-256-GCM con clave derivada por contraseña."""

from __future__ import annotations

import base64
import getpass
import os
import sys
from pathlib import Path

from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.pbkdf2 import PBKDF2HMAC

SHARED_CONFIG_DIR = Path(r"C:\Users\Public\RegistroTeclas\config")
SALT_PATH = SHARED_CONFIG_DIR / "salt.bin"

ENC_PREFIX = "ENC:v1:"
NONCE_SIZE = 12
DEK_SIZE = 32
PBKDF2_ITERATIONS = 600_000
_KEY_CACHE: dict[str, bytes] = {}


def ensure_salt() -> bytes:
    SHARED_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
    if SALT_PATH.exists():
        salt = SALT_PATH.read_bytes()
        if len(salt) >= 16:
            return salt[:16]
    salt = os.urandom(16)
    SALT_PATH.write_bytes(salt)
    return salt


def derive_key(password: str, salt: bytes | None = None) -> bytes:
    salt_bytes = salt if salt is not None else ensure_salt()
    cache_id = f"{password}:{salt_bytes.hex()}"
    cached = _KEY_CACHE.get(cache_id)
    if cached is not None:
        return cached
    kdf = PBKDF2HMAC(
        algorithm=hashes.SHA256(),
        length=DEK_SIZE,
        salt=salt_bytes,
        iterations=PBKDF2_ITERATIONS,
    )
    key = kdf.derive(password.encode("utf-8"))
    _KEY_CACHE[cache_id] = key
    return key


def encrypt_line(dek: bytes, plaintext: str) -> str:
    aesgcm = AESGCM(dek)
    nonce = os.urandom(NONCE_SIZE)
    ciphertext = aesgcm.encrypt(nonce, plaintext.encode("utf-8"), None)
    payload = base64.b64encode(nonce + ciphertext).decode("ascii")
    return f"{ENC_PREFIX}{payload}"


def decrypt_line(dek: bytes, encrypted_line: str) -> str:
    if not encrypted_line.startswith(ENC_PREFIX):
        raise ValueError("Línea cifrada inválida.")
    raw = base64.b64decode(encrypted_line[len(ENC_PREFIX) :].encode("ascii"))
    nonce = raw[:NONCE_SIZE]
    ciphertext = raw[NONCE_SIZE:]
    aesgcm = AESGCM(dek)
    return aesgcm.decrypt(nonce, ciphertext, None).decode("utf-8")


def prompt_password(file_label: str) -> str:
    message = f"Contraseña para abrir {file_label}: "
    if getattr(sys, "frozen", False):
        print(message, end="", flush=True)
        return input()
    try:
        return getpass.getpass(message)
    except Exception:
        print(message, end="", flush=True)
        return input()


def validate_password(password: str, sample_path: Path) -> bool:
    if not sample_path.exists():
        return True
    dek = derive_key(password)
    found_enc = False
    for raw_line in sample_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if line.startswith(ENC_PREFIX):
            found_enc = True
            try:
                decrypt_line(dek, line)
                return True
            except Exception:
                continue
    if found_enc:
        return False
    return True


class EncryptedLogWriter:
    def __init__(self, path: Path, dek: bytes) -> None:
        self.path = path
        self.dek = dek

    def write(self, plaintext: str) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        line = encrypt_line(self.dek, plaintext)
        with self.path.open("a", encoding="utf-8") as handle:
            handle.write(f"{line}\n")


def decrypt_file(path: Path, password: str, *, ask_password: bool = False) -> list[str]:
    if ask_password:
        label = path.name
        while True:
            entered = prompt_password(label)
            if validate_password(entered, path):
                password = entered
                break
            print("Contraseña incorrecta. Intentá de nuevo.")

    dek = derive_key(password)
    output: list[str] = []

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if line.startswith(ENC_PREFIX):
            try:
                output.append(decrypt_line(dek, line))
            except Exception:
                continue
            continue
        if line.startswith("META:"):
            continue
        raise ValueError(f"Línea desconocida en {path}: {line[:24]}...")

    return output
