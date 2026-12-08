# Privacy Policy for BirdNET Live

**Last updated:** December 7, 2026

This Privacy Policy applies to **BirdNET Live** (the **app**). The app is developed and offered by **BirdNET-Team** (the **developer**, **we**, or **us**).

## App and Developer Identity

| | |
|---|---|
| **App name** | BirdNET Live |
| **Developer name** | BirdNET-Team |
| **Privacy contact** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Controller** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Germany |
| **Data protection officer** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

This policy is provided by BirdNET-Team in its own name and explains how BirdNET Live protects and handles personal information.

## On-Device Processing

All audio analysis and bird species identification happen **entirely on your device**. The app uses two neural network models that run locally:

- **BirdNET+ audio classifier** — analyzes microphone audio to identify bird species.
- **BirdNET geo-model** — predicts which species are likely at your location and time of year.

No audio data is ever transmitted to external servers.

## Personal Information Handling

BirdNET-Team does **not** operate an app backend and does not receive your recordings, location, Session data, or other personal information through BirdNET Live. The app has no user accounts, advertising, analytics, tracking, or telemetry. The app does process audio and location on your device and, only when you enable an optional network feature, sends the information described under **External Resources** directly to the named third-party provider, or, only when you add one and choose to upload, the Session data described under **Upload Destinations** directly to a project organizer's server.

### Data stored locally on your device:

| Data Type | Purpose | Storage |
|-----------|---------|---------|
| Audio recordings | Bird identification, playback, export | Local files |
| Detection results | Species, confidence, timestamps | Local JSON session files |
| GPS coordinates | Geotagging detections, survey tracks, geo-model predictions | Local JSON session files |
| Session metadata | Session history, review, export | Local JSON session files |
| Weather snapshot (optional) | One-shot temperature, precipitation, wind, cloud cover, weather code captured per session when **Allow weather lookup** is on | Local JSON session files |
| App settings | User preferences | SharedPreferences |

If you turn on your device's backup (for example Android backup to Google Drive or iCloud Backup), the operating system may include this local data in the backup, under your account with that provider. On Android, the backup holds only BirdNET Live's settings file (your preferences and what is stored with them: the last observer name, your upload ID and participant identifier, the species you have detected so far, and cached place names and weather), not Sessions, recordings, or upload destinations; turn off **Settings → Export & Sync → Device backup** to keep the settings out as well.

### Bundled offline data

Species images, descriptions, and taxonomy data are **bundled in the app** and loaded from local assets. No network requests are made for species information.

## External Resources

The app may access the following external resources. Each resource is gated by an independent toggle under **Settings → Privacy**, and **all three are off by default** on a fresh install. Nothing leaves your device until you opt in.

| Resource | Purpose | Gated by | Sent on each request |
|----------|---------|----------|----------------------|
| Map tiles (OpenStreetMap Foundation) | Base map for the location picker, the Survey live map, and the Session map | **Settings → Privacy → Allow map tiles** | Tile coordinates `(z, x, y)`, your IP address as part of the network connection, and the BirdNET Live user-agent string |
| Reverse geocoding (OpenStreetMap Foundation Nominatim) | Resolving GPS coordinates into a human-readable place name (e.g. "Berlin, Germany") for Session display | **Settings → Privacy → Allow place name lookup** | The Session's latitude / longitude, your IP address as part of the network connection, and the BirdNET Live user-agent string |
| Weather snapshot (OpenMeteo GmbH) | One-shot capture of local conditions (temperature, precipitation, wind, cloud cover, WMO weather code) at the recording coordinates and end time | **Settings → Privacy → Allow weather lookup** | The Session's latitude / longitude and end timestamp, your IP address as part of the network connection, and the BirdNET Live user-agent string |

Map tile requests are HTTPS GET requests to `tile.openstreetmap.org`. The tile coordinates identify the area of the map being viewed. Like any direct Internet request, the request also exposes your IP address to the service provider.

Reverse-geocoding requests send the session's latitude and longitude to `nominatim.openstreetmap.org` over HTTPS, together with the BirdNET Live user-agent string as required by the [Nominatim Usage Policy](https://operations.osmfoundation.org/policies/nominatim/). The resolved place name is stored locally with the session so a session is only geocoded once. No request is made if the session has no GPS coordinates or the device is offline.

Weather requests send the session's latitude / longitude and end timestamp to `api.open-meteo.com` over HTTPS, together with the BirdNET Live user-agent string. [Open-Meteo](https://open-meteo.com/) is a free service and requires neither an account nor an API key. The returned weather snapshot is stored locally with the session and is also written into the JSON export, the per-session `metadata.json` block, and the HTML report.

Place-name and weather requests send the coordinates rounded to two decimal places (about 1 km); the exact position stays on your device. Place-name requests also send the app language, so that the name comes back in that language. Weather for Sessions older than 90 days comes from `archive-api.open-meteo.com`.

**Third-party processing and retention:** BirdNET-Team does not operate these services and does not receive their request data. The OpenStreetMap Foundation may process network access data and request details under its [Privacy Policy](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo states that its free API web-server logs may contain IP addresses and geographic coordinates and are deleted after 90 days; see its [Terms & Privacy](https://open-meteo.com/en/terms). These providers may process data in countries other than yours. Returned values (place name and weather snapshot) are stored in the local Session record on your device and enter an export only when you create one.

**Revocation:** you can disable any of the three services at any time under **Settings → Privacy**. Existing locally-stored place names and weather snapshots remain attached to the sessions where they were captured; delete those sessions from Session Library or use **Settings → Danger Zone → Clear All Data** to remove that historical data.

**No other network requests are initiated by the app itself.** The app functions fully offline. Separately, content you deliberately open in your browser, including external links and exported HTML reports, may make browser requests as described below.

## External Links

BirdNET Live includes links to third-party websites that you can choose to open — for example, a species' **eBird**, **iNaturalist**, and **Wikipedia** pages and the *"Listen to this species on eBird"* audio link in the species view, plus links to the BirdNET project website, source code, user guide, and donation page from the **About** screen. Links that leave the app are marked with an external-link icon (↗) so you can recognize them before tapping.

Nothing is sent while a link is merely displayed, and no external link is ever opened automatically — a browser opens only when you tap one. When you do, the link opens in your device's default web browser and you leave BirdNET Live. The destination is operated by a third party and governed by **its own** privacy policy and terms, not this one. Such sites may independently collect information about your visit — for example your IP address, device or browser details, and how you interact with their pages — and may set their own cookies. We do not control and are not responsible for the content or data practices of external websites; please review each site's own privacy policy.

## GPS & Location

The app uses GPS location for:

- **Species filtering** — predicting which species are likely at your location.
- **Survey mode** — recording GPS tracks and geotagging detections along a transect.
- **Point count mode** — tagging the observation location.

GPS data is stored locally and included in exports only when you explicitly share or export a session. Location access requires your permission and can be revoked at any time via system settings.

During a Survey, if you allow location access all the time, the app also records your position while the screen is off or the app is in the background. This track is stored locally like all other location data.

## Data Export

You can export session data in multiple formats (Raven Selection Tables, CSV, JSON, GPX) and tick any combination of formats at once under **Settings → Export & Sync → Formats**; selected formats are bundled together inside a single ZIP next to any audio clips and the optional self-contained HTML report. Exports are generated locally and shared via the system share sheet. The app does not upload export data to any server, except to upload destinations you added yourself (see below). Exports and uploads also name the device model, the operating system version, and the app version.

An HTML report that contains a map loads the map library (Leaflet, from `unpkg.com`) and map tiles (from `tile.openstreetmap.org`) when it is opened in a browser, which exposes the IP address of whoever opens it to those services. Without an internet connection, the report works without the map. The species pictures in the report are loaded from `birdnet.cornell.edu`, the BirdNET taxonomy server, which thereby also sees that IP address and which species the report shows.

## Upload Destinations

Under **Settings → Export & Sync → Upload destinations** you can add a project's WebDAV folder, usually a Nextcloud File Drop that a project organizer shared with you as a link or QR code. Nothing is uploaded until you add a destination and then tick it in the Share dialog, or switch on automatic uploads for ARU Sessions. Uploads go straight from your device to the organizer's server over HTTPS. BirdNET-Team runs no server in between and receives nothing.

An upload contains the same content as a Share: the Session's JSON record (detections, times, coordinates, and observer and location names if set), any audio, tables, and report you ticked, your device's upload ID, and the participant identifier you entered, if any. The destination's credential is stored in the device keychain.

Destinations are run by project organizers, not by BirdNET-Team, under their own privacy and security rules. Ask the organizer who can read the data and how long it is kept. You are responsible for what you upload: do not send data you consider private or confidential, or that you may not pass on. The app never downloads or deletes anything from a destination, and deleting a Session on your device does not remove uploaded copies.

## Data Deletion

Individual sessions and their recordings can be deleted from Session Library. To wipe BirdNET Live's local sessions, recordings, voice memos, custom species lists, preferences, and caches from inside the app, use **Settings → Danger Zone → Clear All Data**. You can also clear BirdNET Live's app storage in your operating system settings or uninstall the app.

## Legal Basis and Your Rights

BirdNET-Team receives no personal data through the app, so it holds nothing about you that it could disclose, correct, or delete; the data stays on your device under your control. The optional lookups under **External Resources** and uploads to an upload destination take place only with your consent (Art. 6(1)(a) GDPR). You can withdraw it at any time by switching the feature off or removing the destination; this does not affect earlier processing.

Under the GDPR you have the right to access, rectification, erasure, restriction of processing, data portability, and objection. For data already sent to a third-party service or an upload destination, contact that provider or the project organizer. You may also lodge a complaint with a data protection supervisory authority, for example the [Saxon Data Protection and Transparency Commissioner](https://www.datenschutz.sachsen.de/).

## Contact

For privacy questions: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
