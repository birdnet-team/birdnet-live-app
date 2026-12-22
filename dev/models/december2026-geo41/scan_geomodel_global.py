#!/usr/bin/env python3
"""
Scan a BirdNET geomodel on a 1-degree global grid.

The script runs every integer latitude/longitude point for all 48 BirdNET
geomodel weeks, then writes the species that ever reach the configured cutoff.
It uses batched ONNX inference and records the max score plus the grid
coordinate/week where that max occurred.

The build (`build_december2026_geo41.py`) keeps a species only if the geo model
predicts it at or above the build's cutoff somewhere in this scan. The scan
itself writes every species (cutoff 0), so the build and the calibration can
read each species' global maximum.

The V4 geo model resolves ranges much smaller than one degree: an island or
mountain endemic can score 0.98 at one point and 0.0001 at the four integer
coordinates around it. The scan therefore continues for the species that stay
below `--refine-below` on the 1-degree grid, with a copy of the model pruned
to those species (which makes it fast):

  2. every quarter degree worldwide, every fourth week;
  3. for those still below, every 0.05 degrees within half a degree of the
     species' best point so far, every fourth week and the best week, and
     then all 48 weeks at the best point.

The `stage` column of the output says which stage found the maximum.

Run from the repo root (about an hour on a desktop CPU). The script leaves a
checkpoint next to the output after the 1-degree stage and after the
quarter-degree stage; `--resume` continues from them:

    python dev/models/december2026-geo41/scan_geomodel_global.py

Default inputs are the V4.1 geomodel release files in `geomodel-v4.1/`.
"""

from __future__ import annotations

import argparse
import csv
from pathlib import Path
from time import perf_counter

import numpy as np
import onnx
import onnxruntime as ort
from onnx import numpy_helper


# The geo-model inputs of the current build: the files of the V4.1 release
# (https://github.com/birdnet-team/geomodel/releases/tag/v4.1).
INPUTS = Path(__file__).resolve().parent / "geomodel-v4.1"
DEFAULT_MODEL = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_INT8.onnx"
DEFAULT_LABELS = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_Labels.txt"
DEFAULT_OUT = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_INT8_global_max.tsv"
DEFAULT_SPECIES_OUT = INPUTS / "BirdNET+_Geomodel_V4.1_Global_17K_INT8_global_max_species.txt"

csv.field_size_limit(10**9)


def load_geo_labels(path: Path) -> list[dict[str, str]]:
    """Read the geo-model labels file: one line per output, tab-separated
    BirdNET ID, scientific name, common name.

    `id` in the output is the BirdNET ID, which the build joins on.
    """
    labels = []
    with path.open(encoding="utf-8-sig", newline="") as f:
        for ix, line in enumerate(f.read().splitlines()):
            parts = line.split("	")
            if len(parts) != 3 or not parts[0].startswith("BN") or not parts[1]:
                raise ValueError(f"unexpected geo label line {ix + 1}: {line!r}")
            labels.append({
                "index": str(ix),
                "id": parts[0],
                "scientific_name": parts[1],
                "common_name": parts[2] or parts[1],
            })
    if len({l["id"] for l in labels}) != len(labels):
        raise ValueError("duplicate BirdNET IDs in the geo labels")
    return labels


def iter_grid_batches(
    *,
    batch_size: int,
    lat_start: int,
    lat_stop: int,
    lon_start: int,
    lon_stop: int,
):
    batch: list[tuple[float, float, float]] = []
    for week in range(1, 49):
        for lat in range(lat_start, lat_stop + 1):
            for lon in range(lon_start, lon_stop + 1):
                batch.append((float(lat), float(lon), float(week)))
                if len(batch) == batch_size:
                    yield np.asarray(batch, dtype=np.float32)
                    batch.clear()
    if batch:
        yield np.asarray(batch, dtype=np.float32)


def pruned_session(model_path: Path, rows: np.ndarray, count: int) -> ort.InferenceSession:
    """A session of the model with only the output rows in `rows`."""
    model = onnx.load(str(model_path))
    for init in model.graph.initializer:
        if init.dims and init.dims[0] == count:
            arr = numpy_helper.to_array(init)
            init.CopyFrom(numpy_helper.from_array(np.take(arr, rows, axis=0), name=init.name))
    for vi in list(model.graph.output) + list(model.graph.value_info):
        for dim in vi.type.tensor_type.shape.dim:
            if dim.dim_value == count:
                dim.dim_value = len(rows)
    so = ort.SessionOptions()
    so.add_session_config_entry("session.disable_quant_qdq", "1")
    return ort.InferenceSession(model.SerializeToString(), so, providers=["CPUExecutionProvider"])


def refine(
    *,
    model_path: Path,
    count: int,
    max_scores: np.ndarray,
    max_lat: np.ndarray,
    max_lon: np.ndarray,
    max_week: np.ndarray,
    stage: np.ndarray,
    below: float,
    batch_size: int,
    checkpoint: Path,
    resume: bool,
) -> None:
    """Stages 2 and 3: look between the grid points for the species that
    stayed below `below`. Updates the arrays in place."""

    def run(session, rows, points, stage_number):
        name_in = session.get_inputs()[0].name
        name_out = session.get_outputs()[0].name
        for start in range(0, len(points), batch_size):
            inputs = points[start:start + batch_size]
            probs = session.run([name_out], {name_in: inputs})[0]
            best = probs.max(axis=0)
            better = best > max_scores[rows]
            if better.any():
                where = probs[:, better].argmax(axis=0)
                target = rows[better]
                max_scores[target] = best[better]
                max_lat[target] = inputs[where, 0]
                max_lon[target] = inputs[where, 1]
                max_week[target] = inputs[where, 2].astype(np.int16)
                stage[target] = stage_number

    # Stage 2: quarter degree, every fourth week.
    rows = np.flatnonzero(max_scores < below)
    print(f"refine       : {len(rows):,} species below {below} on the 1-degree grid", flush=True)
    if len(rows) == 0:
        return
    if resume and checkpoint.exists():
        saved = np.load(checkpoint)
        if not np.array_equal(saved["rows"], rows):
            raise ValueError(f"{checkpoint.name} belongs to another 1-degree scan; delete it")
        max_scores[rows], max_lat[rows] = saved["scores"], saved["lat"]
        max_lon[rows], max_week[rows], stage[rows] = saved["lon"], saved["week"], saved["stage"]
        print(f"refine       : quarter-degree stage read from {checkpoint.name}", flush=True)
    else:
        session = pruned_session(model_path, rows, count)
        lats = np.arange(-90.0, 90.0 + 1e-9, 0.25, dtype=np.float32)
        lons = np.arange(-180.0, 180.0, 0.25, dtype=np.float32)
        grid = np.stack(np.meshgrid(lats, lons, indexing="ij"), axis=-1).reshape(-1, 2)
        start = perf_counter()
        for week in range(2, 49, 4):
            points = np.concatenate(
                [grid, np.full((len(grid), 1), week, dtype=np.float32)], axis=1)
            run(session, rows, points, 2)
            print(f"refine       : quarter degree, week {week}, {perf_counter() - start:.0f}s",
                  flush=True)
        np.savez(checkpoint, rows=rows, scores=max_scores[rows], lat=max_lat[rows],
                 lon=max_lon[rows], week=max_week[rows], stage=stage[rows])
    print(f"refine       : quarter-degree stage done, "
          f"{int((max_scores[rows] < below).sum()):,} still below", flush=True)

    # Stage 3: 0.05 degrees around each remaining species' best point, then
    # every week at the best point.
    rows = rows[max_scores[rows] < below]
    if len(rows) == 0:
        return
    session = pruned_session(model_path, rows, count)
    name_in = session.get_inputs()[0].name
    name_out = session.get_outputs()[0].name
    start = perf_counter()
    offsets = np.arange(-0.5, 0.5 + 1e-9, 0.05, dtype=np.float32)
    for column, row in enumerate(rows):
        def best_of(points: np.ndarray) -> None:
            probs = session.run([name_out], {name_in: points})[0][:, column]
            where = int(probs.argmax())
            if probs[where] > max_scores[row]:
                max_scores[row] = probs[where]
                max_lat[row], max_lon[row] = points[where, 0], points[where, 1]
                max_week[row] = int(points[where, 2])
                stage[row] = 3

        lat = np.clip(max_lat[row] + offsets, -90.0, 90.0)
        lon = (max_lon[row] + offsets + 180.0) % 360.0 - 180.0
        local = np.stack(np.meshgrid(lat, lon, indexing="ij"), axis=-1).reshape(-1, 2)
        weeks = sorted(set(range(2, 49, 4)) | {int(max_week[row])})
        best_of(np.concatenate([
            np.concatenate([local, np.full((len(local), 1), week, dtype=np.float32)], axis=1)
            for week in weeks]).astype(np.float32))
        best_of(np.asarray([[max_lat[row], max_lon[row], week] for week in range(1, 49)],
                           dtype=np.float32))
    print(f"refine       : local stage, {perf_counter() - start:.0f}s, "
          f"{int((max_scores[rows] < below).sum()):,} still below", flush=True)


def scan(
    *,
    model_path: Path,
    labels_path: Path,
    out_path: Path,
    species_out_path: Path,
    cutoff: float,
    batch_size: int,
    lat_start: int,
    lat_stop: int,
    lon_start: int,
    lon_stop: int,
    refine_below: float,
    resume: bool,
) -> None:
    labels = load_geo_labels(labels_path)

    options = ort.SessionOptions()
    options.add_session_config_entry("session.disable_quant_qdq", "1")
    session = ort.InferenceSession(str(model_path), options, providers=["CPUExecutionProvider"])
    input_name = session.get_inputs()[0].name
    output_name = session.get_outputs()[0].name
    output_count = session.get_outputs()[0].shape[-1]

    if output_count != len(labels):
        raise ValueError(
            f"label count mismatch: model output has {output_count}, "
            f"labels file has {len(labels)}"
        )

    max_scores = np.full(len(labels), -np.inf, dtype=np.float32)
    max_lat = np.zeros(len(labels), dtype=np.float32)
    max_lon = np.zeros(len(labels), dtype=np.float32)
    max_week = np.zeros(len(labels), dtype=np.int16)

    location_count = (lat_stop - lat_start + 1) * (lon_stop - lon_start + 1)
    total_rows = location_count * 48
    print(f"model        : {model_path}")
    print(f"labels       : {labels_path}")
    print(f"species      : {len(labels):,}")
    print(f"grid points  : {location_count:,} locations x 48 weeks = {total_rows:,} rows")
    print(f"batch size   : {batch_size:,}")
    print(f"cutoff       : {cutoff:.4f}")

    start = perf_counter()
    processed = 0
    next_report = 0.05

    stage = np.ones(len(labels), dtype=np.int16)
    one_degree = out_path.with_suffix(".one_degree.npz")
    if resume and one_degree.exists():
        # Reuse the 1-degree stage of an earlier run of this script.
        saved = np.load(one_degree)
        if list(saved["ids"]) != [l["id"] for l in labels]:
            raise ValueError(f"{one_degree.name} is not a scan of {labels_path.name}")
        max_scores[:], max_lat[:] = saved["scores"], saved["lat"]
        max_lon[:], max_week[:] = saved["lon"], saved["week"]
        print(f"1-degree stage read from {one_degree.name}")
        coarse = ()
    else:
        coarse = iter_grid_batches(
            batch_size=batch_size,
            lat_start=lat_start,
            lat_stop=lat_stop,
            lon_start=lon_start,
            lon_stop=lon_stop,
        )

    for inputs in coarse:
        probs = session.run([output_name], {input_name: inputs})[0]
        probs = np.asarray(probs, dtype=np.float32)

        batch_max = probs.max(axis=0)
        changed = batch_max > max_scores
        if np.any(changed):
            changed_indices = np.flatnonzero(changed)
            row_indices = probs[:, changed_indices].argmax(axis=0)
            max_scores[changed_indices] = batch_max[changed_indices]
            max_lat[changed_indices] = inputs[row_indices, 0]
            max_lon[changed_indices] = inputs[row_indices, 1]
            max_week[changed_indices] = inputs[row_indices, 2].astype(np.int16)

        processed += len(inputs)
        fraction = processed / total_rows
        if fraction >= next_report or processed == total_rows:
            elapsed = perf_counter() - start
            rate = processed / elapsed if elapsed else 0.0
            print(
                f"progress     : {processed:,}/{total_rows:,} "
                f"({fraction:.0%}), {rate:,.0f} rows/s"
            )
            next_report += 0.05

    if not (resume and one_degree.exists()):
        np.savez(one_degree, ids=np.asarray([l["id"] for l in labels]), scores=max_scores,
                 lat=max_lat, lon=max_lon, week=max_week)

    if refine_below > 0:
        refine(
            model_path=model_path,
            count=len(labels),
            max_scores=max_scores,
            max_lat=max_lat,
            max_lon=max_lon,
            max_week=max_week,
            stage=stage,
            below=refine_below,
            batch_size=batch_size * 8,
            checkpoint=out_path.with_suffix(".quarter_degree.npz"),
            resume=resume,
        )

    keep_indices = np.flatnonzero(max_scores >= cutoff)
    keep_indices = keep_indices[np.argsort(max_scores[keep_indices])[::-1]]

    with out_path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f, delimiter="\t", lineterminator="\n")
        writer.writerow(
            [
                "index",
                "id",
                "scientific_name",
                "common_name",
                "max_score",
                "latitude",
                "longitude",
                "week",
                "stage",
            ]
        )
        for i in keep_indices:
            label = labels[int(i)]
            writer.writerow(
                [
                    label["index"],
                    label["id"],
                    label["scientific_name"],
                    label["common_name"],
                    f"{float(max_scores[i]):.8f}",
                    f"{float(max_lat[i]):.2f}",
                    f"{float(max_lon[i]):.2f}",
                    int(max_week[i]),
                    int(stage[i]),
                ]
            )

    with species_out_path.open("w", encoding="utf-8", newline="") as f:
        for i in keep_indices:
            label = labels[int(i)]
            f.write(
                f"{label['id']}\t{label['scientific_name']}\t"
                f"{label['common_name']}\n"
            )

    elapsed = perf_counter() - start
    print(f"retained     : {len(keep_indices):,}/{len(labels):,}")
    print(f"written      : {out_path}")
    print(f"species list : {species_out_path}")
    print(f"elapsed      : {elapsed:.1f}s")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", type=Path, default=DEFAULT_MODEL)
    parser.add_argument("--labels", type=Path, default=DEFAULT_LABELS)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument("--species-out", type=Path, default=DEFAULT_SPECIES_OUT)
    parser.add_argument("--cutoff", type=float, default=0.0)
    parser.add_argument("--batch-size", type=int, default=2048)
    parser.add_argument("--lat-start", type=int, default=-90)
    parser.add_argument("--lat-stop", type=int, default=90)
    parser.add_argument("--lon-start", type=int, default=-180)
    parser.add_argument("--lon-stop", type=int, default=180)
    parser.add_argument("--refine-below", type=float, default=0.03,
                        help="look between the grid points for species whose "
                             "1-degree maximum is below this score (0 = off)")
    parser.add_argument("--resume", action="store_true",
                        help="continue from the checkpoints of an earlier run")
    args = parser.parse_args()

    scan(
        model_path=args.model,
        labels_path=args.labels,
        out_path=args.out,
        species_out_path=args.species_out,
        cutoff=args.cutoff,
        batch_size=args.batch_size,
        lat_start=args.lat_start,
        lat_stop=args.lat_stop,
        lon_start=args.lon_start,
        lon_stop=args.lon_stop,
        refine_below=args.refine_below,
        resume=args.resume,
    )


if __name__ == "__main__":
    main()
