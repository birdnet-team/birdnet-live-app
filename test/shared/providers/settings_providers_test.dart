import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:birdnet_live/core/constants/app_constants.dart';
import 'package:birdnet_live/features/spectrogram/spectrogram_size.dart';
import 'package:birdnet_live/shared/providers/app_providers.dart';
import 'package:birdnet_live/shared/providers/settings_providers.dart';

/// Live Mode measured that the device sustains [rate].
Future<void> liveHeadroom(ProviderContainer container, double rate) =>
    applyInferenceRateHeadroom(
      rate,
      read: container.read,
      rate: inferenceRateProvider,
    );

/// A Survey measured that the device sustains [rate].
Future<void> surveyHeadroom(ProviderContainer container, double rate) =>
    applyInferenceRateHeadroom(
      rate,
      read: container.read,
      rate: surveyInferenceRateProvider,
    );

void main() {
  group('inference rate limit', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
    });

    tearDown(() => container.dispose());

    test('lowers every mode to the rate and remembers it', () async {
      await applyInferenceRateLimit(0.7, read: container.read);

      expect(container.read(inferenceRateDeviceLimitProvider), 0.7);
      expect(container.read(inferenceRateProvider), 0.7);
      expect(container.read(surveyInferenceRateProvider), 0.7);
      // Already below the limit; never raised.
      expect(container.read(aruInferenceRateProvider), 0.3);

      // A further step tightens everything again.
      await applyInferenceRateLimit(0.4, read: container.read);

      expect(container.read(inferenceRateDeviceLimitProvider), 0.4);
      expect(container.read(inferenceRateProvider), 0.4);
      expect(container.read(surveyInferenceRateProvider), 0.4);
      expect(container.read(aruInferenceRateProvider), 0.3);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble(PrefKeys.inferenceRateDeviceLimit), 0.4);
      expect(prefs.getDouble(PrefKeys.inferenceRate), 0.4);
      expect(prefs.getDouble(PrefKeys.surveyInferenceRate), 0.4);
    });

    test('never raises a rate or loosens the limit', () async {
      await container.read(inferenceRateProvider.notifier).set(0.4);
      await applyInferenceRateLimit(0.7, read: container.read);
      expect(container.read(inferenceRateProvider), 0.4);
      expect(container.read(inferenceRateDeviceLimitProvider), 0.7);

      await applyInferenceRateLimit(0.9, read: container.read);
      expect(container.read(inferenceRateDeviceLimitProvider), 0.7);
    });

    test('the user setting a rate keeps the note', () async {
      // Only a measurement lifts the limit, not a choice.
      await applyInferenceRateLimit(0.7, read: container.read);

      await container.read(inferenceRateProvider.notifier).set(1.0);

      expect(container.read(inferenceRateProvider), 1.0);
      expect(container.read(inferenceRateDeviceLimitProvider), 0.7);
    });

    test(
      'measured headroom restores lowered rates and lifts the note',
      () async {
        // Live at 1.0, Survey at its 0.7 default, both lowered to 0.4.
        await applyInferenceRateLimit(0.4, read: container.read);
        expect(container.read(inferenceRateProvider), 0.4);
        expect(container.read(surveyInferenceRateProvider), 0.4);

        // Live Mode measures part of the way: the limit and its own rate
        // follow, Survey waits for its own measurement.
        await liveHeadroom(container, 0.6);
        expect(container.read(inferenceRateDeviceLimitProvider), 0.6);
        expect(container.read(inferenceRateProvider), 0.6);
        expect(container.read(surveyInferenceRateProvider), 0.4);

        // All the way: the note goes, and Live Mode is back where it was.
        await liveHeadroom(container, 1.0);
        expect(container.read(inferenceRateDeviceLimitProvider), isNull);
        expect(container.read(inferenceRateProvider), 1.0);
        expect(container.read(surveyInferenceRateProvider), 0.4);

        // A Survey measuring later still gets its rate back, though the
        // limit is gone, and stops at what it was before.
        await surveyHeadroom(container, 1.0);
        expect(container.read(surveyInferenceRateProvider), 0.7);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(PrefKeys.inferenceRateDeviceLimit), isFalse);
      },
    );

    test('headroom never raises a rate the user chose', () async {
      // A Survey deliberately at 0.3 was never lowered by the limit.
      await container.read(surveyInferenceRateProvider.notifier).set(0.3);
      await applyInferenceRateLimit(0.7, read: container.read);
      // Live was lowered, then the user picked a rate themselves.
      await container.read(inferenceRateProvider.notifier).set(0.5);

      await liveHeadroom(container, 1.0);
      await surveyHeadroom(container, 1.0);

      expect(container.read(inferenceRateDeviceLimitProvider), isNull);
      expect(container.read(surveyInferenceRateProvider), 0.3);
      expect(container.read(inferenceRateProvider), 0.5);
    });

    test('headroom does nothing on a device without a limit', () async {
      await container.read(inferenceRateProvider.notifier).set(0.4);

      await liveHeadroom(container, 1.0);
      await surveyHeadroom(container, 1.0);

      expect(container.read(inferenceRateDeviceLimitProvider), isNull);
      expect(container.read(inferenceRateProvider), 0.4);
    });

    test('headroom below the limit leaves everything alone', () async {
      await applyInferenceRateLimit(0.7, read: container.read);

      await liveHeadroom(container, 0.5);

      expect(container.read(inferenceRateDeviceLimitProvider), 0.7);
      expect(container.read(inferenceRateProvider), 0.7);
    });
  });

  group('Device inference rate limit from an earlier version', () {
    Future<ProviderContainer> containerWith(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test(
      'a rate sitting on the limit is restored to the mode default',
      () async {
        // 1.3.x lowered every mode to 0.4 without remembering what it was.
        final container = await containerWith({
          PrefKeys.inferenceRateDeviceLimit: 0.4,
          PrefKeys.inferenceRate: 0.4,
          PrefKeys.surveyInferenceRate: 0.4,
        });

        await liveHeadroom(container, 1.0);
        await surveyHeadroom(container, 1.0);

        expect(container.read(inferenceRateDeviceLimitProvider), isNull);
        expect(container.read(inferenceRateProvider), 1.0);
        expect(container.read(surveyInferenceRateProvider), 0.7);
      },
    );

    test('a Survey at its default and a rate off the limit stay', () async {
      final container = await containerWith({
        PrefKeys.inferenceRateDeviceLimit: 0.7,
        PrefKeys.inferenceRate: 0.5,
        PrefKeys.surveyInferenceRate: 0.7,
      });

      await liveHeadroom(container, 1.0);
      await surveyHeadroom(container, 1.0);

      expect(container.read(inferenceRateDeviceLimitProvider), isNull);
      expect(container.read(inferenceRateProvider), 0.5);
      expect(container.read(surveyInferenceRateProvider), 0.7);
    });
  });

  group('Settings providers default values', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
    });

    tearDown(() => container.dispose());

    test('audioGain defaults to 1.0', () {
      expect(container.read(audioGainProvider), 1.0);
    });

    test('highPassFilter defaults to 0', () {
      expect(container.read(highPassFilterProvider), 0.0);
    });

    test('windowDuration defaults to 3', () {
      expect(container.read(windowDurationProvider), 3);
    });

    test('confidenceThreshold defaults to 35', () {
      expect(container.read(confidenceThresholdProvider), 35);
    });

    test('inferenceRate defaults to 1.0', () {
      expect(container.read(inferenceRateProvider), 1.0);
    });

    test('surveyInferenceRate defaults to 0.7 Hz', () {
      expect(container.read(surveyInferenceRateProvider), 0.7);
    });

    test('species ignore settings use safe defaults', () {
      expect(container.read(ignoreBirdsProvider), isFalse);
      expect(container.read(ignoreMammalsProvider), isFalse);
      expect(container.read(ignoreAmphibiansProvider), isFalse);
      expect(container.read(ignoreInsectsProvider), isFalse);
      expect(container.read(ignoreCommonGeoScoreCutoffProvider), 1.0);
    });

    test('showAllDetectedSpecies defaults to false', () {
      expect(container.read(showAllDetectedSpeciesProvider), false);
    });

    test('detectedSpeciesSortMode defaults to newest first', () {
      expect(
        container.read(detectedSpeciesSortModeProvider),
        DetectedSpeciesSortMode.newest,
      );
    });

    test('fftSize defaults to 2048', () {
      expect(container.read(fftSizeProvider), 2048);
    });

    test('colorMap defaults to viridis', () {
      expect(container.read(colorMapProvider), 'viridis');
    });

    test('recordingFormat defaults to flac', () {
      expect(container.read(recordingFormatProvider), 'flac');
    });

    test('recordingMode defaults to full', () {
      expect(container.read(recordingModeProvider), 'full');
    });

    test('Point Count recording defaults to clips independently of Live', () {
      expect(container.read(recordingModeProvider), 'full');
      expect(container.read(pointCountRecordingModeProvider), 'detections');

      container.read(pointCountRecordingModeProvider.notifier).set('off');
      expect(container.read(recordingModeProvider), 'full');
    });

    test('background defaults are separate for Live and Point Count', () {
      expect(container.read(liveBackgroundEnabledProvider), isFalse);
      expect(container.read(liveBackgroundMaxMinutesProvider), 30);
      expect(container.read(pointCountBackgroundEnabledProvider), isTrue);
    });

    test('background choices persist independently', () async {
      await container.read(liveBackgroundEnabledProvider.notifier).set(true);
      await container.read(liveBackgroundMaxMinutesProvider.notifier).set(60);
      await container
          .read(pointCountBackgroundEnabledProvider.notifier)
          .set(false);
      final prefs = await SharedPreferences.getInstance();
      final reopened = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(reopened.dispose);

      expect(reopened.read(liveBackgroundEnabledProvider), isTrue);
      expect(reopened.read(liveBackgroundMaxMinutesProvider), 60);
      expect(reopened.read(pointCountBackgroundEnabledProvider), isFalse);
    });

    test('invalid saved background limit falls back to 30 minutes', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(PrefKeys.liveBackgroundMaxMinutes, 999);
      final reopened = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(reopened.dispose);

      expect(reopened.read(liveBackgroundMaxMinutesProvider), 30);
      await reopened.read(liveBackgroundMaxMinutesProvider.notifier).set(0);
      expect(reopened.read(liveBackgroundMaxMinutesProvider), 30);
    });

    test('clipContext defaults to 2', () {
      expect(container.read(clipContextProvider), 2);
    });

    test('speciesFilterMode defaults to the location filter', () {
      expect(container.read(speciesFilterModeProvider), 'geoExclude');
    });

    test('exportFormat defaults to raven', () {
      expect(container.read(exportFormatProvider), 'raven');
    });

    test('includeAudio defaults to true', () {
      expect(container.read(includeAudioProvider), true);
    });

    test('playbackVoiceMemoDucking defaults to 0.75', () {
      expect(container.read(playbackVoiceMemoDuckingProvider), 0.75);
    });

    test('spectrogramDuration defaults to 20', () {
      expect(container.read(spectrogramDurationProvider), 20);
    });

    test('spectrogramMaxFreq defaults to 16000', () {
      expect(container.read(spectrogramMaxFreqProvider), 16000);
    });

    test('logAmplitude defaults to true', () {
      expect(container.read(logAmplitudeProvider), true);
    });

    test('spectrogramSize defaults to full', () {
      expect(container.read(spectrogramSizeProvider), SpectrogramSize.full);
    });

    test(
      'spectrogramSize persists and ignores unknown stored values',
      () async {
        await container
            .read(spectrogramSizeProvider.notifier)
            .set(SpectrogramSize.small);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(PrefKeys.spectrogramSize), 'small');

        SharedPreferences.setMockInitialValues({
          PrefKeys.spectrogramSize: 'huge',
        });
        final stale = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
          ],
        );
        addTearDown(stale.dispose);
        expect(stale.read(spectrogramSizeProvider), SpectrogramSize.full);
      },
    );

    test('useGps defaults to true', () {
      expect(container.read(useGpsProvider), true);
    });

    test('geoThreshold defaults to 0.03', () {
      expect(container.read(geoThresholdProvider), 0.03);
    });

    test('manualLatitude defaults to 52.52', () {
      expect(container.read(manualLatitudeProvider), 52.52);
    });

    test('manualLongitude defaults to 13.405', () {
      expect(container.read(manualLongitudeProvider), 13.405);
    });
  });

  group('effectiveSpeciesLocaleProvider', () {
    test('uses phone locale when app language follows system', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          platformLocalesProvider.overrideWithValue(const [Locale('ru', 'RU')]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(localeProvider), isNull);
      expect(container.read(effectiveSpeciesLocaleProvider), 'ru');
    });

    test('system uses phone locale even when app locale is explicit', () async {
      SharedPreferences.setMockInitialValues({PrefKeys.locale: 'de'});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          platformLocalesProvider.overrideWithValue(const [Locale('ru', 'RU')]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(effectiveSpeciesLocaleProvider), 'ru');
    });

    test('follow app language uses explicit app locale', () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.locale: 'de',
        PrefKeys.speciesLanguage: 'app',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          platformLocalesProvider.overrideWithValue(const [Locale('ru', 'RU')]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(effectiveSpeciesLocaleProvider), 'de');
    });

    test(
      'follow app language uses English for unsupported system UI locale',
      () async {
        SharedPreferences.setMockInitialValues({
          PrefKeys.speciesLanguage: 'app',
        });
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            platformLocalesProvider.overrideWithValue(const [
              Locale('ja', 'JP'),
            ]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(localeProvider), isNull);
        expect(container.read(effectiveSpeciesLocaleProvider), 'en');
      },
    );

    test('follow app language uses supported system UI locale', () async {
      SharedPreferences.setMockInitialValues({PrefKeys.speciesLanguage: 'app'});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          platformLocalesProvider.overrideWithValue(const [Locale('de', 'DE')]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(localeProvider), isNull);
      expect(container.read(effectiveSpeciesLocaleProvider), 'de');
    });

    test(
      'uses explicit species language before app and phone locales',
      () async {
        SharedPreferences.setMockInitialValues({
          PrefKeys.locale: 'de',
          PrefKeys.speciesLanguage: 'fr',
        });
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            platformLocalesProvider.overrideWithValue(const [
              Locale('ru', 'RU'),
            ]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(effectiveSpeciesLocaleProvider), 'fr');
      },
    );

    test(
      'keeps Chinese region because the taxonomy has regional names',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            platformLocalesProvider.overrideWithValue(const [
              Locale('zh', 'CN'),
            ]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(effectiveSpeciesLocaleProvider), 'zh-CN');
      },
    );
  });

  group('Settings providers persist changes', () {
    test('DoubleSettingNotifier persists', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(audioGainProvider.notifier).set(1.5);
      expect(container.read(audioGainProvider), 1.5);
      expect(prefs.getDouble('audio_gain'), 1.5);
    });

    test('IntSettingNotifier persists', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(windowDurationProvider.notifier).set(10);
      expect(container.read(windowDurationProvider), 10);
      expect(prefs.getInt('window_duration'), 10);
    });

    test('StringSettingNotifier persists', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(colorMapProvider.notifier).set('magma');
      expect(container.read(colorMapProvider), 'magma');
      expect(prefs.getString('color_map'), 'magma');
    });

    test('inferenceRate snaps to Survey and ARU tick grid', () async {
      SharedPreferences.setMockInitialValues({'inference_rate': 0.25});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(inferenceRateProvider), 0.3);
      expect(prefs.getDouble('inference_rate'), 0.3);

      await container.read(inferenceRateProvider.notifier).set(2.0);
      expect(container.read(inferenceRateProvider), 1.0);
      expect(prefs.getDouble('inference_rate'), 1.0);
    });

    test('surveyInferenceRate snaps to the shared 0.10-1.00 Hz grid', () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.surveyInferenceRate: 1.7,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(surveyInferenceRateProvider), 1.0);
      expect(prefs.getDouble(PrefKeys.surveyInferenceRate), 1.0);

      await container.read(surveyInferenceRateProvider.notifier).set(0.04);
      expect(container.read(surveyInferenceRateProvider), 0.1);
      expect(prefs.getDouble(PrefKeys.surveyInferenceRate), 0.1);
    });

    test('colorMap migrates removed inferno value to magma', () async {
      SharedPreferences.setMockInitialValues({'color_map': 'inferno'});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(colorMapProvider), 'magma');
      expect(prefs.getString('color_map'), 'magma');
    });

    test('BoolSettingNotifier persists', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(includeAudioProvider.notifier).set(true);
      expect(container.read(includeAudioProvider), true);
      expect(prefs.getBool('include_audio'), true);
    });

    test('species list settings persist', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(showAllDetectedSpeciesProvider.notifier).set(true);
      await container
          .read(detectedSpeciesSortModeProvider.notifier)
          .set(DetectedSpeciesSortMode.occurrences);

      expect(container.read(showAllDetectedSpeciesProvider), true);
      expect(
        container.read(detectedSpeciesSortModeProvider),
        DetectedSpeciesSortMode.occurrences,
      );
      expect(prefs.getBool(PrefKeys.showAllDetectedSpecies), true);
      expect(
        prefs.getString(PrefKeys.detectedSpeciesSortMode),
        DetectedSpeciesSortMode.occurrences,
      );
    });

    test('species ignore settings persist', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(ignoreAmphibiansProvider.notifier).set(true);
      await container
          .read(ignoreCommonGeoScoreCutoffProvider.notifier)
          .set(0.85);

      expect(prefs.getBool(PrefKeys.ignoreAmphibians), isTrue);
      expect(prefs.getDouble(PrefKeys.ignoreCommonGeoScoreCutoff), 0.85);
    });

    test('common-species cutoff clamps legacy values to 80 percent', () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.ignoreCommonGeoScoreCutoff: 0.5,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(ignoreCommonGeoScoreCutoffProvider), 0.8);
      expect(prefs.getDouble(PrefKeys.ignoreCommonGeoScoreCutoff), 0.8);

      await container
          .read(ignoreCommonGeoScoreCutoffProvider.notifier)
          .set(1.5);
      expect(container.read(ignoreCommonGeoScoreCutoffProvider), 1.0);
    });

    test(
      'lastObserverProvider persists shared field-session observer',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        await container.read(lastObserverProvider.notifier).set('Jane Doe');

        expect(container.read(lastObserverProvider), 'Jane Doe');
        expect(prefs.getString(PrefKeys.lastObserver), 'Jane Doe');
      },
    );

    test('lastObserverProvider falls back to legacy survey observer', () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.legacySurveyLastObserver: 'Survey Person',
        PrefKeys.legacyPointCountLastObserver: 'Point Count Person',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(lastObserverProvider), 'Survey Person');
    });

    test(
      'lastObserverProvider falls back to legacy point count observer',
      () async {
        SharedPreferences.setMockInitialValues({
          PrefKeys.legacyPointCountLastObserver: 'Point Count Person',
        });
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        expect(container.read(lastObserverProvider), 'Point Count Person');
      },
    );
  });

  group('Privacy setting relationships', () {
    test('allowing map tiles also allows place-name lookup', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(privacyAllowMapProvider.notifier).set(true);

      expect(container.read(privacyAllowMapProvider), true);
      expect(container.read(privacyAllowReverseGeocodingProvider), true);
      expect(prefs.getBool(PrefKeys.privacyAllowMap), true);
      expect(prefs.getBool(PrefKeys.privacyAllowReverseGeocoding), true);
    });

    test('place-name lookup remains independently revocable', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container.read(privacyAllowMapProvider.notifier).set(true);
      await container
          .read(privacyAllowReverseGeocodingProvider.notifier)
          .set(false);

      expect(container.read(privacyAllowMapProvider), true);
      expect(container.read(privacyAllowReverseGeocodingProvider), false);
      expect(prefs.getBool(PrefKeys.privacyAllowMap), true);
      expect(prefs.getBool(PrefKeys.privacyAllowReverseGeocoding), false);
    });
  });

  group('Settings load persisted values', () {
    test('loads previously saved values', () async {
      SharedPreferences.setMockInitialValues({
        'audio_gain': 1.5,
        'window_duration': 10,
        'color_map': 'magma',
        'include_audio': true,
        'confidence_threshold': 50,
        PrefKeys.pointCountRecordingMode: 'full',
        PrefKeys.clipContext: 1,
        PrefKeys.speciesFilterMode: 'geoAdaptive',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(audioGainProvider), 1.5);
      expect(container.read(windowDurationProvider), 10);
      expect(container.read(colorMapProvider), 'magma');
      expect(container.read(includeAudioProvider), true);
      expect(container.read(confidenceThresholdProvider), 50);
      expect(container.read(pointCountRecordingModeProvider), 'full');
      expect(container.read(clipContextProvider), 1);
      expect(container.read(speciesFilterModeProvider), 'geoAdaptive');
      expect(container.read(recordingModeProvider), 'full');
    });
  });
}
