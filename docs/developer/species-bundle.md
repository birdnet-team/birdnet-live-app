# Species Bundle

Use this workflow to reproduce the bundled species images and metadata that ship
with the app.

This tooling is separate from the ONNX model pipeline (see
[Updating the Models](model-update.md)). Final model files come from GitHub
LFS; the model-side inputs used here are the audio labels CSV in
`assets/models/` and two small files the model build writes into `tools/`.

## What This Builds

Running the bundle rebuild does three things:

1. Downloads or reuses cached species images.
2. Rebuilds `assets/species_images/` as 480x320 WebP assets.
3. Refreshes `assets/species_data/` and `assets/models/taxonomy.csv` from the
   taxonomy export.

The image output keeps the taxonomy API's 320 px height and re-encodes the
files at WebP quality 70 to keep the bundle size under control.

## Which Entries Are Bundled

The bundle has one entry per:

- **class of the audio model**: every row of the labels CSV, species and
  non-animal sound classes alike, joined to the taxonomy by BirdNET ID;
- **legacy species**: every species in `tools/legacy_species.csv`, which lists
  what earlier releases could detect and the current model cannot. They get a
  full row, an image, and descriptions so that Sessions recorded with an older
  model keep their names, translations, and pictures.

`taxonomy.csv` carries three columns for this on top of the names, IDs, and
links:

| Column | Meaning |
| ------ | ------- |
| `scientific_name_aliases` | `\|`-separated older scientific names that resolve to this row (the taxonomy's synonyms). A name that is itself a row is never an alias. |
| `in_model` | `1` for classes of the current audio model, `0` for legacy species. |
| `record_type` | `species` or `sound_class`. |

`tools/sound_class_names.json` holds the model's own names of its sound
classes in every language of the labels file. Sound class rows take their
names from there, because the taxonomy has gaps for them and names four of
them differently; where the scientific name differs, the taxonomy name becomes
an alias of the row. The taxonomy describes sound classes in English only, so
`tools/sound_class_descriptions.json` carries their descriptions in the other
description languages. It is maintained by hand: add a language there when it
is added to `DESCRIPTION_LOCALES`.

`tools/retired_species.json` holds the taxonomy records of species no export
carries any more, and `tools/retired_species_images/` their pictures at the
bundle's output size. They are bundled as legacy rows. Both are maintained by
hand; see [Updating the Models](model-update.md#what-an-update-must-not-break).

The build stops if a label's BirdNET ID is missing from the taxonomy export or
resolves to a different scientific name. That is what happens when the export
is from a taxonomy version whose IDs do not match the model's labels.

## Prerequisites

- Python 3.11+ available on your path.
- The audio model labels CSV referenced by `assets/models/model_config.json` (the build script reads `audioModel.labels` for the file name, delimiter, and column names).
- Python dependencies installed:

```bash
pip install -r tools/requirements-species-bundle.txt
```

## Access The Taxonomy JSON

The taxonomy export is published by the BirdNET+ Taxonomy service.

- Releases: `https://github.com/birdnet-team/birdnet-taxonomy/releases`
- Browser and API docs: `https://birdnet.tu-chemnitz.de/taxonomy/docs`

Fetch the version the shipped models were built with:

```bash
python tools/download_taxonomy_json.py
```

That script downloads the tagged release, checks its SHA-256, and saves
`tools/data/BirdNET+_Taxonomy_v<version>.json`. The version and the checksums
are constants at the top of the script. Do not use the export of the taxonomy
API for a build: it always has the newest version, and a new version can
change names or column codes (v0.6 renamed `zh-CN` to `zh_CN`).

## Rebuild The Bundle

After the taxonomy JSON is present locally, run:

```bash
python tools/build_species_bundle.py
```

Default behavior:

- Taxonomy JSON: the pinned version in `tools/data/`. The build stops if the
  file is missing or if `model_config.json` names another version; it never
  falls back to a different file
- Image cache: `tools/.cache/species_images/`
- Image output: 480x320 WebP at quality 70
- Description locales: `en`, `de`, `fr`, `es`, `cs`, `pt`, `it`, `nl`, `pl`,
  `ru`, `zh`, `ko` (kept in sync with
  `SpeciesDescriptionService.availableLocales`)

You can override the inputs or encoding settings if needed:

```bash
python tools/build_species_bundle.py --taxonomy-json path/to/custom.json --quality 65
```

The build also stops when a species-name language has almost no names, which
means the taxonomy uses another code for it. `NAME_LOCALE_ALIASES` in the
script maps such codes to the column names the app reads.

A failed image download fails the build, so a release never silently ships
placeholders. Re-run to retry (finished downloads are cached), or pass
`--allow-missing-images` to accept the placeholder for the failed ones.

### Photos and their credits

The photographer and license of each photo come from the pinned taxonomy, but
the image service has no versions: it always sends the photos of its newest
one. The build therefore accepts only the photos whose SHA-256 is in
`tools/species_image_hashes.json` and stops when the service sends another one,
because it could ship under the wrong credit. This also happens on the release
workflow.

First renew the digests:

```bash
python tools/pin_species_images.py
```

The script stops unless the server's own export is byte for byte the pinned
taxonomy, before and after the downloads, so the photos it records are the ones
the credits belong to. That is enough when the server only cropped a photo
anew. When the server has moved to a newer taxonomy, either

- update the taxonomy ([Updating the Models](model-update.md)), or
- build on a machine whose `tools/.cache/species_images/` still has the photos;
  the build uses a cached photo when its digest matches, or
- pass `--allow-missing-images`: the changed photos are replaced by the
  placeholder, without a credit.

Renew the digests also after a taxonomy update and when species are added.
Never edit the digests by hand to make a build pass.

## Outputs

The script rewrites these generated assets:

- `assets/species_images/*.webp`, named by BirdNET ID
- `assets/species_data/descriptions_*.json.gz` — one gzip JSON map per locale, keyed by the `scientific_name` of the `taxonomy.csv` row, inflated and parsed in a `compute()` isolate by `SpeciesDescriptionService` the first time a locale is requested
- `assets/models/taxonomy.csv`

`assets/species_images/dummy.webp` is hand-made and preserved across rebuilds.

The cache in `tools/.cache/species_images/` is local-only and safe to delete.
It is not committed. Cache entries are keyed by the species and the source of
its picture, so a species whose picture changed in the taxonomy is downloaded
again instead of reusing the old file.

## Notes

- `taxonomy.csv` is tracked in git. The images and descriptions are not; the
  release workflow runs this script to produce them.
- This workflow does not build ONNX models. Use the model pipeline and GitHub
  LFS for final model assets.
