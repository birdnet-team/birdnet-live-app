# Updating the Models

How to replace the audio classifier, the geo-model, and the taxonomy, and what
the app guarantees to users across such an update. The steps below were used
for the November 2026 update (BirdNET+ V3.0 audio model, the V3.0.5
geo-model, taxonomy v0.5-Nov2026); the scripts are in
`dev/models/november2026/` and the model inputs in its `fp16-fix/` folder.
The resulting files carry the tag `BNL` (BirdNET
Live build) and are also published as a
[standalone release](#standalone-release).

The December 2026 update replaced the geo-model (V4.0, the INT8 ONNX file)
and selected the species again from the same audio export, because the new
geo-model knows more of them; its scripts are in `dev/models/december2026/`
and read the audio model from the November folder. See
[The V4.0 geo-model](#the-v40-geo-model) for what is specific to it.
Both shipped in 1.4.0.

A second December 2026 update brought the V4.1 geo-model and taxonomy
v0.6-Dec2026. The audio model and the species set are those of 1.4.0. Its
scripts are in `dev/models/december2026-geo41/`; see
[The V4.1 geo-model](#the-v41-geo-model).

## What an update must not break

Sessions store the scientific and English common name each species had when
it was detected. They store no label index and no BirdNET ID, and an update
never rewrites them. Everything else is resolved when a Session is shown or
exported, so the taxonomy the app ships has to cover every name a release has
ever stored:

| Case | What the app does | Where |
| ---- | ----------------- | ----- |
| Species still in the model, same name | Resolves directly. | `TaxonomyService.lookup` |
| Species renamed by the taxonomy (genus split, spelling, lump) | The old name is an alias of the current row, so the detection shows the current name, picture, translation, and links. | `scientific_name_aliases` column of `taxonomy.csv` |
| Species the new model no longer detects | The row stays in `taxonomy.csv` with `in_model = 0`. It resolves for existing Sessions but is not counted and not offered in species pickers. | `tools/legacy_species.csv` |
| Species the taxonomy has dropped altogether | The last record an export had for it, and its picture, are kept in the repository and bundled as a legacy row. | `tools/retired_species.json`, `tools/retired_species_images/` |
| Name the taxonomy does not know at all | The detection keeps the names stored with it and the placeholder picture. Nothing is hidden or dropped. | every `lookup` call site falls back to the stored names |

Species are compared across Sessions by
`TaxonomyService.canonicalScientificName`, not by the stored string. That
keeps one species from splitting in two in the Session Library's species view,
the Explore "detected" badges, Survey watchlists, and the lifetime species
history behind "first ever" alerts.

`test/shared/services/taxonomy_continuity_test.dart` enforces this. It reads
`test/fixtures/released_species_names.txt`, the scientific names of every
label file in a tagged release, and fails if one of them stops resolving.
There are no exceptions. When a taxonomy version drops a name without leaving
an alias (the Island Thrush, *Turdus poliocephalus*, was split and its
umbrella name retired in v0.5), copy the species' record from the last export
that had it into `tools/retired_species.json` and its bundled picture into
`tools/retired_species_images/<birdnet_id>.webp`; the image service no longer
serves it. The bundle build stops if a retired species reappears in the
taxonomy, so the stand-in cannot shadow a real record.

Known limits of resolving at display time:

- **Splits.** When the taxonomy narrows a species without renaming it, an
  older detection shows the narrower English name. *Cistothorus palustris*
  was "Marsh Wren" and is now "Eastern Marsh Wren", which is wrong for a
  Session from the western United States. The stored name is untouched and
  exports still carry the scientific name; only the displayed common name
  changes. Review the list of such species when a taxonomy update splits
  widely recorded ones. The location filters are not affected: see
  [Split species](#the-v41-geo-model) below.
- **Counts inside one Session.** `LiveSession.uniqueSpeciesCount` counts
  stored names. A Survey that was paused before an update and resumed after
  it can count a renamed species twice, and sound classes a user opted into
  are included in the count.
- **Species pickers** offer only species the current model detects. A legacy
  species still resolves wherever it is already stored, but cannot be newly
  added by hand.

BirdNET IDs are stable between the audio model's labels and the taxonomy from
v0.5 on. They were renumbered between earlier taxonomy versions, which is why
the app never stores them: exports resolve the ID from the scientific name at
export time, so Sessions of any age get the ID of the current taxonomy.

## Species selection

The build script decides which classes ship:

1. Audio classes and geo-model classes both join the taxonomy by
   `birdnet_id`. (Geo-model labels up to V3.0.4 had no BirdNET ID and were
   resolved by scientific name and alias. That gave the Eastern Barn Owl,
   *Tyto javanica*, the range of the Sulawesi Masked Owl. The V3.0.5
   geo-model had no class for it; V4.0 has one, and it is back in the app.)
2. A species is kept when the geo-model predicts it at 0.03 or more
   somewhere in a global scan (every integer latitude and longitude, all 48
   weeks, refined between the grid points for species with small ranges;
   `scan_geomodel_global.py`). A species the geo-model can never place
   anywhere would be filtered out for every user anyway.
3. Non-animal sound classes (taxonomy `record_type` = `sound_class`) have no
   range. They stay in the audio model only, the location filters leave them
   alone, and the app reports them only when the user turns on
   **Non-animal sounds**.
4. *Homo sapiens* ("Human") is kept like any other species the geo-model
   knows. Its purpose is to flag recordings that contain human voices. The
   app currently treats it as an ordinary mammal; the geo-model gives it a
   score of 0.30 to 0.58 everywhere, so it is on every location's list.
5. Every kept species must be in one of the four classes the app has an
   ignore toggle for (Aves, Mammalia, Amphibia, Insecta), because the app
   treats any other class as a sound class. The build leaves out and lists
   the species of other classes that both models know (in December 2026: 35
   fish, 14 reptiles, and a spider). They can ship once the app has a toggle
   for them.
6. A species no tagged release has shipped is kept only if the audio model
   was trained on more than 30 minutes of it (`MIN_TRAINING_SECONDS`; the
   seconds per species come from a spreadsheet of the model team that the
   build matches to the classes by name, eBird code, and iNaturalist ID).
   The reason is size: every species adds a picture and descriptions, about
   16 KB, to the App Bundle's base module, which Google Play limits to
   200 MB, and without the threshold the base module is 217 MB. Species a
   release has shipped are kept whatever their training data. They stay in
   the bundle as legacy rows anyway, so dropping them would save nothing and
   take a species away from users. Once the species images are delivered
   outside the base module, lower the threshold to what model quality asks
   for.

An update that changes the geo-model only keeps the class set of the last
release (`KEEP_CLASSES_OF_TAG` in the build script). Rules 2 and 6 then only
report what they would change. The audio model comes out byte for byte the
released file, which the build checks, so it keeps its name and version and
devices do not extract it again. Set the constant to `None` when the audio
model changes.

The audio labels use the taxonomy's canonical names. Sound classes are the
exception: they carry the model's own label (`Aircraft` where taxonomy v0.5
said `Airplane`) and its translations, recorded in
`tools/sound_class_names.json`, because the taxonomy's names for them are
incomplete.

November 2026 result: 10,048 species (8,984 birds, 422 amphibians, 329
insects, 313 mammals including Human) plus 16 sound classes. Of the 9,789 species in the
previous release, 9,551 are kept (64 of them under a new scientific name) and
238 are not: 160 have no class in the new audio model, 77 fail the geo-model
rule (19 of them have no geo-model class), and one is not in the taxonomy.
308 species are carried as legacy rows: 307 from `tools/legacy_species.csv`
and the one the taxonomy dropped from `tools/retired_species.json`. This
build was not released.

December 2026 result, with the V4.0 geo-model: 10,223 species (9,106 birds,
410 amphibians, 407 insects, 300 mammals including Human) plus 16 sound
classes. Of the 11,709 animal classes of the audio export, 1,486 are left
out: 1,269 for the training data threshold, 113 never reach 0.03 (94 of them
insects), 54 have no geo-model class, and 50 are in a class without a toggle.
Without the threshold the set would be 11,492 species. Of the 9,789 species
in the previous release, 9,628 are kept (65 of them under a new scientific
name) and 161 are
not: 160 have no class in the new audio model and one is not in the
taxonomy; none fails the geo-model rule any more. 595 species are new.
2,663 species of tagged releases are kept although they have 30 minutes of
training audio or less. 167
species are carried as legacy rows: 166 from `tools/legacy_species.csv` and
the one from `tools/retired_species.json`. Compared with the unreleased
November build, 524 species are added and 349 are dropped.

With the V4.1 geo-model and taxonomy v0.6, the same classes and the same legacy
rows. The rules alone would have dropped two released species whose highest
score fell just below 0.03 (Sira Barbet, *Capito fitzpatricki*, 0.024, and the
cricket *Loxoblemmus parabolicus*, 0.018) and added three that now just reach
it (*Allobates marchesianus*, *Allonemobius tinnulus*, *Gryllus rubens*). The
two stay in the app, but with a location filter on they are not reported
anywhere.

## The V4.0 geo-model

The V4.0 geo-model scores how often a species is encountered at a place and
week, not whether it was ever recorded there: 0.03 is a bird reported on
about 0.1% of eBird checklists, 0.1 one on 0.3%. Land birds top out near
0.98; a few marine mammals reach 0.995.
Three things follow for the build.

**The scan needs more than integer coordinates.** The model resolves ranges
much smaller than one degree: the Palila scores 0.97 on Mauna Kea and 0.0003
at the nearest integer coordinates. `scan_geomodel_global.py` therefore
continues for every species that stays below 0.03 on the 1-degree grid: every
quarter degree worldwide on every fourth week, then every 0.05 degrees around
the species' best point. Of the 11,492 species the geo-model can place, 123
were found only by these two stages (38 of those the app ships).

**The pruning covers more than the head.** The build removes the rows of
every stored tensor with one row per class: the head's weight, bias, and
quantization scale and zero point, and the score curve's offset, floor, and
cap. It finds them by shape and stops if the class count appears anywhere
else in the graph.

**The INT8 file needs a session option.** It stores its weights as int8
behind `DequantizeLinear` nodes and computes in float32; activations are not
quantized. ONNX Runtime folds those nodes only when the session sets
`session.disable_quant_qdq`, which the app does for every session
(`ort_session_options.dart`). Without it each prediction dequantizes all
weights again and takes 1.4 to 5 times as long on a desktop CPU, depending
on the thread settings. On the app's species the INT8 file
is within 0.09 of the FP32 file of the same release (0.0001 on average), and
about 1% of the scores near the default threshold fall on the other side of
it.

## The V4.1 geo-model

Same graph, labels, and score meaning as V4.0, with new weights. What it needs
beyond the points above:

**Split species.** Some audio classes cover more than the species they are
named after, because the taxonomy split the species after the audio model was
trained. The geo-model scores each part separately, so a location filter using
only the score of the named species hides the class wherever only a split-off
species lives: *Cistothorus palustris* (now "Eastern Marsh Wren") scored
0.0003 in Utah, where Marsh Wrens are common. `SPLIT_SPECIES` in the build
script lists these classes with the species they also cover, and the build adds
a step to the end of the geo-model that gives the class the highest of their
scores (`Gather` and `ReduceMax`). The app needs no code for this. The list
follows [BirdNET-Analyzer #1141](https://github.com/birdnet-team/BirdNET-Analyzer/pull/1141)
plus two more (*Bubo nigrescens*, *Ptilorrhoa nigricrissus*); 26 split-off
species are merged into 17 shipped classes. A split-off species with an audio
class of its own must not be on the list. Check the list against every new
audio model (its labels may separate the species) and every new taxonomy
version (new splits).

**Compared with V4.0.** At 28 places in four seasons the scores of listed
species correlate at 0.97 (median), the lists are 2% shorter (median), and the
abundant-tier floor moves by 0.03 or less at nine in ten of them, so the tier
and filter constants were kept. Most species that leave a list were just above
0.03 or do not occur there (Eurasian Magpie in Seoul, European Greenfinch in
Hawaii). The largest local drop is inside Lima, where 44 mostly coastal species
fall from 0.3 or more to below 0.03. That is a correction: V4.0 spread them
about 10 km inland. GBIF has almost no records of them in the city, and at the
coast and the Pantanos de Villa wetland V4.1 keeps the species that are
recorded there regularly. Check a suspicious drop the same way, at the places
where the species is actually observed, before calling it a gap.

## What the export must bring

The build only prunes the two heads. It relies on the export for the
properties the #76 inference-speed work asked for, described in the
[Model Export Checklist](model-export-checklist.md), and stops if one is
missing:

- The spectrogram is a `MatMul`-based DFT, not an `STFT` node.
- Activations run in fp32 and only convolutions run in fp16, each behind a
  cast.
- The GeM pooling before the head is the fp16-safe form (no `Pow`).

Weights that fp32 operators read are stored as fp16 behind a constant `Cast`,
which ONNX Runtime folds when it creates the session; the build checks that no
such cast survives folding, for both models.

On desktop x86-64 the audio model matches an all-fp32 build of the same
weights to 4e-6 on real and synthetic input. The first November 2026 export
was all-fp16, including constants such as the log-mel floor, and differs from
this one by up to 0.03 on individual scores.

## Procedure

Run everything from the repository root with the Python environment active
(`onnx`, `numpy`, `onnxruntime`, `librosa`, `Pillow`).

1. Put the new model files and label files into a new folder under
   `dev/models/`, download the matching taxonomy CSV into it and the taxonomy
   JSON into `tools/data/` (`python tools/download_taxonomy_json.py`), and
   copy the two scripts and `RELEASE_README.md` from the previous folder.
   The training data spreadsheet goes into the same folder.
   Update the file names and versions at the top of the build script. The
   model inputs are not tracked in git; the scripts are, through an entry in
   `.gitignore` for the new folder.
2. Scan the geo-model: `python dev/models/<folder>/scan_geomodel_global.py`
   (about an hour for V4.0).
3. Build: `python dev/models/<folder>/build_<name>.py`. This writes the
   models, label files, score blacklist, and `model_config.json` into
   `assets/models/`, removes the files they replace, and writes
   `tools/legacy_species.csv`, `tools/sound_class_names.json`, and
   `test/fixtures/released_species_names.txt`. It then verifies the result
   against the source models and stops on any mismatch.
4. Record the photos of the new taxonomy or species
   (`python tools/pin_species_images.py`), then rebuild the species bundle:
   `python tools/build_species_bundle.py`. See
   [Species Bundle](species-bundle.md).
5. Regenerate the reference detections and test fixtures:
   `python dev/run_onnx_reference.py`.
6. Run `flutter analyze` and `flutter test`.
7. Run the integration tests on a device or emulator; see
   [Testing](testing.md).
8. Run the [test set evaluation](test-set.md) on Windows and compare it with
   the baseline of the previous models
   (`dart tools/testset_report.dart compare`). The comparison reports that the
   setup differs, which is expected; read the numbers, put the comparison in
   the pull request, and record the new baseline with `accept`. `flutter test`
   fails until the baseline belongs to the new models. If a labelled species
   was renamed or dropped, the evaluation names it.
9. Update the species count in `README.md`, `docs/index*.md`, and
   `docs/user/faq*.md`, and add a changelog entry.

### Checks that need a person

- **Label alignment.** Confirm with field recordings that a well-known species
  activates its own label. Earlier models had the American and Mangrove Yellow
  Warbler outputs swapped; the November 2026 model does not (recordings from
  Canada activate *Setophaga aestiva*, recordings from the Caribbean and
  Galápagos activate *Setophaga petechia*), so no label correction is applied.
  Do not carry a correction forward without testing it against the new model.
- **Score blacklist.** `…_ScoreBlacklist.json` is a hand-curated map from
  English common name to a sensitivity for that label alone. It is the same
  shift along the sigmoid curve as the user's sensitivity setting and adds to
  it: a value below 1.0 pushes weak and middling scores of the label down and
  leaves a confident score nearly unchanged (0.71 turns a raw 0.6 into 0.26
  and a raw 0.95 into 0.82). The build re-keys the file onto the new labels
  and fails if an entry has no class left. The values are tuned per model, so
  a new model starts with every entry at 1.0 (no effect): the names stay as
  the list of species to watch, and a value below 1.0 goes back in only for a
  species that field recordings show the new model still over-reports. The `blacklist` section of the
  [test set evaluation](test-set.md) lists the species the new model reports
  where none is labelled and what each existing entry does; use it to decide
  which species to listen to, not as the evidence itself. Every change to the
  file needs a new baseline, so its effect on the test set is in the diff.
- **Geo-model score distribution.** The Explore tiers and the adaptive
  location filter are calibrated on the distribution of geo-model scores
  (`lib/features/inference/geo_abundance.dart`,
  `lib/features/inference/species_filter.dart`). Compare the old and new
  model at the calibration locations before trusting the constants. For
  November 2026 the two distributions agree: 59% and 61% exact zeros, the
  same tier floors, and a 0.99 correlation on shared species. The V4.0
  geo-model (December 2026) has a different score, but its scores still have
  the same shape (70% exact zeros, a tenth to a fifth of a local list above 0.9, an
  abundant-tier floor of 0.81 to 0.96), so the constants were kept: the
  confidence the adaptive filter asks for at each tier floor moved by at
  most 0.04. What changed is who is on the list. At 0.03 the lists are 10 to
  30% shorter in well-surveyed regions and longer in thinly surveyed ones,
  the correlation with V3.0.5 on listed species is 0.77, and scores of land
  birds top out near 0.98. The
  [test set evaluation](test-set.md) adds a check against recordings: its
  `geo` section has the geo-model score and tier of every species that was
  actually recorded at the soundscape locations, and its `summary` shows how
  many true and false detections each location filter removes.
- **A file name or version change.** The extracted model copy on the device is
  named `<file name>_v<version>`. Two different models must never share that
  name. The one exception so far: the audio model was re-exported before the
  first build named `BirdNET+_V3.0_Global_10K_FP16_BNL.onnx` was released, and
  kept that name and version. Android replaces an extracted copy whose size
  differs from the bundled file, so development installs picked it up. The
  December 2026 build, a different class set from the same weights, takes
  that name and version again, because the November build was not released
  either. The build enforces the conditions: it stops when a tagged release
  has used the name for a different file, or when the unreleased file of
  that name has the same size.

## Standalone release

The build also packages the models for use outside the app, in
`dev/models/<folder>/release/` (not tracked in git):

| File | Content |
| ---- | ------- |
| `BirdNET+_V3.0_Global_10K_FP16_BNL.onnx` | The audio model, byte for byte the app's asset |
| `BirdNET+_Geomodel_V4.1_Global_10K_INT8_BNL.onnx` | The geo-model, byte for byte the app's asset |
| `BirdNET+_V3.0_Global_10K_Labels.csv` | One labels file for both models |
| `README.md` | Model card, written from `RELEASE_README.md` next to the build script |
| `MODEL_LICENSE.md` | Apache License 2.0 for the models and the labels |
| `ACCEPTABLE_USE.md` | Copy of the repository's acceptable use policy |
| `SHA256SUMS` | Checksums |

A zip of the folder is written next to it. The layout and file naming follow
[birdnet-V3.0-dev](https://github.com/birdnet-team/birdnet-V3.0-dev): the
audio model and the labels file start with `BirdNET+_V3.0_Global_10K_`, and
both models share the one labels file.

The labels file has the layout of the model team's labels file (one row per
audio class in output order, `ix`, `birdnet_id`, names, `taxon_group`,
`inat_id`, `ebird_code`, and a `common_name_<locale>` column for each of 36
languages) plus `record_type` (`species` or `sound_class`) and `geo_ix`, the
species' index in the geo-model output (empty for sound classes). The build
checks that it names the same classes in the same order as the two label
files the app reads.

Because the released ONNX files are copies of the app's assets, the unit and
integration tests of the app are also the tests of the release. Publishing
(a GitHub Release or a Zenodo record) is a manual step.

## What the build verifies

- The pruned audio model against the source on random input for 3, 5, and 10
  second windows (scores and embeddings within 1e-5).
- The pruned geo-model against the source at 512 random locations and weeks,
  batched and one at a time (within 1e-5), and against the FP32 file of the
  same release (within the 0.25 its export allows).
- That ONNX Runtime folds every constant cast of the audio model and, with
  the session options the app uses, every `DequantizeLinear` of the
  geo-model.
- That the geo-model scan was made with the labels file the build reads.
- That no label field contains the label delimiter, and that every score
  blacklist entry still names a class.

The unit tests then check the bundled files against each other: label counts
against `model_config.json`, a unique BirdNET ID per class, the geo-model
labels against the audio species, and every label against its `taxonomy.csv`
row.
