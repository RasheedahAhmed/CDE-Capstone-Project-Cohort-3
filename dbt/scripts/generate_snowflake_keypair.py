"""Generate an encrypted RSA key pair for the local Snowflake dbt service user."""

from __future__ import annotations

import argparse
import base64
from getpass import getpass
from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa


def print_public_key(private_path: Path, passphrase: bytes) -> None:
    try:
        key = serialization.load_pem_private_key(private_path.read_bytes(), password=passphrase)
    except (ValueError, TypeError) as exc:
        raise SystemExit("Could not unlock that key. Check the passphrase and try again.") from exc
    public_der = key.public_key().public_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PublicFormat.SubjectPublicKeyInfo,
    )
    print("\nPublic key for the Snowflake worksheet (safe to paste there):")
    print(base64.b64encode(public_der).decode("ascii"))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--show-public-key",
        action="store_true",
        help="print the public key for the existing encrypted private key",
    )
    args = parser.parse_args()
    output_dir = Path(__file__).resolve().parents[1] / ".secrets"
    private_path = output_dir / "snowflake_dbt_key.p8"

    if args.show_public_key:
        if not private_path.exists():
            raise SystemExit(f"Private key not found: {private_path}")
        passphrase = getpass("Enter the private key passphrase: ").encode("utf-8")
        print_public_key(private_path, passphrase)
        return

    passphrase = getpass("Choose a passphrase for the private key: ").encode("utf-8")
    confirmation = getpass("Re-enter the passphrase: ").encode("utf-8")
    if not passphrase or passphrase != confirmation:
        raise SystemExit("Passphrases must match and cannot be blank.")

    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    private_bytes = key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.BestAvailableEncryption(passphrase),
    )
    public_der = key.public_key().public_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PublicFormat.SubjectPublicKeyInfo,
    )
    public_key = base64.b64encode(public_der).decode("ascii")

    output_dir.mkdir(parents=True, exist_ok=True)
    private_path = output_dir / "snowflake_dbt_key.p8"
    if private_path.exists():
        raise SystemExit(f"Refusing to overwrite existing key: {private_path}")
    private_path.write_bytes(private_bytes)

    print(f"\nEncrypted private key saved locally to:\n{private_path}")
    print("\nPublic key for the Snowflake worksheet (safe to paste there):")
    print(public_key)
    print("\nKeep the passphrase private; do not paste it into Snowflake or chat.")


if __name__ == "__main__":
    main()
