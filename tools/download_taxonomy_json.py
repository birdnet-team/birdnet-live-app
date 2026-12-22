#!/usr/bin/env python3
"""Download the BirdNET+ Taxonomy version the shipped models were built with.

The file comes from the tagged GitHub release of the taxonomy and is checked
against the SHA-256 digests below. The taxonomy server always serves its newest
version, which may use other names and column codes than the bundle script
expects, so it is not used here.

For a new taxonomy version, change the three constants together (see
docs/developer/model-update.md).

Usage:
    python tools/download_taxonomy_json.py
    python tools/download_taxonomy_json.py --force
"""

import argparse
import hashlib
import shutil
import sys
import tempfile
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUTPUT_DIR = ROOT / "tools" / "data"
TAXONOMY_VERSION = "0.6-Dec2026"
ZIP_SHA256 = "2c4c10d7d97c455824b3f1ee0994338b3922301c541adc42a643f00f91c76d7c"
JSON_SHA256 = "c59af57ef5e7e6b165d32b9e6ea78497b9b5f7cc7ae39affa6edd8088ff118b4"
TAXONOMY_STEM = f"BirdNET+_Taxonomy_v{TAXONOMY_VERSION}"
TAXONOMY_JSON_NAME = f"{TAXONOMY_STEM}.json"
DOWNLOAD_URL = (
    "https://github.com/birdnet-team/birdnet-taxonomy/releases/download/"
    f"v{TAXONOMY_VERSION}/{urllib.parse.quote(TAXONOMY_STEM)}.zip"
)
USER_AGENT = "BirdNET-Live-Builder/1.0"


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def check_digest(path: Path, expected: str) -> None:
    actual = sha256_of(path)
    if actual != expected:
        sys.exit(f"{path.name} has SHA-256 {actual}, expected {expected}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Download the BirdNET+ Taxonomy JSON")
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=DEFAULT_OUTPUT_DIR,
        help="Directory to write the taxonomy JSON into",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Download again even if the file is already present",
    )
    args = parser.parse_args()

    output_path = args.output_dir / TAXONOMY_JSON_NAME
    if output_path.exists() and not args.force:
        check_digest(output_path, JSON_SHA256)
        print(f"Taxonomy JSON already exists: {output_path}")
        return

    args.output_dir.mkdir(parents=True, exist_ok=True)
    # Unpack next to the target, so a broken download never leaves a file
    # under the final name.
    with tempfile.TemporaryDirectory(dir=args.output_dir) as tmp:
        archive = Path(tmp) / "taxonomy.zip"
        request = urllib.request.Request(DOWNLOAD_URL, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=60) as response, archive.open("wb") as f:
            shutil.copyfileobj(response, f)
        check_digest(archive, ZIP_SHA256)
        unpacked = Path(tmp) / TAXONOMY_JSON_NAME
        with zipfile.ZipFile(archive) as z:
            with z.open(TAXONOMY_JSON_NAME) as source, unpacked.open("wb") as f:
                shutil.copyfileobj(source, f)
        check_digest(unpacked, JSON_SHA256)
        unpacked.replace(output_path)

    size_mb = output_path.stat().st_size / 1024 / 1024
    print(f"Downloaded taxonomy JSON to {output_path} ({size_mb:.1f} MB)")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit("Download canceled.")
