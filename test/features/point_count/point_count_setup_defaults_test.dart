import 'package:birdnet_live/core/constants/app_constants.dart';
import 'package:birdnet_live/features/audio/audio_providers.dart';
import 'package:birdnet_live/features/point_count/point_count_setup_screen.dart';
import 'package:birdnet_live/l10n/app_localizations.dart';
import 'package:birdnet_live/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  /// Opens the wizard on a phone with only [stored] saved and moves on to the
  /// analysis settings.
  Future<void> openAnalysisSettings(
    WidgetTester tester, [
    Map<String, Object> stored = const {},
  ]) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // GPS off keeps the first step from asking the platform for a location.
    SharedPreferences.setMockInitialValues({PrefKeys.useGps: false, ...stored});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // There is no recorder to list microphones from.
          inputDevicesProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PointCountSetupScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(PointCountSetupScreen)),
    )!;
    await tester.tap(find.text(l10n.pointCountNext));
    await tester.pumpAndSettle();
  }

  Set<String> recordingMode(WidgetTester tester) => tester
      .widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>))
      .selected;

  String? speciesFilter(WidgetTester tester) => tester
      .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
      .value;

  Finder clipContext(int seconds) => find.byWidgetPredicate(
    (widget) => widget is Slider && widget.label == '±${seconds}s',
  );

  testWidgets('a new Point Count starts from the default analysis settings', (
    tester,
  ) async {
    await openAnalysisSettings(tester);

    expect(recordingMode(tester), {'detections'});
    expect(clipContext(2), findsOneWidget);
    expect(find.text('1.00 Hz'), findsOneWidget);
    expect(find.text('35%'), findsOneWidget);
    expect(find.text('1.0'), findsOneWidget);
    expect(speciesFilter(tester), 'geoExclude');
  });

  testWidgets('settings the user chose win over the defaults', (tester) async {
    await openAnalysisSettings(tester, {
      PrefKeys.pointCountRecordingMode: 'detections',
      PrefKeys.clipContext: 1,
      PrefKeys.speciesFilterMode: 'geoAdaptive',
    });

    expect(clipContext(1), findsOneWidget);
    expect(speciesFilter(tester), 'geoAdaptive');
  });

  testWidgets('a stored full recording stays selected', (tester) async {
    await openAnalysisSettings(tester, {
      PrefKeys.pointCountRecordingMode: 'full',
    });

    expect(recordingMode(tester), {'full'});
    expect(clipContext(2), findsNothing);
  });
}
