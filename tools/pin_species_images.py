#!/usr/bin/env python3
"""Record the SHA-256 of every species photo the bundle ships.

The photos come from the taxonomy server, which has no versions and always
sends the ones of its newest taxonomy. The photographers and licenses come
from the pinned taxonomy. This script ties the two together: it downloads all
photos while the server's own export is byte for byte the pinned taxonomy, and
writes their digests to species_image_hashes.json. build_species_bundle.py then
accepts no other photo.

Run it after a taxonomy update and whenever species are added to the bundle
(see docs/developer/species-bundle.md).

Usage:
    python tools/pin_species_images.py
"""

import hashlib
import json
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

from build_species_bundle import (
    DEFAULT_DOWNLOAD_WORKERS, DEFAULT_LABELS_CSV, DEFAULT_TAXONOMY_JSON,
    IMAGE_HASHES_JSON, build_bundle_entries, fetch_image, load_legacy_species,
    load_model_labels, load_retired_species, load_sound_class_names,
    load_taxonomy_json, resolve_taxonomy_json,
)
from download_taxonomy_json import JSON_SHA256, TAXONOMY_VERSION, USER_AGENT

EXPORT_URL = "https://birdnet.cornell.edu/taxonomy/api/download/json"


def check_server_version() -> None:
    """Stop unless the server's export is the pinned taxonomy."""
    digest = hashlib.sha256()
    request = urllib.request.Request(EXPORT_URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=60) as response:
        while block := response.read(1 << 20):
            digest.update(block)
    if digest.hexdigest() != JSON_SHA256:
        sys.exit(
            f"The taxonomy server no longer has v{TAXONOMY_VERSION}, so its photos "
            "may not belong to our credits. Update the pinned taxonomy first.")


def main() -> None:
    entries = build_bundle_entries(
        load_model_labels(DEFAULT_LABELS_CSV), load_legacy_species(),
        load_taxonomy_json(resolve_taxonomy_json(DEFAULT_TAXONOMY_JSON)),
        load_sound_class_names(), load_retired_species(),
    )
    # Retired species have their picture in the repository.
    urls = {
        item["entry"]["birdnet_id"]: item["entry"]["image"]["medium"]
        for item in entries
        if not item.get("retired") and (item["entry"].get("image") or {}).get("medium")
    }

    print("Checking the server's taxonomy version ...")
    check_server_version()
    print(f"Downloading {len(urls)} photos ...")
    with ThreadPoolExecutor(max_workers=DEFAULT_DOWNLOAD_WORKERS) as pool:
        photos = pool.map(
            lambda item: (item[0], hashlib.sha256(data).hexdigest()
                          if (data := fetch_image(item[1])) else None),
            urls.items())
        hashes = dict(photos)
    failed = [birdnet_id for birdnet_id, digest in hashes.items() if digest is None]
    if failed:
        sys.exit(f"{len(failed)} downloads failed (first: {failed[:5]}). Run it again.")
    print("Checking that the version has not changed meanwhile ...")
    check_server_version()

    with open(IMAGE_HASHES_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(
            {"taxonomy_version": TAXONOMY_VERSION, "sha256": dict(sorted(hashes.items()))},
            f, indent=1)
        f.write("\n")
    print(f"Wrote {len(hashes)} digests to {IMAGE_HASHES_JSON}")


if __name__ == "__main__":
    main()
