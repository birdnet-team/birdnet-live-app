# Session Review

Session Review is where BirdNET Live turns raw detections into an editable record.

## How You Reach It

BirdNET Live opens Session Review automatically after completing:

- a Live session
- a Point Count
- a Survey
- a File Analysis run

You can also reopen any saved session from [Session Library](session-library.md).

## Main Areas

### Summary and playback

Session Review combines playback, spectrogram navigation, and a species list. For survey sessions it can also show mapped context.

The summary header at the top of the screen carries the date, location chip (lat/lon plus an optional resolved place name when **Settings → Privacy → Allow place name lookup** is on), and — when **Settings → Privacy → Allow weather lookup** was on at the time of recording — a **weather row** below the location showing the conditions captured at the end of the session: a one-liner like *"20.1 °C · Light rain · 3.2 m/s SW"* prefaced by a weather icon. Tap the row to expand a small sheet listing temperature, wind, precipitation, and cloud cover with the Open-Meteo attribution. The same snapshot is mirrored into the JSON export, the per-session metadata block, and the HTML report.

The spectrogram strip above the player is interactive: tap to seek, drag with one finger to scrub the timeline, and **pinch with two fingers to zoom in** on a narrow time window — useful when you want to inspect the timing of overlapping calls or pick apart a fast trill. Spread back out to return to the default 10-second overview. The play button on a species header always picks the first cluster that actually has a recorded clip, so the button is available whenever any of that species' detections are playable.

When the trim editor shows the full recording, spread two fingers over the moment you want to inspect. The spectrogram zooms around that moment and keeps your trim start and end times. Use one finger to drag a handle, or drag away from both handles to pan along the recording before applying the trim.

### Species list

Species are grouped into expandable rows. You can inspect detections by species and move through the recording while reviewing them. Cluster rows under an expanded species are indented so the parent species card stays visually distinct from its children.

A search field above the list filters species by common or scientific name, so finding one specific bird in a 100-species session is a few keystrokes instead of a long scroll. The :app-sort: button next to it changes the species order:

- **Highest confidence** (default) — species with the highest single-detection confidence first. Good for triaging the most certain identifications. When you expand a species in this mode, detections with playable audio clips appear before clipless detections, then by confidence.
- **Most detections** — species with the highest detection count first. Good for spotting the dominant choristers.
- **A → Z** — alphabetical by common name. Predictable, locale-aware, and easy to scan once a session has lots of species.
- **First detected** — chronological by first-detection time. The historical default; useful when reviewing alongside the spectrogram timeline.

The chosen sort persists across sessions.

### Adding a species by hand

The :app-addCircleOutline: toolbar button opens the species picker for birds BirdNET missed. Picking a search result does not insert it straight away — a confirmation sheet slides up first, showing the species you chose and two checkboxes:

- :app-hearing: **Heard** — you heard the bird.
- :app-visibility: **Seen** — you saw the bird.

Tick either, both, or neither, then tap **Add**. **Cancel** — or a swipe down — returns you to the search, so a mistap costs nothing. **Heard** is ticked by default, and your choice carries over to the next species you add, so logging a run of birds you only saw means ticking **Seen** once. Leaving both unticked saves the entry with no observation type rather than with "neither".

The choice is stored on the detection and shown as a small ear and/or eye glyph next to the manual badge everywhere that detection appears — species headers, cluster rows, the clip player sheet, and the live survey list. It also travels into exports: an `Evidence` column in CSV and Raven selection tables, an `evidence` field in JSON, and a pill in the HTML report. The same sheet appears when you **Replace species**, pre-filled from whatever that record already carried.

### Per-detection actions

Every place a detection appears — the species list, the clip player sheet, the live survey list, and the survey map markers — uses the same set of actions:

- :app-checkCircleOutline: **Confirm** — a one-tap inline checkmark that flags a detection as visually or acoustically verified. Confirmed clusters and map markers gain a small green check so they stand out at a glance, and the flag travels with every export format.
- :app-moreVert: **More** — opens an overflow menu with:
    - :app-share: **Share detection** — see *Sharing* below.
    - :app-swapHoriz: **Replace species** — pick a different species for this detection.
    - :app-deleteOutline: **Delete detection** — removes the row immediately. An undo SnackBar appears for a few seconds so misfires are reversible. No confirmation dialog.
    - :app-deleteSweep: **Delete species** — removes every detection of that species from the session in one shot, with the same SnackBar undo. Useful for sweeping out a misidentified noise source without expanding the species and deleting clusters one by one.

#### Swipe shortcuts on review rows

In the species list you can also act on a detection by swiping the row horizontally:

- swipe **right** → delete (with undo)
- swipe **left** → open the replace-species overlay

The two backgrounds are color-coded (error red vs primary blue) so the gesture's effect is obvious before you commit.

Swiping a **species header** row (left or right) deletes every detection of that species at once, with the same undo SnackBar. Useful when triaging a session full of misidentified noise.

### Sharing a single detection

The :app-share: **Share detection** entry uses the same choices as **Settings → Export & Sync**. It exports only that detection in the selected Raven, CSV, JSON, GPX, HTML, and app-metadata artifacts. When **Include audio files** is on, the bundle also carries the detection audio; **Always share audio as WAV** is honored. With every companion format, HTML, and app-metadata option off, the platform share sheet receives the raw audio clip instead of a ZIP.

The audio attachment is resolved in this order:

1. **For sessions recording one continuous file**: audio from the detection's start timestamp through its end timestamp is sliced out of the recording on the fly. Both WAV and FLAC continuous recordings are supported, and the slice ships in the same container as the source (WAV in → WAV out, FLAC in → FLAC out).
2. Otherwise, the detection's own retained clip is used when it is on disk.
3. If neither audio source is available and no export artifact was selected, the share falls back to a short text payload with species, confidence, UTC timestamp, and location.

### Voice memos

You can attach short, spoken voice commentary to individual detection records:

- **Record**: Tap the :app-moreVert: button on a detection cluster and select **Record voice memo** to open the voice memo dialog. Tap the large microphone button to start recording. A live waveform reflects your voice in real time. Tap the stop button when finished.
- **Review**: Once recorded, you can listen to the memo using the inline player. To replace the memo, tap the **Re-record** button. To save it, tap the **Save** button.
- **Delete**: If a detection already has an attached voice memo, you can delete it from either the overflow menu or the voice memo dialog.
- **Platform-Specific Formats**: On Android and other platforms, voice memos are recorded in highly-compressed AAC (`.m4a`) format at 16 kHz. On iOS, they automatically use WAV/PCM16 format (`.wav`) to prevent CoreAudio compatibility issues with the app's active audio sessions. Both formats are fully supported by the export ZIP packaging.
- **Exporting**: When exporting the session as a ZIP, voice memos are bundled inside the `memos/` directory and their relative paths are recorded in JSON and CSV metadata.

### Survey track map

Survey sessions show a small inline map of the GPS track and detection markers. Tap a marker on the inline map to focus a detection — the inline map centers on it. Tap the :app-fullscreen: **expand** button (top-right of the inline map) to open the **fullscreen map**; if a detection was focused, the fullscreen map opens centered and zoomed in on that detection so you keep your place.

#### Marker encoding

- **Confidence is color-coded** with a CVD-safe ramp: low → high confidence runs from purple-blue through teal/yellow to red. The ramp's lightness changes monotonically so it stays readable in monochrome and for users with red-green color vision deficiency.
- **Audio-bearing detections** show a colored ring around the species photo plus a corner play badge — tap them to open the same clip player sheet used elsewhere, with confirm, share, replace, and delete all available.
- **Silent detections** (no clip on disk) render smaller, faded, and with a neutral-grey ring so audio detections always read as the primary content.
- **Overlapping markers at the same spot** are z-ordered by importance: highlighted > audio > higher confidence, so a low-confidence silent marker can never obscure a strong audio detection.
- **Below zoom 14.5** silhouettes degrade to colored dots sized by confidence, and dense clusters collapse to a count bubble (clustering disables at zoom 15).

#### Filtering

The fullscreen map has a persistent **filter chip** anchored top-right of the map. Tap it to open the filter sheet; the chip's label always shows what's currently in effect (*"All species"*, *"With audio"*, *"≥ 80%"*, or a single species name). Available filters:

- **All detections** (default).
- **With audio clip** — only detections whose clip is still on disk and playable.
- **Manual additions** — only detections you added in Session Review (excludes auto-detected ones).

You can also restrict the detections by confidence level. The slider configures the confidence floor (starts at 10%).

Below the confidence slider is a **Limit to species** picker that lets you collapse the map to a single species — useful for asking "where exactly along the route did I hear the wood thrush?". An *All species* entry clears the species restriction. The filters combine: e.g. *With audio clip* + *Wood Thrush* + *> 80%* shows only the playable Wood Thrush markers that scored above 80%.

When a filter is active, the app-bar title gains a match-count subtitle (e.g. *"7 detections"*). *Reset* in the sheet returns to the default.

## Toolbar Icons

The toolbar uses the same icon meanings described in [Icons & Controls](icons-and-controls.md):

- :app-addCircleOutline: — add content
- :app-undo: / :app-redo: — step through edits
- :app-contentCut: — trim mode
- :app-save: — save edits
- :app-share: — export or share
- :app-deleteOutline: — discard session
- :app-playArrowRounded: — continue a survey when that action is available
- :app-helpOutlineRounded: — open the Session Review help sheet
- :app-tuneRounded: — open Settings

## Typical Review Tasks

- check detections against playback and spectrogram context
- add a species or annotation
- trim the recording to the useful interval
- export the reviewed result set

## Export

Export behavior depends on the options selected in [Settings](settings.md). The app can package detections and, optionally, audio into the chosen export format. Every export ships with provenance metadata — the app version, model name and version, taxonomy version, species locale, export timestamp, settings retained with the session, plus relevant export options — written to a `<prefix>.metadata.json` side-file (ZIP) or a top-level `meta` block (JSON) so that exports are self-describing and reproducible.

Every exported detection also carries its species' BirdNET ID (for example `BN07148`), the identifier of that species in the BirdNET taxonomy: a `BirdNET ID` column right after `Scientific Name` in CSV and Raven selection tables, a `birdnetId` field in JSON, a waypoint extension in GPX, and a label on the species card in the HTML report. The ID is looked up at export time, so sessions recorded with earlier app versions get it too, even where a scientific name has changed since. It stays empty for entries the taxonomy does not know, such as a species you typed in yourself. An ID is only meaningful together with its taxonomy version, which the metadata records under `taxonomy`.

When the device supplies altitude with a GPS fix, exports include its height in meters, available vertical accuracy, reference surface, and fix time. JSON carries all of it with the related coordinates, and GPX carries it on Survey track points and detection waypoints. CSV and Raven add only an `Altitude (m)` column next to latitude and longitude. Manual and map-picked coordinates have no inferred altitude. A detection added at a timestamp during Survey review takes a position interpolated between the surrounding track points; it has no fix time of its own. Device heights can use different reference surfaces, so compare values only after checking the exported `altitudeReference` field. An `unknown` reference means the platform did not identify the surface.

The JSON export's `settings` block records the values that were *actually applied to this session* — sensitivity, score-pooling mode and window count, microphone gain, and the high-pass cutoff — not whatever happens to be set in Settings now. This means you can reproduce a result months later, or compare two surveys, without remembering which sliders were where when you ran them.

All timestamps in exported filenames (`BirdNET_Live_<date>_<time>_…`) and inside CSV / JSON payloads are formatted in your phone's *current* local time. Underlying records are stored in UTC and converted on the way out.
