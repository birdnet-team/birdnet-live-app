# BirdNET Live - Professional bioacoustics in your pocket

<p align="center">
  <img src="assets/images/app-icon.png" alt="BirdNET Live" width="250">
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
   <img src="https://img.shields.io/badge/flutter-%3E%3D3.47-blue.svg" alt="Flutter >=3.47">
  <img src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Windows-green.svg" alt="Platforms">
  <img src="https://img.shields.io/badge/version-1.4.0-orange.svg" alt="Version">
  <img src="https://img.shields.io/badge/species-10%2C223-brightgreen.svg" alt="Species: 10,223">
</p>

Built for field researchers, conservationists, and birders, BirdNET Live identifies bird species in real time using on-device BirdNET+ inference — no internet required. Built with Flutter for Android, iOS, and Windows.

<p align="center">
  <img src="docs/assets/screenshots/live-mode.png" alt="Live Mode" width="150">
  <img src="docs/assets/screenshots/session-review.png" alt="Session Review" width="150">
  <img src="docs/assets/screenshots/explore.png" alt="Explore" width="150">
  <img src="docs/assets/screenshots/species.png" alt="Species Overlay" width="150">
  <img src="docs/assets/screenshots/file-analysis.png" alt="File Analysis" width="150">
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=de.tu_chemnitz.mi.kahst.birdnet_live"><b>Google Play</b></a>
  &nbsp;·&nbsp;
  <a href="https://apps.apple.com/us/app/birdnet-live/id6776168518"><b>App Store</b></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/birdnet-team/birdnet-live-app/releases/latest"><b>Download APK</b></a>
  &nbsp;·&nbsp;
  <a href="https://birdnet-team.github.io/birdnet-live-app/"><b>Documentation</b></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/birdnet-team/birdnet-live-app/releases"><b>All Releases</b></a>
</p>

**Your feedback shapes BirdNET Live — please [report bugs](https://github.com/birdnet-team/birdnet-live-app/issues/new?template=bug_report.yml), [request features](https://github.com/birdnet-team/birdnet-live-app/issues/new?template=feature_request.yml), and [contribute](CONTRIBUTING.md) if you can!**

---

## Table of Contents

- [Features](#features)
- [Install on Android](#install-on-android)
- [Quick Start](#quick-start)
  - [Prerequisites](#prerequisites)
  - [Setup](#setup)
  - [Verify](#verify)
- [Deploy to Phone](#deploy-to-phone)
  - [Android (USB — Windows / macOS / Linux)](#android-usb--windows--macos--linux)
  - [Android (Wireless — Windows)](#android-wireless--windows)
  - [iOS (macOS only)](#ios-macos-only)
  - [VS Code Tips](#vs-code-tips)
- [Documentation](#documentation)
- [Project Structure](#project-structure)
- [Model Assets](#model-assets)
- [Development](#development)
- [License](#license)
- [Acceptable Use](#acceptable-use)
- [Citation](#citation)
- [Funding](#funding)
- [Partners](#partners)

## Features

- **Live Mode** — Real-time scrolling spectrogram with species identification
- **Point Count Mode** — Timed survey sessions with countdown timer and station metadata
- **Survey Mode** — Long-running transect surveys with GPS tracking, background monitoring, and detection sampling
- **File Analysis Mode** — Analyze existing audio files (WAV, FLAC, MP3, OGG, and more)
- **ARU Mode** — Turn your device into an acoustic recording unit for multi-day deployments
- **Explore** — Browse species expected at your location using the BirdNET geo-model
- **Session Library** — Review, edit, and export past sessions with audio playback
- **Export** — Raven Pro, CSV, JSON, GPX, and ZIP bundle formats
- **On-device inference** — BirdNET+ model (10,223 species), no internet required
- **FLAC recording** — Pure Dart encoder for compressed audio (50–60% reduction)
- **Landscape & tablet layouts** — Adaptive UI for phones and tablets in both orientations
- **Localization** — UI translations and spoken announcement phrasing for English, German, Czech, Spanish, French, Italian, Portuguese, Dutch, Norwegian Bokmål, Polish, Russian, Simplified Chinese, and Korean

## Install on Android

BirdNET Live is available on the [Google Play Store](https://play.google.com/store/apps/details?id=de.tu_chemnitz.mi.kahst.birdnet_live) and is available as a signed APK for sideloading. Download the latest release from the [Releases page](https://github.com/birdnet-team/birdnet-live-app/releases/latest), transfer the `.apk` file to your phone, and open it to install. You may need to allow installation from unknown sources in your device settings.

> **Note:** The APK is ~320 MB because it includes the full BirdNET+ audio model, all species images for full offline use, and native libraries for both arm64 phones and x86_64 Chromebooks.

## Quick Start

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.47+ with Dart 3.13+)
- [Git LFS](https://git-lfs.com/) for the large ONNX model files
- [Android Studio](https://developer.android.com/studio) (for Android SDK & emulator)
- Xcode (macOS only, for iOS development)

### Setup

```bash
git clone https://github.com/birdnet-team/birdnet-live-app.git
cd birdnet-live-app
git lfs install
git lfs pull
flutter pub get
flutter gen-l10n
```

Do not skip the LFS step on a fresh clone. The two `.onnx` model files under `assets/models/` are stored with Git LFS; without the real files the app may build from pointer files but model loading will fail at runtime. You only need to run the Python model build pipeline in `dev/` when updating or rebuilding the models themselves.

### Verify

```bash
flutter doctor    # Check Flutter setup
flutter test      # Run tests
flutter analyze   # Check for issues
```

## Deploy to Phone

### Android (USB — Windows / macOS / Linux)

1. **Enable Developer Options** on your phone: Settings → About phone → tap "Build number" 7 times.
2. **Enable USB debugging**: Settings → Developer options → USB debugging → On.
3. **Connect** phone via USB and accept the debugging prompt.
4. **Check** Flutter sees the device:
   ```bash
   flutter devices
   ```
5. **Run** (debug mode with hot reload):
   ```bash
   flutter run
   ```
   Or press `F5` in VS Code with the Flutter extension installed.

6. **Build release APK** (optional):
   ```bash
   flutter build apk --release
   ```
   The APK will be at `build/app/outputs/flutter-apk/app-release.apk`. It is self-contained for sideloading and includes the ONNX models. Transfer it to your phone and install.

### Android (Wireless — Windows)

1. Complete steps 1–3 above (USB debugging on, phone connected via USB).
2. **Pair** over Wi-Fi (Android 11+):
   ```bash
   # On the phone: Developer options → Wireless debugging → Pair device with pairing code
   # Note the IP:port and pairing code shown
   adb pair <ip>:<port>
   # Enter the pairing code when prompted
   ```
3. **Connect** wirelessly:
   ```bash
   adb connect <ip>:<port>
   # Use the port shown under "Wireless debugging" (not the pairing port)
   ```
4. **Unplug** the USB cable. Run as usual:
   ```bash
   flutter run
   ```

### iOS (macOS only)

1. **Connect** iPhone via USB.
2. **Trust** the computer on the phone when prompted.
3. **Open** `ios/Runner.xcworkspace` in Xcode and set your signing team under Signing & Capabilities.
4. **Run**:
   ```bash
   flutter run
   ```
   Or press `F5` in VS Code.

### VS Code Tips

- Install the **Flutter** and **Dart** extensions.
- Select your target device in the status bar (bottom-right).
- `F5` to launch with debugger attached.
- `Ctrl+F5` to launch without debugger (faster startup).
- Use the hot reload button (⚡) or `r` in the terminal for quick iterations.
- `R` in the terminal for hot restart (resets state).

## Documentation

- **User & Developer Docs**: [GitHub Pages](https://birdnet-team.github.io/birdnet-live-app/) (MkDocs Material)

To preview the documentation locally:

```bash
pip install mkdocs mkdocs-material mkdocs-static-i18n pymdown-extensions
mkdocs serve
```

Then open [http://127.0.0.1:8000](http://127.0.0.1:8000) in your browser.

## Project Structure

```
lib/
  core/           # Constants, theme, utilities, extensions
  features/       # Feature modules (live, point_count, survey, file_analysis,
                  #   aru, audio, recording, spectrogram, inference, explore,
                  #   announcements, history, settings, home, onboarding, about)
  l10n/          # Localization ARB files (en, de, cs, es, fr, it, pt, nl, nb, pl, ru, zh, ko)
  shared/         # Shared models, providers, services, widgets
                  #   (e.g. ContentWidthConstraint for tablet max-width)

docs/             # MkDocs source for GitHub Pages documentation
assets/           # App assets (LFS ONNX models, species data, images, fonts)
  announcements/  # Spoken announcement phrasing per locale (second translation
                  #   surface — see assets/announcements/README.md)
test/             # Tests mirroring lib/ structure
```

## Model Assets

BirdNET Live runs fully on-device, so the model assets are part of the checkout/build rather than downloaded by the app at runtime. The large `.onnx` files in `assets/models/` are tracked with Git LFS:

- `BirdNET+_V3.0_Global_10K_FP16_BNL.onnx` — audio classifier (~69 MB)
- `BirdNET+_Geomodel_V4.1_Global_10K_INT8_BNL.onnx` — location-based species model (~8 MB)

"BNL" marks the BirdNET Live build of the BirdNET+ V3.0 models: pruned to the species both models share and rewritten for on-device speed. How these files are built is documented in [docs/developer/model-update.md](docs/developer/model-update.md).

### Using the models in other applications

The same two files are available as a standalone package together with one labels file for both models (`BirdNET+_V3.0_Global_10K_Labels.csv`, with common names in 36 languages), a short usage guide, the [model license](MODEL_LICENSE) (Apache 2.0), and the [acceptable use policy](ACCEPTABLE_USE.md). The model build writes the package to `dev/models/december2026-geo41/release/`; see [Standalone release](docs/developer/model-update.md#standalone-release). For the full BirdNET+ V3.0 model in all formats, see [birdnet-V3.0-dev](https://github.com/birdnet-team/birdnet-V3.0-dev).

Release APKs for sideloading keep those models inside `flutter_assets`. Play Store App Bundles move the `.onnx` files into the install-time `models_pack` asset pack so the base module stays below Play's size limit while still working offline after installation.

## Development

```bash
flutter run          # Run with hot reload
flutter test         # Run tests
flutter analyze      # Static analysis
dart format .        # Format code
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

### Contributing Translations

Translations are very welcome contributions. Most translation changes cover **two** surfaces, and both need updating:

- **UI strings** — ARB files in `lib/l10n/`. See [CONTRIBUTING.md](CONTRIBUTING.md#translation-contributions).
- **Spoken announcement phrasing** — the sentences the app says out loud, in `assets/announcements/templates_<locale>.json`. See [assets/announcements/README.md](assets/announcements/README.md).

The announcement templates are not in ARB because each entry is a *list* of interchangeable variants rather than a single string. A missing or incomplete template file falls back to English silently, so it is easy to ship a "complete" translation that still speaks English.

Adding a whole new language touches more files — native Android and iOS strings, the language picker, policies, and the docs site. See [Adding a New Language](CONTRIBUTING.md#adding-a-new-language) for the full checklist.

## License

- **Source Code**: The source code for this project is licensed under the [MIT License](https://opensource.org/licenses/MIT).
- **Models**: The bundled BirdNET model weights are licensed under the [Apache License 2.0](MODEL_LICENSE).

Please ensure you review and adhere to the specific license terms provided with each model.

## Acceptable Use

Please refer to the [Acceptable Use Policy](ACCEPTABLE_USE.md) for responsible-use guidance for BirdNET and BirdNET Live.

## Citation

If you use this app in your scientific work, please cite it using the following BibTeX entry:

```bibtex
@software{BirdNET_Live_2026,
  author = {Kahl, Stefan and Börner, Andy and Mauermann, Max and Seifert, Raja Charlotte and Lasseck, Mario and Verdon, Simon and Wilhelm-Stein, Thomas and Wood, Connor M. and Eibl, Maximilian and Müller, Jörg and Klinck, Holger},
  title = {{BirdNET Live app - Professional bioacoustics in your pocket}},
  url = {https://github.com/birdnet-team/birdnet-live-app},
  year = {2026}
}
```

## Funding

Our work in the Cornell K. Lisa Yang Center for Conservation Bioacoustics is made possible by the generosity of K. Lisa Yang to advance innovative conservation technologies to inspire and inform the conservation of wildlife and habitats.

The development of BirdNET is supported by the German Federal Ministry of Research, Technology and Space (FKZ 01|S22072), the German Federal Ministry for the Environment, Climate Action, Nature Conservation and Nuclear Safety (FKZ 67KI31040E), the German Federal Ministry of Economic Affairs and Energy (FKZ 16KN095550), the Deutsche Bundesstiftung Umwelt (project 39263/01) and the European Social Fund.

## Partners

BirdNET is a joint effort of partners from academia and industry.
Without these partnerships, this project would not have been possible.
Thank you!

![Our partners](https://tuc.cloud/index.php/s/KSdWfX5CnSRpRgQ/download/box_logos.png)
