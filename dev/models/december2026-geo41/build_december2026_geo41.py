#!/usr/bin/env python3
"""
Build the app-ready model set with the V4.1 geo-model (December 2026).

The audio model is still the November 2026 export; what is new is the V4.1
geo-model (the INT8 ONNX file of
https://github.com/birdnet-team/geomodel/releases/tag/v4.1), taxonomy
v0.6-Dec2026, and the merge of species that were split after the audio model
was trained (SPLIT_SPECIES).

Inputs:
  ../november2026/fp16-fix/BirdNET+_V3.0_Global_12K_FP16_pruned.onnx
                                                audio classifier, 11,725 classes
  ../november2026/fp16-fix/BirdNET+_V3.0_Global_12K_Labels.csv
                                                ix,birdnet_id,scientific_name,...
  geomodel-v4.1/BirdNET+_Geomodel_V4.1_Global_17K_INT8.onnx
                                                geo model, 17,612 species
  geomodel-v4.1/BirdNET+_Geomodel_V4.1_Global_17K_FP32.onnx
                                                reference for the INT8 file
  geomodel-v4.1/BirdNET+_Geomodel_V4.1_Global_17K_Labels.txt
                                                birdnet_id <TAB> sci <TAB> common
  geomodel-v4.1/BirdNET+_Geomodel_V4.1_Global_17K_INT8_global_max.tsv
                                                output of scan_geomodel_global.py
  BirdNET+_Taxonomy_v0.6-Dec2026.csv            taxonomy release (naming authority)
  ../december2026/Labels_v05_AllInSet04_durationEstimate.xlsx
                                                training data per species: number
                                                of recordings and seconds of audio

Species selection:
  1. Audio classes and geo classes both join the taxonomy by `birdnet_id`.
  2. A species is kept when the geo model predicts it at >= GEO_CUTOFF
     somewhere in the global scan (1 degree x 48 weeks, refined between the
     grid points for species with small ranges).
  3. Non-animal sound classes (taxonomy `record_type == sound_class`) have no
     range, so the geo model does not know them. They stay in the audio model
     and the app shows them only when the user opts in.
  4. Homo sapiens ("Human") is kept like any other species the geo model
     knows. Its purpose is to flag recordings that contain human voices.
  5. A species outside the four classes the app has an ignore toggle for
     (birds, mammals, amphibians, insects) is left out: the audio and geo
     models also know some fish, reptiles and a spider.
  6. A species no tagged release has shipped is kept only if the audio model
     was trained on more than MIN_TRAINING_SECONDS of it. Every species adds a
     picture and descriptions to the app's base module, which Google Play
     limits to 200 MB; the threshold spends that budget on the species the
     model knows best. Species a release has shipped are kept whatever their
     training data: they stay in the bundle anyway, as legacy rows, so
     dropping them would save nothing and take a species away from users.
  7. This build changes the geo model only. It keeps the exact class set of
     the last release (KEEP_CLASSES_OF_TAG); rules 2 and 6 only report what
     they would change.

Outputs:
  assets/models/   pruned audio model, pruned geo model, label files, score
                   blacklist, model_config.json
  tools/           legacy_species.csv (species earlier releases could detect
                   that this model cannot) and sound_class_names.json (the
                   model's names of its sound classes), both consumed by
                   tools/build_species_bundle.py when it writes taxonomy.csv
  test/fixtures/   released_species_names.txt: every scientific name a release
                   has ever stored in a session. A unit test checks that each
                   one still resolves in taxonomy.csv.
  release/         (this folder, untracked) the standalone model release: the
                   two ONNX files the app ships, one unified labels file for
                   both, README.md, MODEL_LICENSE.md (Apache 2.0),
                   ACCEPTABLE_USE.md, SHA256SUMS, and a zip of it all. The
                   layout follows birdnet-team/birdnet-V3.0-dev; the model card
                   is RELEASE_README.md.

Run from the repo root with the venv active:

    python dev/models/december2026-geo41/scan_geomodel_global.py
    python dev/models/december2026-geo41/build_december2026_geo41.py
    python tools/build_species_bundle.py
    python dev/run_onnx_reference.py

The full procedure, with the checks to run afterwards, is in
docs/developer/model-update.md.

Requires: onnx, numpy, onnxruntime, openpyxl.
"""

from __future__ import annotations

import argparse
import ast
import csv
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

import numpy as np
import onnx
from onnx import TensorProto, helper, numpy_helper

for _stream in (sys.stdout, sys.stderr):
    _stream.reconfigure(encoding="utf-8", errors="replace")
csv.field_size_limit(10**9)

REPO = Path(__file__).resolve().parents[3]
SRC = Path(__file__).resolve().parent
ASSETS = REPO / "assets" / "models"
TOOLS = REPO / "tools"

# The audio model is the November 2026 export (the "fp16-fix" re-export).
AUDIO_INPUTS = SRC.parent / "november2026" / "fp16-fix"
AUDIO_SRC = AUDIO_INPUTS / "BirdNET+_V3.0_Global_12K_FP16_pruned.onnx"
AUDIO_LABELS_SRC = AUDIO_INPUTS / "BirdNET+_V3.0_Global_12K_Labels.csv"
# The geo model: the files of the V4.1 release.
INPUTS = SRC / "geomodel-v4.1"
GEO_SRC = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_INT8.onnx"
GEO_FP32_SRC = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_FP32.onnx"
GEO_LABELS_SRC = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_Labels.txt"
GEO_SCAN_SRC = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_INT8_global_max.tsv"
TAX_SRC = SRC / "BirdNET+_Taxonomy_v0.6-Dec2026.csv"
# Training data of the audio model per species, from the model team.
TRAINING_SRC = SRC.parent / "december2026" / "Labels_v05_AllInSet04_durationEstimate.xlsx"
TRAINING_SECONDS_COLUMN = "durationEstimateWL"

AUDIO_VERSION = "3.0"
GEO_VERSION = "4.1"
GEO_PRECISION = "INT8"
# Marks the model set as the BirdNET Live build: pruned to the species both
# models share.
BUILD_TAG = "BNL"
TAXONOMY_VERSION = "0.6-Dec2026"
# The app's default geo threshold: the score at or above which a species is
# on a location's list. On the V4 score curve 0.03 is a bird reported on
# about 0.1 % of eBird checklists.
GEO_CUTOFF = 0.03
# A species no tagged release has shipped needs more than this many seconds of
# training audio. 30 minutes brings the App Bundle's base module to about
# 195 MB (limit: 200 MB) with the bundle of December 2026. Once the species
# images are delivered outside the base module, this can become a quality
# threshold of a few minutes.
MIN_TRAINING_SECONDS = 1800
# The newest released version when this build was made. The build needs the
# release tags; this one stands for "the tags are there".
LAST_RELEASE_TAG = "v1.4.0"
# Species the taxonomy split off after the audio model was trained: the class
# the audio model has for the species before the split -> the split-off
# species it also covers. The geo model scores each of them on its own, so
# without a merge the location filter hides the class wherever only the
# split-off species lives (the Marsh Wren in Utah, the Willet in North
# Dakota, the Great Horned Owl in South America). The build gives the class
# the highest score of all species it covers.
#
# The pairs are those of BirdNET-Analyzer's location filter
# (birdnet-team/BirdNET-Analyzer#1141): model-converter's `geomodel_ids.csv`
# plus the Penan Hawk-Cuckoo and the Tropical Horned Owl. Two more are added
# here because their eBird code is a form of the class's own code: the Paramo
# Horned Owl (`grhowl13`, class `grhowl`) and the Southern Blue Jewel-babbler
# (`blujeb5`, class `blujeb1`). A pair whose class
# the app does not ship is skipped; the build stops when a split-off species
# has an audio class of its own.
SPLIT_SPECIES = {
    ("BN01263", "Bubo virginianus"): [
        ("BN01260", "Bubo nacurutu"),
        ("BN01261", "Bubo nigrescens"),
    ],
    ("BN01514", "Camptostoma obsoletum"): [
        ("BN01510", "Camptostoma caucae"),
        ("BN01511", "Camptostoma flaviventre"),
        ("BN01513", "Camptostoma napaeum"),
        ("BN01515", "Camptostoma pusillum"),
        ("BN01516", "Camptostoma sclateri"),
    ],
    ("BN02318", "Cistothorus palustris"): [
        ("BN02317", "Cistothorus paludicola"),
    ],
    ("BN03238", "Diglossa cyanea"): [
        ("BN03247", "Diglossa melanopis"),
    ],
    ("BN03532", "Enicurus leschenaulti"): [
        ("BN03530", "Enicurus frontalis"),
        ("BN03537", "Enicurus sinensis"),
    ],
    ("BN04636", "Hierococcyx bocki"): [
        ("BN04642", "Hierococcyx tiganada"),
    ],
    ("BN04801", "Hypsipetes affinis"): [
        ("BN04809", "Hypsipetes flavicaudus"),
    ],
    ("BN05574", "Macropygia doreya"): [
        ("BN05571", "Macropygia albicapilla"),
    ],
    ("BN06059", "Mitrephanes phaeocercus"): [
        ("BN06057", "Mitrephanes aurantiiventris"),
    ],
    ("BN06322", "Myophonus caeruleus"): [
        ("BN06324", "Myophonus flavirostris"),
    ],
    ("BN06403", "Myzomela boiei"): [
        ("BN06399", "Myzomela annabellae"),
    ],
    ("BN06754", "Oenanthe lugens"): [
        ("BN06748", "Oenanthe halophila"),
    ],
    ("BN07205", "Patagona gigas"): [
        ("BN07206", "Patagona peruviana"),
    ],
    ("BN08627", "Pycnonotus plumosus"): [
        ("BN08628", "Pycnonotus porphyreus"),
    ],
    ("BN09924", "Tanysiptera galatea"): [
        ("BN09922", "Tanysiptera doris"),
        ("BN09926", "Tanysiptera margarethae"),
        ("BN09927", "Tanysiptera nais"),
        ("BN09932", "Tanysiptera rosseliana"),
    ],
    ("BN08561", "Ptilorrhoa caerulescens"): [
        ("BN08565", "Ptilorrhoa nigricrissus"),
    ],
    ("BN10331", "Tringa semipalmata"): [
        ("BN10327", "Tringa inornata"),
    ],
    ("BN10432", "Turdus albicollis"): [
        ("BN10503", "Turdus phaeopygus"),
    ],
}
# The audio weights are those of this release, so the build keeps its exact
# class set: a species that now stays below GEO_CUTOFF everywhere is not taken
# away, one that now just reaches it is not added, and the audio model comes
# out byte for byte the released file. Set to None for a build that selects the
# species again.
KEEP_CLASSES_OF_TAG: str | None = "v1.4.0"
# What the release states for the INT8 file against FP32 ("within about
# 0.2"); its export enforces 0.25.
INT8_TOLERANCE = 0.25
# The session config key that makes ONNX Runtime fold DequantizeLinear on
# stored weights. Must be in `ortSessionConfigs` of the app.
ORT_FOLD_INT8_WEIGHTS = "session.disable_quant_qdq"
ORT_OPTIONS_DART = REPO / "lib" / "features" / "inference" / "ort_session_options.dart"

CONFIG_OUT = ASSETS / "model_config.json"
LEGACY_SPECIES_OUT = TOOLS / "legacy_species.csv"
RELEASED_NAMES_OUT = REPO / "test" / "fixtures" / "released_species_names.txt"
SOUND_CLASS_NAMES_OUT = TOOLS / "sound_class_names.json"
RELEASE_ROOT = SRC / "release"
RELEASE_README_SRC = SRC / "RELEASE_README.md"
MODEL_LICENSE_SRC = REPO / "MODEL_LICENSE"
ACCEPTABLE_USE_SRC = REPO / "ACCEPTABLE_USE.md"

# The audio classification head: the weight is stored as fp16 behind a
# constant Cast, the bias as fp32. The geo model's per-class tensors are found
# by their shape (per_class_tensors).
AUDIO_HEAD_INITS = ["head.weight_stored_fp16", "head.bias"]
GEO_INPUT = "input"
GEO_OUTPUT = "probabilities"
AUDIO_OUTPUTS = {"predictions": "predictions", "embeddings": "embeddings"}

# Taxonomic classes the app has a per-class toggle for. A kept species must
# belong to one of them; everything else that survives is a sound class.
WILDLIFE_CLASSES = {"Aves", "Mammalia", "Amphibia", "Insecta"}

# Label files the app parses with a plain split, so these characters must not
# occur inside a field.
LABEL_DELIMITER = ";"


# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------

def load_taxonomy():
    with TAX_SRC.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    by_id = {r["birdnet_id"]: r for r in rows}
    by_name: dict[str, dict] = {r["scientific_name"]: r for r in rows}
    if len(by_id) != len(rows) or len(by_name) != len(rows):
        raise AssertionError("taxonomy has duplicate ids or scientific names")
    canonical = set(by_name)
    for r in rows:
        for alias in split_aliases(r["scientific_name_aliases"]):
            if alias in canonical:
                # A current name always beats a synonym of another taxon.
                continue
            if by_name.setdefault(alias, r) is not r:
                raise AssertionError(f"alias '{alias}' maps to two taxa")
    return rows, by_id, by_name


def split_aliases(value: str | None) -> list[str]:
    return [p.strip() for p in (value or "").replace(";", "|").split("|") if p.strip()]


def load_labels(path: Path) -> list[dict]:
    """A model team labels file: one row per class in output order."""
    with path.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    if [int(r["ix"]) for r in rows] != list(range(len(rows))):
        raise AssertionError(f"{path.name}: ix column is not 0..N-1 in file order")
    if len({r["birdnet_id"] for r in rows}) != len(rows):
        raise AssertionError(f"{path.name}: duplicate BirdNET IDs")
    return rows


def load_geo_labels() -> list[dict]:
    """The geo labels: one line per output, `birdnet_id<TAB>sci<TAB>common`."""
    labels = []
    for ix, line in enumerate(GEO_LABELS_SRC.read_text(encoding="utf-8-sig").splitlines()):
        parts = line.split("\t")
        if len(parts) != 3 or not parts[0].startswith("BN") or not parts[1]:
            raise AssertionError(f"unexpected geo label line {ix + 1}: {line!r}")
        labels.append({"ix": str(ix), "birdnet_id": parts[0],
                       "scientific_name": parts[1], "common_name": parts[2]})
    if len({g["birdnet_id"] for g in labels}) != len(labels):
        raise AssertionError("duplicate BirdNET IDs in the geo labels")
    return labels


def load_training_seconds(audio: list[dict], by_id: dict, by_name: dict) -> dict[str, float]:
    """BirdNET ID -> seconds of audio the class was trained on.

    The spreadsheet has no BirdNET IDs. Its rows are matched to the audio
    classes by, in this order, the Clements name, the eBird code, the GBIF,
    IOC or AviList name, the iNaturalist ID, a listed synonym, and last a
    name the taxonomy knows as an alias of the class. Each row is used once.
    """
    import openpyxl

    sheet = openpyxl.load_workbook(TRAINING_SRC, read_only=True, data_only=True).worksheets[0]
    values = list(sheet.iter_rows(values_only=True))
    header = [str(h) for h in values[0]]
    rows = [dict(zip(header, r)) for r in values[1:]]

    def synonyms(r) -> list[str]:
        try:
            return [str(x).strip() for x in ast.literal_eval(r["sciNameSynonyms"] or "[]")]
        except (ValueError, SyntaxError):
            return []

    def row_names(r) -> list[str]:
        return [str(r[k]).strip() for k in ("sciName (Clements/eBird/ML)", "sciName (GBIF)",
                                            "sciName (IOC)", "sciName (AviList)") if r[k]]

    row_keys = [
        lambda r: row_names(r)[:1] if r["sciName (Clements/eBird/ML)"] else [],
        lambda r: [str(r["code (Clements/eBird/ML)"]).strip()] if r["code (Clements/eBird/ML)"] else [],
        row_names,
        lambda r: [str(r["iNatTaxonId"]).strip()] if r["iNatTaxonId"] else [],
        synonyms,
    ]

    def class_keys(a: dict, level: int) -> list[str]:
        taxon = by_id[a["birdnet_id"]]
        names = [a["scientific_name"], taxon["scientific_name"]]
        if level == 1:
            return [a.get("ebird_code") or ""]
        if level == 3:
            return [str(a.get("inat_id") or "").split(".")[0]]
        if level == 4:
            return names + split_aliases(taxon["scientific_name_aliases"])
        return names

    match: dict[str, int] = {}
    used: set[int] = set()
    for level, keys_of in enumerate(row_keys):
        index: dict[str, list[int]] = {}
        for i, r in enumerate(rows):
            for key in keys_of(r):
                index.setdefault(key, []).append(i)
        for a in audio:
            if a["birdnet_id"] in match:
                continue
            for key in class_keys(a, level):
                free = [i for i in index.get(key, []) if i not in used] if key else []
                if free:
                    match[a["birdnet_id"]] = free[0]
                    used.add(free[0])
                    break
    for a in audio:
        if a["birdnet_id"] in match:
            continue
        for i, r in enumerate(rows):
            if i in used:
                continue
            if any((by_name.get(n) or {}).get("birdnet_id") == a["birdnet_id"]
                   for n in row_names(r) + synonyms(r)):
                match[a["birdnet_id"]] = i
                used.add(i)
                break

    unmatched = [a["scientific_name"] for a in audio
                 if a["birdnet_id"] not in match
                 and by_id[a["birdnet_id"]]["record_type"] != "sound_class"]
    if unmatched:
        raise AssertionError(f"no training data row for {unmatched[:20]}")
    print(f"  training data rows matched     : {len(match):,} of {len(audio):,} classes")
    return {bid: float(rows[i][TRAINING_SECONDS_COLUMN]) for bid, i in match.items()}


def split_rows(audio: list[dict], geo: list[dict], by_id: dict) -> dict[str, list[int]]:
    """BirdNET ID of an audio class -> geo rows of the split-off species the
    class also covers (SPLIT_SPECIES, checked against both label sets)."""
    audio_ids = {a["birdnet_id"] for a in audio}
    geo_by_id = {g["birdnet_id"]: int(g["ix"]) for g in geo}
    covered: set[str] = set()
    out: dict[str, list[int]] = {}
    for (bid, name), parts in SPLIT_SPECIES.items():
        for part_id, part_name in [(bid, name), *parts]:
            taxon = by_id.get(part_id)
            if taxon is None or taxon["scientific_name"] != part_name:
                raise AssertionError(f"SPLIT_SPECIES: {part_id} is not {part_name}")
            if part_id not in geo_by_id:
                raise AssertionError(f"SPLIT_SPECIES: {part_name} has no geo class")
        if bid not in audio_ids:
            raise AssertionError(f"SPLIT_SPECIES: {name} has no audio class")
        for part_id, part_name in parts:
            if part_id in audio_ids:
                raise AssertionError(f"SPLIT_SPECIES: {part_name} has an audio class of its own")
            if part_id in covered:
                raise AssertionError(f"SPLIT_SPECIES: {part_name} is listed twice")
            covered.add(part_id)
        out[bid] = [geo_by_id[part_id] for part_id, _ in parts]
    # The taxonomy records some splits itself. One it has and the table does
    # not is a new mismatch, so it must not go unnoticed.
    by_name = {t["scientific_name"]: t for t in by_id.values()}
    for taxon in by_id.values():
        parent = by_name.get(taxon.get("split_from") or "")
        if (parent and parent["birdnet_id"] in audio_ids and taxon["birdnet_id"] in geo_by_id
                and taxon["birdnet_id"] not in audio_ids | covered):
            raise AssertionError(
                f"{taxon['scientific_name']} was split from {parent['scientific_name']} and "
                "has no audio class: add it to SPLIT_SPECIES")
    return out


def load_geo_scan() -> dict[int, float]:
    """Geo row index -> global max score, for rows that reached the cutoff."""
    with GEO_SCAN_SRC.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    if not rows or "stage" not in rows[0]:
        raise AssertionError(
            f"{GEO_SCAN_SRC.name} has no refinement stages: rerun scan_geomodel_global.py")
    return {int(r["index"]): float(r["max_score"]) for r in rows
            if float(r["max_score"]) >= GEO_CUTOFF}


# ---------------------------------------------------------------------------
# Species selection
# ---------------------------------------------------------------------------

def released_classes(tag: str) -> tuple[set[str], str]:
    """BirdNET IDs of the classes of a release and the SHA-256 of its audio
    model."""
    def show(path: str) -> str:
        return subprocess.run(["git", "-C", str(REPO), "show", f"{tag}:assets/models/{path}"],
                              check=True, capture_output=True).stdout.decode("utf-8-sig")

    cfg = json.loads(show("model_config.json"))["audioModel"]
    labels = csv.DictReader(show(cfg["labels"]["file"]).splitlines(),
                            delimiter=cfg["labels"]["delimiter"])
    ids = {row[cfg["labels"]["columns"]["birdnetId"]] for row in labels}
    pointer = dict(line.split(" ", 1) for line in show(cfg["onnx"]["modelFile"]).splitlines())
    return ids, pointer["oid"].removeprefix("sha256:")


def select_species(audio, geo, by_id, scan, training, released_ids, splits, keep_ids=None):
    geo_by_id = {g["birdnet_id"]: g for g in geo}
    geo_unresolved = sorted(i for i in geo_by_id if i not in by_id)
    # The scan output names each row; it must be a scan of this labels file.
    with GEO_SCAN_SRC.open(encoding="utf-8", newline="") as f:
        scan_rows = list(csv.DictReader(f, delimiter="\t"))
        if len(scan_rows) != len(geo):
            raise AssertionError(
                f"{GEO_SCAN_SRC.name} lists {len(scan_rows):,} of {len(geo):,} species: "
                "rerun scan_geomodel_global.py with --cutoff 0")
        for r in scan_rows:
            if geo[int(r["index"])]["birdnet_id"] != r["id"]:
                raise AssertionError(
                    f"{GEO_SCAN_SRC.name} row {r['index']} is {r['id']}, the labels say "
                    f"{geo[int(r['index'])]['birdnet_id']}: rerun scan_geomodel_global.py")

    kept = []
    released_lost: list[str] = []
    stats = {"sound_class": 0, "no_geo": 0, "below_cutoff": 0, "other_class": 0,
             "little_training": 0, "released_little_training": 0,
             "kept_below_cutoff": [], "not_added": []}
    left_out: dict[str, list[str]] = {"no_geo": [], "below_cutoff": [], "other_class": [],
                                      "little_training": []}
    for a in audio:
        taxon = by_id.get(a["birdnet_id"])
        if taxon is None:
            raise AssertionError(f"audio class {a['birdnet_id']} missing from taxonomy")
        if taxon["record_type"] == "sound_class":
            stats["sound_class"] += 1
            kept.append({"audio": a, "taxon": taxon, "geo_ix": None, "covers": [],
                         "sound_class": True})
            continue
        g = geo_by_id.get(taxon["birdnet_id"])
        described = (f"{taxon['scientific_name']} ({taxon['common_name']}, "
                     f"{taxon['taxon_group']})")
        if g is None:
            stats["no_geo"] += 1
            left_out["no_geo"].append(described)
            if taxon["birdnet_id"] in released_ids:
                released_lost.append(f"{described}: no geo class")
            continue
        if g["scientific_name"] != taxon["scientific_name"]:
            raise AssertionError(
                f"{taxon['birdnet_id']} is {g['scientific_name']} in the geo labels and "
                f"{taxon['scientific_name']} in the taxonomy")
        covers = splits.get(taxon["birdnet_id"], [])
        reaches_cutoff = any(ix in scan for ix in [int(g["ix"]), *covers])
        if keep_ids is not None and taxon["birdnet_id"] in keep_ids and not reaches_cutoff:
            stats["kept_below_cutoff"].append(described)
        elif not reaches_cutoff:
            stats["below_cutoff"] += 1
            left_out["below_cutoff"].append(described)
            if taxon["birdnet_id"] in released_ids:
                released_lost.append(f"{described}: geo never >= cutoff")
            continue
        if taxon["taxon_group"] not in WILDLIFE_CLASSES:
            # The app treats every class it has no toggle for as a sound
            # class, so these cannot ship until it has one.
            stats["other_class"] += 1
            left_out["other_class"].append(described)
            if taxon["birdnet_id"] in released_ids:
                released_lost.append(f"{described}: class without app toggle")
            continue
        seconds = training.get(taxon["birdnet_id"], 0.0)
        if seconds <= MIN_TRAINING_SECONDS:
            if taxon["birdnet_id"] in released_ids:
                stats["released_little_training"] += 1
            else:
                stats["little_training"] += 1
                left_out["little_training"].append(f"{seconds:7.0f} s  {described}")
                continue
        if keep_ids is not None and taxon["birdnet_id"] not in keep_ids:
            stats["not_added"].append(described)
            continue
        kept.append({"audio": a, "taxon": taxon, "geo_ix": int(g["ix"]), "covers": covers,
                     "sound_class": False})

    kept.sort(key=lambda k: int(k["audio"]["ix"]))
    species = [k for k in kept if not k["sound_class"]]
    sounds = [k for k in kept if k["sound_class"]]

    print(f"  audio source classes           : {len(audio):,}")
    print(f"  geo source labels              : {len(geo):,}")
    print(f"  geo labels not in taxonomy     : {len(geo_unresolved):,} {geo_unresolved}")
    print(f"  geo rows >= {GEO_CUTOFF} globally      : {len(scan):,}")
    print(f"  audio: no geo counterpart      : {stats['no_geo']:,}")
    print(f"  audio: geo never >= cutoff     : {stats['below_cutoff']:,}")
    print(f"  audio: class without app toggle: {stats['other_class']:,}")
    print(f"  audio: <= {MIN_TRAINING_SECONDS} s of training, never released: "
          f"{stats['little_training']:,}")
    print(f"  kept although <= {MIN_TRAINING_SECONDS} s (released before): "
          f"{stats['released_little_training']:,}")
    for reason, title in (("no_geo", "no geo class"), ("below_cutoff", "never >= cutoff"),
                          ("other_class", "class without app toggle"),
                          ("little_training", "little training data")):
        if left_out[reason]:
            print(f"  left out, {title}:")
            for described in sorted(left_out[reason]):
                print(f"      {described}")
    if keep_ids is not None:
        for key, title in (("kept_below_cutoff", f"kept although never >= {GEO_CUTOFF}"),
                           ("not_added", "pass the rules but are not in the release")):
            print(f"  {title} ({KEEP_CLASSES_OF_TAG} class set): {len(stats[key])}")
            for described in sorted(stats[key]):
                print(f"      {described}")
    # A released species the audio model still has a class for becomes a
    # legacy species when it fails one of the rules above. That is allowed,
    # but it takes a species away from users, so it must not go unnoticed.
    print(f"  RELEASED SPECIES NO LONGER DETECTED although the audio model has "
          f"them: {len(released_lost):,}")
    for line in sorted(released_lost):
        print(f"      {line}")
    print(f"  kept species (audio and geo)   : {len(species):,}")
    print(f"  kept sound classes (audio only): {len(sounds):,}")

    if keep_ids is not None and {k["taxon"]["birdnet_id"] for k in kept} != keep_ids:
        raise AssertionError(f"the class set is not that of {KEEP_CLASSES_OF_TAG}")
    names = [k["taxon"]["scientific_name"] for k in kept]
    if len(set(names)) != len(names):
        raise AssertionError("duplicate scientific names in the kept set")
    if any(k["taxon"]["taxon_group"] not in WILDLIFE_CLASSES for k in species):
        raise AssertionError("a kept species is in a class the app has no toggle for")
    return species, sounds


# ---------------------------------------------------------------------------
# ONNX pruning
# ---------------------------------------------------------------------------

def prune_init(model, name: str, indices: np.ndarray) -> None:
    for init in model.graph.initializer:
        if init.name == name:
            arr = numpy_helper.to_array(init)
            init.CopyFrom(numpy_helper.from_array(np.take(arr, indices, axis=0), name=name))
            return
    raise ValueError(f"initializer not found: {name}")


def update_dims(model, old_count: int, new_count: int) -> None:
    for vi in list(model.graph.output) + list(model.graph.value_info):
        for dim in vi.type.tensor_type.shape.dim:
            if dim.dim_value == old_count:
                dim.dim_value = new_count
    for init in model.graph.initializer:
        if init.data_type != TensorProto.INT64:
            continue
        arr = numpy_helper.to_array(init)
        if (arr == old_count).any():
            init.CopyFrom(numpy_helper.from_array(
                np.where(arr == old_count, new_count, arr), name=init.name))


def check_export(model, outputs: list[str]) -> None:
    """The properties of the export this build relies on instead of rewriting
    the graph itself (see docs/developer/model-export-checklist.md)."""
    g = model.graph
    if [o.name for o in g.output] != outputs:
        raise AssertionError(f"unexpected outputs: {[o.name for o in g.output]}")
    old_ops = {n.op_type for n in g.node} & {"STFT", "DFT", "Pow"}
    if old_ops:
        raise AssertionError(
            f"the export still uses {sorted(old_ops)}: it predates the MatMul DFT "
            "front end or the fp16-safe GeM pooling")
    # Mixed precision: fp16 only inside convolutions, each between a Cast to
    # fp16 and Casts back to fp32.
    inits = {t.name: t.data_type for t in g.initializer}
    producers = {o: n for n in g.node for o in n.output}
    consumers: dict[str, list] = {}
    for n in g.node:
        for i in n.input:
            consumers.setdefault(i, []).append(n)

    def cast_to(n) -> int | None:
        if n is None or n.op_type != "Cast":
            return None
        return next(a.i for a in n.attribute if a.name == "to")

    fp16_convs = 0
    for n in g.node:
        if n.op_type == "Cast" or not any(inits.get(i) == TensorProto.FLOAT16 for i in n.input):
            continue
        users = consumers.get(n.output[0], [])
        if (n.op_type != "Conv"
                or cast_to(producers.get(n.input[0])) != TensorProto.FLOAT16
                or not users
                or any(cast_to(u) != TensorProto.FLOAT for u in users)):
            raise AssertionError(f"{n.op_type} '{n.name}' computes in fp16 outside a cast pair")
        fp16_convs += 1
    if any(n.op_type == "Conv" for n in g.node) and fp16_convs == 0:
        raise AssertionError("no convolution runs in fp16: the export is not mixed precision")


def build_audio_model(out_path: Path, indices: np.ndarray, old_count: int) -> None:
    model = onnx.load(str(AUDIO_SRC))
    check_export(model, list(AUDIO_OUTPUTS.values()))
    for name in AUDIO_HEAD_INITS:
        prune_init(model, name, indices)
    update_dims(model, old_count, len(indices))
    onnx.checker.check_model(model)
    onnx.save(model, str(out_path))
    fp16 = {t.name for t in model.graph.initializer if t.data_type == TensorProto.FLOAT16}
    fp16_convs = sum(1 for n in model.graph.node if n.op_type == "Conv" and n.input[1] in fp16)
    print(f"    {out_path.name}: {old_count:,} -> {len(indices):,} classes, "
          f"{fp16_convs} fp16 convolutions, {out_path.stat().st_size / 1e6:.1f} MB")


def check_geo_export(model) -> int:
    """The properties of the geo export this build relies on. Returns the
    number of source classes."""
    g = model.graph
    if [i.name for i in g.input] != [GEO_INPUT] or [o.name for o in g.output] != [GEO_OUTPUT]:
        raise AssertionError(
            f"unexpected tensors: {[i.name for i in g.input]} -> {[o.name for o in g.output]}")
    count = g.output[0].type.tensor_type.shape.dim[-1].dim_value
    # INT8 file: 8-bit weights behind DequantizeLinear, float32 arithmetic.
    # Activations are never quantized (no QuantizeLinear, no integer kernels).
    ops = {n.op_type for n in g.node}
    integer_ops = ops & {"QuantizeLinear", "MatMulInteger", "ConvInteger",
                         "DynamicQuantizeLinear", "QLinearMatMul", "QGemm"}
    if integer_ops:
        raise AssertionError(f"the export quantizes activations: {sorted(integer_ops)}")
    inits = {t.name: t for t in g.initializer}
    dequant = [n for n in g.node if n.op_type == "DequantizeLinear"]
    if not dequant:
        raise AssertionError("no DequantizeLinear: this is not the int8-weights export")
    for n in dequant:
        if any(i not in inits for i in n.input) or inits[n.input[0]].data_type != TensorProto.INT8:
            raise AssertionError(f"{n.name} does not dequantize a stored int8 weight")
    stray = [t.name for t in g.initializer
             if t.data_type not in (TensorProto.FLOAT, TensorProto.INT8, TensorProto.INT64)]
    if stray:
        raise AssertionError(f"unexpected initializer types: {stray[:5]}")
    return count


def per_class_tensors(model, count: int) -> list[str]:
    """Every stored tensor of the geo model with one row per class: the
    head's int8 weight, its per-row scale and zero point, the bias, and the
    score curve's offset, floor and cap."""
    g = model.graph
    names = [t.name for t in g.initializer if t.dims and t.dims[0] == count]
    elsewhere = [t.name for t in g.initializer if count in list(t.dims)[1:]]
    in_constants = [n.name for n in g.node if n.op_type == "Constant"
                    for a in n.attribute if a.name == "value" and count in list(a.t.dims)]
    if elsewhere or in_constants:
        raise AssertionError(f"class-sized tensors the build cannot prune: {elsewhere + in_constants}")
    if not names:
        raise AssertionError("no per-class tensors found")
    return names


def merge_split_species(model, species: list[dict], row_count: int) -> None:
    """Give every class the highest score of the species it covers.

    The pruned head has one row per kept species, followed by the rows of the
    split-off species. `Gather` lines up each species with the rows it covers
    (its own row repeated where it covers fewer) and `ReduceMax` keeps the
    highest, so the model has one output per kept species again and a species
    without split-off relatives keeps its score bit for bit.
    """
    g = model.graph
    width = 1 + max(len(k["covers"]) for k in species)
    table = np.empty((len(species), width), dtype=np.int64)
    extra = len(species)
    for i, k in enumerate(species):
        table[i] = i
        for j in range(len(k["covers"])):
            table[i, 1 + j] = extra
            extra += 1
    if extra != row_count:
        raise AssertionError("split-off rows and pruned rows disagree")
    producer = next(n for n in g.node if GEO_OUTPUT in n.output)
    if producer.op_type != "Sigmoid" or any(GEO_OUTPUT in n.input for n in g.node):
        raise AssertionError("the geo model no longer ends in a Sigmoid")
    producer.output[0] = "row_probabilities"
    g.initializer.extend([
        numpy_helper.from_array(table, name="split_species_rows"),
        numpy_helper.from_array(np.asarray([2], dtype=np.int64), name="split_species_axis"),
    ])
    g.node.extend([
        helper.make_node("Gather", ["row_probabilities", "split_species_rows"],
                         ["covered_probabilities"], name="split_species_gather", axis=1),
        helper.make_node("ReduceMax", ["covered_probabilities", "split_species_axis"],
                         [GEO_OUTPUT], name="split_species_max", keepdims=0),
    ])


def build_geo_model(out_path: Path, species: list[dict], old_count: int) -> None:
    """Prune the geo model to the kept species, in audio label order, and
    merge the split-off species into the classes that cover them."""
    model = onnx.load(str(GEO_SRC))
    if check_geo_export(model) != old_count:
        raise AssertionError("the geo model and its labels disagree on the class count")
    covers = [ix for k in species for ix in k["covers"]]
    rows = np.asarray([k["geo_ix"] for k in species] + covers, dtype=np.int64)
    names = per_class_tensors(model, old_count)
    for name in names:
        prune_init(model, name, rows)
    for vi in list(model.graph.output) + list(model.graph.value_info):
        for dim in vi.type.tensor_type.shape.dim:
            if dim.dim_value == old_count:
                dim.dim_value = len(species)
    for init in model.graph.initializer:
        if init.data_type == TensorProto.INT64 and (numpy_helper.to_array(init) == old_count).any():
            raise AssertionError(f"{init.name} holds the class count as a shape constant")
    if covers:
        merge_split_species(model, species, len(rows))
        print(f"    merged {len(covers)} split-off species into "
              f"{sum(1 for k in species if k['covers'])} classes")
    onnx.checker.check_model(model, full_check=True)
    onnx.save(model, str(out_path))
    print(f"    pruned per-class tensors: {', '.join(names)}")
    print(f"    {out_path.name}: {old_count:,} -> {len(species):,} species, "
          f"{out_path.stat().st_size / 1e6:.1f} MB")


# ---------------------------------------------------------------------------
# Labels, blacklist, sidecar files, config
# ---------------------------------------------------------------------------

def label_names(k: dict) -> tuple[str, str]:
    """Scientific + English common name of a kept class.

    Species use the taxonomy's canonical names. Sound classes use the model's
    own label, which names what the class was trained on.
    """
    if k["sound_class"]:
        return k["audio"]["scientific_name"], k["audio"]["common_name"]
    return k["taxon"]["scientific_name"], k["taxon"]["common_name"]


def write_audio_labels(path: Path, kept: list[dict]) -> None:
    fields = ["idx", "birdnet_id", "sci_name", "com_name", "class"]
    with path.open("w", encoding="utf-8", newline="") as f:
        f.write(LABEL_DELIMITER.join(fields) + "\n")
        for idx, k in enumerate(kept):
            sci, com = label_names(k)
            row = [str(idx), k["taxon"]["birdnet_id"], sci, com, k["taxon"]["taxon_group"]]
            for value in row:
                if LABEL_DELIMITER in value or "\n" in value or not value:
                    raise AssertionError(f"unsafe or empty label field: {row}")
            f.write(LABEL_DELIMITER.join(row) + "\n")


def write_geo_labels(path: Path, species: list[dict]) -> None:
    with path.open("w", encoding="utf-8", newline="") as f:
        for k in species:
            sci, com = label_names(k)
            row = [k["taxon"]["birdnet_id"], sci, com]
            if any("\t" in v or not v for v in row):
                raise AssertionError(f"unsafe or empty geo label field: {row}")
            f.write("\t".join(row) + "\n")


def carry_blacklist(old_cfg: dict, kept: list[dict], by_name: dict, out_path: Path) -> None:
    """Re-key the hand-curated score blacklist (English common name -> factor)
    onto the new labels by way of the scientific name."""
    old_audio = old_cfg["audioModel"]
    # The values are tuned for these audio weights, which this build does not
    # change, so they are carried over as they are.
    old_blacklist = json.loads(git_show_asset(old_audio["scoreBlacklistFile"]))
    cols = old_audio["labels"]["columns"]
    old_text = git_show_asset(old_audio["labels"]["file"])
    old_rows = list(csv.DictReader(old_text.splitlines(), delimiter=old_audio["labels"]["delimiter"]))
    old_sci_by_com = {r[cols["commonName"]]: r[cols["scientificName"]] for r in old_rows}
    new_com_by_id = {k["taxon"]["birdnet_id"]: label_names(k)[1] for k in kept}

    out: dict[str, float] = {}
    for com, factor in old_blacklist.items():
        sci = old_sci_by_com.get(com) or next(
            (label_names(k)[0] for k in kept if label_names(k)[1] == com), None)
        taxon = by_name.get(sci) if sci else None
        new_com = new_com_by_id.get(taxon["birdnet_id"]) if taxon else None
        if new_com is None:
            raise AssertionError(f"score blacklist entry '{com}' has no class in the new model")
        if new_com != com:
            print(f"    blacklist: '{com}' -> '{new_com}'")
        out[new_com] = factor
    out_path.write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"    score blacklist: {len(out)} entries -> {out_path.name}")


def git_show_asset(name: str) -> str:
    """Read an asset from the assets folder or, when this script has already
    removed it, as last committed."""
    path = ASSETS / name
    if path.exists():
        return path.read_text(encoding="utf-8-sig")
    out = subprocess.run(
        ["git", "-C", str(REPO), "log", "--all", "-1", "--format=%H", "--", f"assets/models/{name}"],
        check=True, capture_output=True, text=True).stdout.strip()
    if not out:
        raise FileNotFoundError(name)
    # The commit that last touched the file may be its deletion; use its parent.
    for rev in (out, f"{out}~1"):
        r = subprocess.run(["git", "-C", str(REPO), "show", f"{rev}:assets/models/{name}"],
                           capture_output=True)
        if r.returncode == 0:
            return r.stdout.decode("utf-8-sig")
    raise FileNotFoundError(name)


def release_tags() -> list[str]:
    """The tags of released versions (`v1.3.1`), not backup or test tags.

    The species selection, the legacy species list and the released names all
    depend on them, so a clone without tags must not build."""
    tags = subprocess.run(
        ["git", "-C", str(REPO), "tag", "--list"],
        check=True, capture_output=True, text=True).stdout.split()
    releases = [t for t in tags if re.fullmatch(r"v\d+\.\d+\.\d+", t)]
    if LAST_RELEASE_TAG not in releases:
        raise AssertionError(
            f"release tag {LAST_RELEASE_TAG} not found: fetch the tags (git fetch --tags)")
    return releases


def historic_label_names() -> dict[str, str]:
    """Every scientific name a released label file has carried, with the
    English common name it was shown under.

    "Released" means present in a tagged version. Label files that only ever
    existed between releases (the unpruned 11K/12K sets from early
    development, the November 2026 build) never reached a user's device.
    """
    revs = release_tags()
    seen_blobs: set[str] = set()
    names: dict[str, str] = {}
    for rev in revs:
        tree = subprocess.run(
            ["git", "-C", str(REPO), "ls-tree", "-r", rev, "--", "assets/models"],
            check=True, capture_output=True, text=True).stdout.splitlines()
        for line in tree:
            meta, path = line.split("\t", 1)
            blob = meta.split()[2]
            if "labels" not in path.lower() or blob in seen_blobs:
                continue
            seen_blobs.add(blob)
            text = subprocess.run(["git", "-C", str(REPO), "cat-file", "-p", blob],
                                  check=True, capture_output=True).stdout.decode("utf-8-sig")
            lines = text.splitlines()
            if not lines:
                continue
            if "\t" in lines[0]:
                for l in lines:
                    p = l.split("\t")
                    if len(p) >= 2 and p[1].strip():
                        names.setdefault(p[1].strip(), p[2].strip() if len(p) > 2 else "")
                continue
            header = lines[0].split(";")
            if "sci_name" not in header:
                raise AssertionError(f"unknown historic label format in {path}: {header}")
            si, ci = header.index("sci_name"), header.index("com_name")
            for l in lines[1:]:
                p = l.split(";")
                if len(p) > ci and p[si].strip():
                    names.setdefault(p[si].strip(), p[ci].strip())
    return names


def write_released_names(kept: list[dict]) -> None:
    """Every scientific name a user's stored sessions may contain: the names
    of all released label files plus the ones this build ships."""
    names = set(historic_label_names()) | {label_names(k)[0] for k in kept}
    RELEASED_NAMES_OUT.parent.mkdir(parents=True, exist_ok=True)
    RELEASED_NAMES_OUT.write_text("\n".join(sorted(names)) + "\n", encoding="utf-8")
    print(f"    released species names: {len(names):,} -> {RELEASED_NAMES_OUT.name}")


def write_legacy_species(kept: list[dict], by_name: dict) -> None:
    """Species earlier app releases could store in a session but the current
    model has no class for. tools/build_species_bundle.py adds a taxonomy row
    for each, so their names, translations, images and links keep working."""
    current_ids = {k["taxon"]["birdnet_id"] for k in kept}
    historic = historic_label_names()
    rows: dict[str, dict] = {}
    unresolved = []
    for sci, com in sorted(historic.items()):
        taxon = by_name.get(sci)
        if taxon is None:
            unresolved.append((sci, com))
            continue
        if taxon["birdnet_id"] in current_ids:
            continue
        rows.setdefault(taxon["birdnet_id"], {
            "birdnet_id": taxon["birdnet_id"],
            "scientific_name": taxon["scientific_name"],
            "common_name": taxon["common_name"],
        })
    with LEGACY_SPECIES_OUT.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["birdnet_id", "scientific_name", "common_name"],
                           lineterminator="\n")
        w.writeheader()
        for row in sorted(rows.values(), key=lambda r: r["scientific_name"]):
            w.writerow(row)
    print(f"    legacy species: {len(rows):,} of {len(historic):,} historic names "
          f"-> {LEGACY_SPECIES_OUT.name}")
    print(f"    historic names the taxonomy cannot resolve: {len(unresolved)} "
          "(they keep showing the name stored with the detection)")
    for sci, com in unresolved:
        print(f"        {sci} ({com})")


def write_sound_class_names(sounds: list[dict]) -> None:
    """The model's own names of its sound classes, in every language the
    labels file carries.

    The labels file names each sound class completely and consistently, while
    the taxonomy has gaps for them (no Chinese name for "Siren", a different
    English name for four classes). The species bundle therefore takes sound
    class names from here and everything else from the taxonomy.
    """
    out = {}
    for k in sounds:
        a, t = k["audio"], k["taxon"]
        names = {key[len("common_name_"):]: value for key, value in a.items()
                 if key.startswith("common_name_") and value}
        out[t["birdnet_id"]] = {
            "scientific_name": a["scientific_name"],
            "taxonomy_scientific_name": t["scientific_name"],
            "common_name": a["common_name"],
            "common_names": names,
        }
    SOUND_CLASS_NAMES_OUT.write_text(
        json.dumps(out, indent=2, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
    print(f"    sound class names: {len(out)} -> {SOUND_CLASS_NAMES_OUT.name}")


def check_model_file_names(names: dict) -> None:
    """Two different models must never share a file name and version: the
    copy Android extracts is named `<file name>_v<version>`.

    A name a tagged release has used is refused outright. A name that only an
    unreleased commit has used (HEAD) is accepted when the file size differs,
    because Android replaces an extracted copy whose size differs from the
    bundled file, and the other platforms read the bundled file in place.
    """
    tags = release_tags()
    for key in ("audio", "geo"):
        name = names[key]
        size = (ASSETS / name).stat().st_size
        digest = hashlib.sha256((ASSETS / name).read_bytes()).hexdigest()
        for rev in tags + ["HEAD"]:
            r = subprocess.run(["git", "-C", str(REPO), "show", f"{rev}:assets/models/{name}"],
                               capture_output=True)
            if r.returncode != 0:
                continue
            pointer = dict(l.split(" ", 1) for l in r.stdout.decode("utf-8").splitlines() if " " in l)
            if pointer.get("oid") == f"sha256:{digest}":
                continue
            if rev != "HEAD":
                raise AssertionError(f"{name} is the name of a different model in release {rev}")
            if int(pointer.get("size", -1)) == size:
                raise AssertionError(
                    f"{name} has the name and size of a different model at HEAD: "
                    "devices would keep the old copy")
            print(f"    {name}: replaces an unreleased model of the same name "
                  f"({int(pointer['size']):,} -> {size:,} bytes)")


def write_release(names: dict, kept: list[dict], species: list[dict], size: str) -> None:
    """Package the standalone model release.

    The ONNX files are copies of the app's assets, so what is released is
    exactly what the app's unit and integration tests exercise. The labels
    file follows the layout of the model team's labels file (one row per
    audio class, every translation) and adds the geo-model index.
    """
    folder_name = f"BirdNET+_V{AUDIO_VERSION}_Global_{size}_{BUILD_TAG}"
    out = RELEASE_ROOT / folder_name
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)

    for key in ("audio", "geo"):
        shutil.copyfile(ASSETS / names[key], out / names[key])

    # Unified labels: `ix` is the audio output index, `geo_ix` the geo-model
    # output index (empty for sound classes, which have no range).
    geo_ix = {k["taxon"]["birdnet_id"]: i for i, k in enumerate(species)}
    with AUDIO_LABELS_SRC.open(encoding="utf-8-sig", newline="") as f:
        source_fields = list(csv.DictReader(f).fieldnames)
    name_fields = [c for c in source_fields if c.startswith("common_name_")]
    head_fields = [c for c in source_fields if not c.startswith("common_name_")]
    fields = head_fields + ["record_type", "geo_ix"] + name_fields
    labels_path = out / names["release_labels"]
    with labels_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        for ix, k in enumerate(kept):
            sci, com = label_names(k)
            row = {c: k["audio"].get(c, "") for c in source_fields}
            row.update({
                "ix": ix,
                "birdnet_id": k["taxon"]["birdnet_id"],
                "scientific_name": sci,
                "common_name": com,
                "taxon_group": k["taxon"]["taxon_group"],
                "record_type": k["taxon"]["record_type"],
                "geo_ix": geo_ix.get(k["taxon"]["birdnet_id"], ""),
            })
            w.writerow(row)

    # The release labels must describe the same classes, in the same order,
    # as the label files the app reads.
    with labels_path.open(encoding="utf-8", newline="") as f:
        released = list(csv.DictReader(f))
    app_audio = (ASSETS / names["audio_labels"]).read_text(encoding="utf-8").splitlines()[1:]
    app_geo = (ASSETS / names["geo_labels"]).read_text(encoding="utf-8").splitlines()
    if [r["scientific_name"] for r in released] != [l.split(LABEL_DELIMITER)[2] for l in app_audio]:
        raise AssertionError("release labels and app audio labels disagree")
    released_geo = sorted((int(r["geo_ix"]), r["scientific_name"]) for r in released if r["geo_ix"])
    if [name for _, name in released_geo] != [l.split("\t")[1] for l in app_geo]:
        raise AssertionError("release geo_ix and app geo labels disagree")
    if [i for i, _ in released_geo] != list(range(len(app_geo))):
        raise AssertionError("release geo_ix is not 0..N-1")

    readme = RELEASE_README_SRC.read_text(encoding="utf-8")
    for key, value in {
        "{AUDIO_FILE}": names["audio"],
        "{GEO_FILE}": names["geo"],
        "{LABELS_FILE}": names["release_labels"],
        "{SPECIES}": f"{len(species):,}",
        "{SOUND_CLASSES}": str(len(kept) - len(species)),
        "{CLASSES}": f"{len(kept):,}",
        "{AUDIO_VERSION}": AUDIO_VERSION,
        "{GEO_VERSION}": GEO_VERSION,
        "{TAXONOMY_VERSION}": TAXONOMY_VERSION,
        "{GEO_CUTOFF}": f"{GEO_CUTOFF:.2f}",
        "{SIZE}": size,
    }.items():
        readme = readme.replace(key, value)
    if "{" in readme.split("```")[0]:
        raise AssertionError("unfilled placeholder in the release README")
    (out / "README.md").write_text(readme, encoding="utf-8", newline="\n")

    # License and acceptable-use scaffolding, as in birdnet-V3.0-dev.
    license_text = MODEL_LICENSE_SRC.read_text(encoding="utf-8").replace("\r\n", "\n")
    start = license_text.index("Apache License\nVersion 2.0")
    header = "\n".join([
        "# Apache License 2.0 — Model Weights",
        "",
        "Copyright (c) 2026 The BirdNET Team",
        "",
        f"This license covers the BirdNET+ V{AUDIO_VERSION} {BUILD_TAG} model files in this folder: the",
        "audio model, the geo-model, and the label file.",
        "",
        "Expectations for responsible use of the models are described in",
        "[`ACCEPTABLE_USE.md`](ACCEPTABLE_USE.md); that document is guidance and does not",
        "add conditions to this license.",
        "",
        "---",
        "",
        "```",
        "",
    ])
    (out / "MODEL_LICENSE.md").write_text(
        header + license_text[start:].rstrip("\n") + "\n```\n",
        encoding="utf-8", newline="\n")
    (out / "ACCEPTABLE_USE.md").write_text(
        ACCEPTABLE_USE_SRC.read_text(encoding="utf-8").replace("\r\n", "\n"),
        encoding="utf-8", newline="\n")

    files = sorted(p for p in out.iterdir() if p.name != "SHA256SUMS")
    with (out / "SHA256SUMS").open("w", encoding="utf-8", newline="\n") as f:
        for path in files:
            f.write(f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n")

    zip_path = RELEASE_ROOT / f"{folder_name}.zip"
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for path in sorted(out.iterdir()):
            z.write(path, f"{folder_name}/{path.name}")
    print(f"    release: {out}")
    for path in sorted(out.iterdir()):
        print(f"      {path.name}  ({path.stat().st_size / 1e6:.2f} MB)")
    print(f"      -> {zip_path.name}  ({zip_path.stat().st_size / 1e6:.1f} MB)")


def write_config(old_cfg: dict, names: dict, n_species: int, n_sounds: int) -> None:
    cfg = json.loads(json.dumps(old_cfg))
    total = n_species + n_sounds
    size = f"{round(n_species / 1000)}K"

    audio = cfg["audioModel"]
    audio["name"] = f"BirdNET+ V{AUDIO_VERSION} Global {size} FP16 {BUILD_TAG}"
    audio["version"] = AUDIO_VERSION
    audio["description"] = (
        f"Global classifier pruned to {n_species:,} species the geo model can "
        f"predict (birds, amphibians, mammals, and insects) plus {n_sounds} "
        "non-animal sound classes.")
    audio.pop("modelFile", None)
    audio["speciesCount"] = n_species
    audio["soundClassCount"] = n_sounds
    audio["classCount"] = total
    audio["onnx"] = {
        "modelFile": names["audio"],
        "inputName": "input",
        "outputNames": dict(AUDIO_OUTPUTS),
    }
    audio["labels"] = {
        "file": names["audio_labels"],
        "delimiter": LABEL_DELIMITER,
        "hasHeader": True,
        "columns": {
            "index": "idx",
            "birdnetId": "birdnet_id",
            "scientificName": "sci_name",
            "commonName": "com_name",
            "className": "class",
        },
    }
    audio["scoreBlacklistFile"] = names["blacklist"]

    geo = cfg["geoModel"]
    geo["name"] = f"BirdNET+ Geomodel V{GEO_VERSION} Global {size} {GEO_PRECISION} {BUILD_TAG}"
    geo["version"] = GEO_VERSION
    geo["description"] = (
        f"Location-based species prediction model pruned to the {n_species:,} "
        "species shared with the audio model.")
    geo["modelFile"] = names["geo"]
    geo["labelsFile"] = names["geo_labels"]
    geo["inputName"] = GEO_INPUT
    geo["outputName"] = GEO_OUTPUT
    geo["speciesCount"] = n_species
    geo["defaultThreshold"] = GEO_CUTOFF

    cfg["taxonomy"] = {"name": f"BirdNET+ Taxonomy v{TAXONOMY_VERSION}", "version": TAXONOMY_VERSION}

    CONFIG_OUT.write_text(json.dumps(cfg, indent=2) + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------
# Verification
# ---------------------------------------------------------------------------

def unfolded_constant_casts(path: Path) -> list[str]:
    """The model's casts of an initializer that ONNX Runtime leaves in the
    graph it runs.

    The audio model stores weights as fp16 behind a constant Cast to fp32.
    That is free only if the runtime folds the cast when it creates the
    session.
    """
    import onnxruntime as ort

    graph = onnx.load(str(path)).graph
    inits = {t.name for t in graph.initializer}
    constant_casts = {n.name for n in graph.node if n.op_type == "Cast" and n.input[0] in inits}
    if not constant_casts:
        raise AssertionError(f"{path.name} has no fp16-stored weights")
    with tempfile.TemporaryDirectory() as tmp:
        so = ort.SessionOptions()
        so.log_severity_level = 3
        so.optimized_model_filepath = str(Path(tmp) / "optimized.onnx")
        ort.InferenceSession(str(path), so, providers=["CPUExecutionProvider"])
        optimized = onnx.load(so.optimized_model_filepath)
    # (On x86 ORT adds casts of its own around fp16 convolutions, which it has
    # no kernel for there; only the casts the model came with count.)
    return [n.name for n in optimized.graph.node
            if n.op_type == "Cast" and n.name in constant_casts]


def unfolded_dequantize(path: Path) -> list[str]:
    """The model's DequantizeLinear nodes that ONNX Runtime leaves in the
    graph it runs.

    The geo model stores its weights as int8 behind a DequantizeLinear. That
    is free only if the runtime folds it when it creates the session;
    otherwise every prediction dequantizes every weight again (1.4 to 5 times
    the time per prediction on a desktop CPU). ONNX Runtime leaves
    DequantizeLinear alone by default, to keep the patterns its integer
    kernels match; the app sets `session.disable_quant_qdq` on every session
    (lib/features/inference/ort_session_options.dart), and so does this check.
    """
    import onnxruntime as ort

    with tempfile.TemporaryDirectory() as tmp:
        so = ort.SessionOptions()
        so.log_severity_level = 3
        so.add_session_config_entry(ORT_FOLD_INT8_WEIGHTS, "1")
        so.optimized_model_filepath = str(Path(tmp) / "optimized.onnx")
        ort.InferenceSession(str(path), so, providers=["CPUExecutionProvider"])
        optimized = onnx.load(so.optimized_model_filepath)
    return [n.name for n in optimized.graph.node if n.op_type == "DequantizeLinear"]


def verify(audio_out: Path, geo_out: Path, kept: list[dict], species: list[dict]) -> None:
    import onnxruntime as ort

    print("\nVerifying against the source models")
    rng = np.random.default_rng(0)
    outputs = list(AUDIO_OUTPUTS.values())

    # Pruning the head changes how the Gemm kernel blocks its rows, which
    # moves the odd logit by one float32 ulp; anything larger is a bug.
    tolerance = 1e-5

    src = ort.InferenceSession(str(AUDIO_SRC), providers=["CPUExecutionProvider"])
    new = ort.InferenceSession(str(audio_out), providers=["CPUExecutionProvider"])
    old_idx = np.asarray([int(k["audio"]["ix"]) for k in kept])
    for samples in (96000, 160000, 320000):
        x = (rng.standard_normal((2, samples)) * 0.05).astype(np.float32)
        ps, es = src.run(outputs, {"input": x})
        pn, en = new.run(outputs, {"input": x})
        diff = float(np.abs(ps[:, old_idx] - pn).max())
        emb = float(np.abs(es - en).max())
        print(f"  audio {samples // 32000:>2}s: {ps.shape} -> {pn.shape}, "
              f"max|diff|={diff:.2e}, embeddings max|diff|={emb:.2e}")
        if pn.shape != (2, len(kept)) or diff > tolerance or emb > tolerance:
            raise AssertionError("audio verification failed")

    leftover = unfolded_constant_casts(audio_out)
    print(f"  {audio_out.name}: constant casts left after ORT folding: {len(leftover)}")
    if leftover:
        raise AssertionError(f"ORT did not fold constant casts: {leftover[:5]}")

    if f"'{ORT_FOLD_INT8_WEIGHTS}': '1'" not in ORT_OPTIONS_DART.read_text(encoding="utf-8"):
        raise AssertionError(f"{ORT_OPTIONS_DART.name} does not set {ORT_FOLD_INT8_WEIGHTS}")
    leftover = unfolded_dequantize(geo_out)
    print(f"  {geo_out.name}: DequantizeLinear left after ORT folding: {len(leftover)}")
    if leftover:
        raise AssertionError(f"ORT did not fold the int8 weights: {leftover[:5]}")

    def geo_session(path: Path):
        so = ort.SessionOptions()
        so.add_session_config_entry(ORT_FOLD_INT8_WEIGHTS, "1")
        return ort.InferenceSession(str(path), so, providers=["CPUExecutionProvider"])

    src, new, fp32 = geo_session(GEO_SRC), geo_session(geo_out), geo_session(GEO_FP32_SRC)

    def expected(probs: np.ndarray) -> np.ndarray:
        """Source scores -> the scores the build must have: a class gets the
        highest score of the species it covers."""
        out = probs[:, [k["geo_ix"] for k in species]].copy()
        for i, k in enumerate(species):
            for ix in k["covers"]:
                out[:, i] = np.maximum(out[:, i], probs[:, ix])
        return out

    lat = rng.uniform(-90, 90, 512)
    lon = rng.uniform(-180, 180, 512)
    week = rng.integers(1, 49, 512)
    # Random points miss small ranges, so every species the merge involves is
    # also checked where the scan found its highest score.
    merged = {ix for k in species if k["covers"] for ix in [k["geo_ix"], *k["covers"]]}
    with GEO_SCAN_SRC.open(encoding="utf-8", newline="") as f:
        best = [(float(r["latitude"]), float(r["longitude"]), float(r["week"]))
                for r in csv.DictReader(f, delimiter="\t") if int(r["index"]) in merged]
    x = np.concatenate([np.stack([lat, lon, week], axis=1),
                        np.asarray(best).reshape(-1, 3)]).astype(np.float32)
    ps = src.run([GEO_OUTPUT], {GEO_INPUT: x})[0]
    pn = new.run([GEO_OUTPUT], {GEO_INPUT: x})[0]
    diff = float(np.abs(expected(ps) - pn).max())
    raised = int((expected(ps) != ps[:, [k["geo_ix"] for k in species]]).sum())
    print(f"  geo: {ps.shape} -> {pn.shape}, max|diff|={diff:.2e} "
          f"({len(best)} points for the split species, {raised} merged scores)")
    if pn.shape != (len(x), len(species)) or diff > tolerance or (merged and not raised):
        raise AssertionError("geo verification failed")
    if not (np.isfinite(pn).all() and pn.min() >= 0.0 and pn.max() <= 1.0):
        raise AssertionError("geo scores outside [0, 1]")
    # The app runs the geo model one location at a time.
    worst = 0.0
    for i in range(64):
        single_src = src.run([GEO_OUTPUT], {GEO_INPUT: x[i:i + 1]})[0]
        single_new = new.run([GEO_OUTPUT], {GEO_INPUT: x[i:i + 1]})[0]
        worst = max(worst, float(np.abs(expected(single_src) - single_new).max()))
    print(f"  geo: batch-1, 64 locations, max|diff|={worst:.2e}")
    if worst > tolerance:
        raise AssertionError("geo batch-1 verification failed")

    # The INT8 file against the FP32 file of the same release.
    pf = expected(fp32.run([GEO_OUTPUT], {GEO_INPUT: x})[0])
    delta = np.abs(pf - pn)
    flips = int(((pf >= GEO_CUTOFF) != (pn >= GEO_CUTOFF)).sum())
    listed = int((pf >= GEO_CUTOFF).sum())
    print(f"  geo: INT8 against FP32, max|diff|={delta.max():.4f}, mean={delta.mean():.5f}, "
          f"{flips:,} of {listed:,} scores on the other side of {GEO_CUTOFF}")
    if delta.max() > INT8_TOLERANCE:
        raise AssertionError("the INT8 model is further from FP32 than its release states")


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--no-verify", action="store_true")
    args = parser.parse_args()

    print("December 2026 model build, V4.1 geo-model")
    _, by_id, by_name = load_taxonomy()
    audio = load_labels(AUDIO_LABELS_SRC)
    geo = load_geo_labels()
    scan = load_geo_scan()

    print("\nSpecies selection")
    training = load_training_seconds(audio, by_id, by_name)
    released_ids = {by_name[name]["birdnet_id"] for name in historic_label_names()
                    if name in by_name}
    splits = split_rows(audio, geo, by_id)
    keep_ids, released_audio_sha = (
        released_classes(KEEP_CLASSES_OF_TAG) if KEEP_CLASSES_OF_TAG else (None, None))
    species, sounds = select_species(audio, geo, by_id, scan, training, released_ids, splits,
                                     keep_ids)
    kept = sorted(species + sounds, key=lambda k: int(k["audio"]["ix"]))

    size = f"{round(len(species) / 1000)}K"
    audio_stem = f"BirdNET+_V{AUDIO_VERSION}_Global_{size}_FP16_{BUILD_TAG}"
    geo_stem = f"BirdNET+_Geomodel_V{GEO_VERSION}_Global_{size}_{GEO_PRECISION}_{BUILD_TAG}"
    names = {
        # Released as they are.
        "audio": f"{audio_stem}.onnx",
        "geo": f"{geo_stem}.onnx",
        "release_labels": f"BirdNET+_V{AUDIO_VERSION}_Global_{size}_Labels.csv",
        # Read by the app only.
        "audio_labels": f"{audio_stem}_Labels.csv",
        "blacklist": f"{audio_stem}_ScoreBlacklist.json",
        "geo_labels": f"{geo_stem}_Labels.txt",
    }

    old_cfg = json.loads(subprocess.run(
        ["git", "-C", str(REPO), "show", "HEAD:assets/models/model_config.json"],
        check=True, capture_output=True).stdout.decode("utf-8"))
    if CONFIG_OUT.exists():
        current = json.loads(CONFIG_OUT.read_text(encoding="utf-8"))
        if current["audioModel"]["onnx"]["modelFile"] != names["audio"]:
            old_cfg = current
    # Every other model file in the assets folder, so a rerun after a failed
    # build still removes what this build replaces.
    superseded = {
        old_cfg["audioModel"]["onnx"]["modelFile"],
        old_cfg["audioModel"]["labels"]["file"],
        old_cfg["audioModel"]["scoreBlacklistFile"],
        old_cfg["geoModel"]["modelFile"],
        old_cfg["geoModel"]["labelsFile"],
    } | {p.name for p in ASSETS.glob("BirdNET+_*")}
    superseded -= set(names.values())

    print("\nScore blacklist")
    carry_blacklist(old_cfg, kept, by_name, ASSETS / names["blacklist"])

    print("\nModels")
    audio_indices = np.asarray([int(k["audio"]["ix"]) for k in kept], dtype=np.int64)
    build_audio_model(ASSETS / names["audio"], audio_indices, len(audio))
    build_geo_model(ASSETS / names["geo"], species, len(geo))
    check_model_file_names(names)
    if released_audio_sha:
        digest = hashlib.sha256((ASSETS / names["audio"]).read_bytes()).hexdigest()
        if digest != released_audio_sha:
            raise AssertionError(f"the audio model is not the one of {KEEP_CLASSES_OF_TAG}")
        print(f"    {names['audio']}: byte for byte the model of {KEEP_CLASSES_OF_TAG}")

    print("\nLabels, sidecar files, config")
    write_audio_labels(ASSETS / names["audio_labels"], kept)
    write_geo_labels(ASSETS / names["geo_labels"], species)
    write_legacy_species(kept, by_name)
    write_released_names(kept)
    write_sound_class_names(sounds)
    write_config(old_cfg, names, len(species), len(sounds))

    if not args.no_verify:
        verify(ASSETS / names["audio"], ASSETS / names["geo"], kept, species)

    print("\nRemoving superseded assets")
    for name in sorted(superseded):
        path = ASSETS / name
        if path.exists():
            path.unlink()
            print(f"  removed {name}")

    print("\nStandalone release")
    write_release(names, kept, species, size)

    print(f"\nDone: {len(species):,} species + {len(sounds)} sound classes.")
    print("Next: python tools/build_species_bundle.py")


if __name__ == "__main__":
    main()
