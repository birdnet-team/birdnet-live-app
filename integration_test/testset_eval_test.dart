// =============================================================================
// Test Set Evaluation — Integration Test
// =============================================================================
//
// Runs both shipped models over the BirdNET Live test set (unpacked from
// assets/test_fixtures/birdnet_live_testset_v1.zip: 18 labelled one-minute
// soundscapes and 58 noise clips without birds) and writes an evaluation
// report: detection quality per 3 s window, how well scores are calibrated,
// what the geo-model says about the species that were recorded, which species
// fire where no bird is labelled (evidence for the score blacklist), and what
// the full pipeline reports per file with default settings.
//
// The report is compared with the committed baseline
// (test/fixtures/testset_v1_baseline.json); the test fails when a headline
// number is worse than the baseline by more than its tolerance. See
// docs/developer/test-set.md.
//
// The test reads the bundled models and the fixture files. It writes nothing
// into the app's data, so it may run on a phone that carries real Sessions
// when installed as described in AGENTS.md (Device Testing).
//
// Unpack the test set first: dart tools/testset_report.dart unpack
//
// Desktop (from the repository root):
//   flutter test integration_test/testset_eval_test.dart -d windows \
//     --dart-define=TEST_FIXTURES_DIR=<repo>/assets/test_fixtures \
//     --dart-define=TESTSET_REPORT_PATH=<repo>/build/testset/report.json
//
// Device: push assets/test_fixtures to /data/local/tmp/test_fixtures first.
// The report is also printed on TESTSET_REPORT lines; read it back with
//   dart tools/testset_report.dart logcat <logcat.txt> <report.json>
// =============================================================================

import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:birdnet_live/core/services/asset_pack_service.dart';
import 'package:birdnet_live/features/inference/classifier_model.dart';
import 'package:birdnet_live/features/inference/geo_model.dart';
import 'package:birdnet_live/features/inference/inference_isolate.dart';
import 'package:birdnet_live/features/inference/label_parser.dart';
import 'package:birdnet_live/features/inference/model_config.dart';
import 'package:birdnet_live/features/inference/models/detection.dart';
import 'package:birdnet_live/features/inference/models/species.dart';
import 'package:birdnet_live/features/inference/score_blacklist.dart';
import 'package:birdnet_live/features/inference/species_filter.dart';
import 'package:birdnet_live/features/recording/audio_decoder.dart';

import '../test/support/testset/testset_manifest.dart';
import '../test/support/testset/testset_metrics.dart';
import '../test/support/testset/testset_report.dart';

const _fixtureDir = String.fromEnvironment(
  'TEST_FIXTURES_DIR',
  defaultValue: '/data/local/tmp/test_fixtures',
);
const _reportPath = String.fromEnvironment('TESTSET_REPORT_PATH');

/// A candidate score blacklist file to evaluate in place of the shipped one.
/// The run then differs from the baseline by setup, so it is for reading with
/// `tools/testset_report.dart compare`, not for passing.
const _blacklistOverridePath = String.fromEnvironment('TESTSET_BLACKLIST_PATH');

/// Windows per native model call, as in File Analysis.
const _batchSize = 4;

/// Location filters the full pipeline is run with: the app default, the
/// adaptive one, and none.
const _pipelineModes = {
  'geoExclude': SpeciesFilterMode.geoExclude,
  'geoAdaptive': SpeciesFilterMode.geoAdaptive,
  'off': SpeciesFilterMode.off,
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('models on the BirdNET Live test set', (tester) async {
    // --- Test set -----------------------------------------------------------
    final directory = '$_fixtureDir/$testsetName';
    expect(
      File('$directory/metadata.csv').existsSync(),
      isTrue,
      reason:
          'Test set not found in $directory. Run `git lfs pull` and '
          '`dart tools/testset_report.dart unpack`, then push '
          'assets/test_fixtures to the device or set TEST_FIXTURES_DIR.',
    );
    final testset = await Testset.load(directory);

    // --- Config, labels, blacklist ------------------------------------------
    final configMap = jsonDecode(
      await rootBundle.loadString('assets/models/model_config.json'),
    ) as Map<String, dynamic>;
    final audioConfig = configMap['audioModel'] as Map<String, dynamic>;
    final geoConfig = configMap['geoModel'] as Map<String, dynamic>;
    final config = ModelConfig.fromJson(audioConfig);
    final labelsCsv = await rootBundle.loadString(
      'assets/models/${config.labels.file}',
    );
    final labels = LabelParser.parse(labelsCsv, config: config.labels);
    final blacklistJson = _blacklistOverridePath.isNotEmpty
        ? await File(_blacklistOverridePath).readAsString()
        : config.scoreBlacklistFile == null
        ? null
        : await rootBundle.loadString(
            'assets/models/${config.scoreBlacklistFile}',
          );
    final blacklist = blacklistJson == null
        ? const <String, double>{}
        : ScoreBlacklist.parse(blacklistJson);
    final threshold = config.inference.defaultConfidenceThreshold;
    final geoThreshold = (geoConfig['defaultThreshold'] as num).toDouble();
    final sampleRate = config.audio.sampleRate;
    final windowSamples = sampleRate * testsetWindowSeconds;

    // The app's own lookup: on Android the already extracted model copy.
    final audioModelPath = await AssetPackService.resolveModelPath(
      fileName: config.onnx.modelFile,
      version: config.version,
    );
    final geoModelPath = await AssetPackService.resolveModelPath(
      fileName: geoConfig['modelFile'] as String,
      version: geoConfig['version'] as String,
    );

    // --- Decode every file into 3 s windows ---------------------------------
    final windowsByFile = <String, List<Float32List>>{};
    for (final file in testset.files) {
      final path = testset.pathOf(file);
      final audio = await AudioDecoder.decodeFile(path);
      expect(audio.sampleRate, sampleRate, reason: file.id);
      // Full windows, plus the zero-padded rest when it is a second or more,
      // so that clips shorter than one window are scored too.
      final full = audio.totalSamples ~/ windowSamples;
      final rest = audio.totalSamples - full * windowSamples;
      final count = full + (rest >= sampleRate || full == 0 ? 1 : 0);
      windowsByFile[file.id] = [
        for (var w = 0; w < count; w++)
          audio.readFloat32(w * windowSamples, windowSamples),
      ];
      if (file.kind == TestsetKind.soundscape) {
        expect(
          count,
          testset.windowSpecies[file.id]!.length,
          reason: '${file.id}: audio length does not match windows_3s.csv',
        );
      }
    }
    final totalWindows = windowsByFile.values.fold<int>(
      0,
      (sum, windows) => sum + windows.length,
    );
    debugPrint(
      '[testset] ${testset.files.length} files, $totalWindows windows',
    );

    // --- Geo-model: scores for every file with a place and a date -----------
    final geoModel = GeoModel()
      ..loadLabels(
        await rootBundle.loadString('assets/models/${geoConfig['labelsFile']}'),
      );
    await geoModel.loadModel(
      geoModelPath,
      inputName: geoConfig['inputName'] as String,
      outputName: geoConfig['outputName'] as String,
    );
    final geoSpeciesNames = {
      for (final label in geoModel.labels) label.scientificName,
    };
    final geoScoresByFile = <String, Map<String, double>>{};
    for (final file in testset.files) {
      if (!file.hasGeoContext) continue;
      geoScoresByFile[file.id] = await geoModel.predict(
        latitude: file.latitude!,
        longitude: file.longitude!,
        week: GeoModel.dateTimeToWeek(file.localStart!),
      );
    }
    await geoModel.dispose();

    // --- Audio model: raw scores per window ---------------------------------
    final model = ClassifierModel();
    await model.loadModelFromFile(
      audioModelPath,
      inputName: config.onnx.inputName,
      predictionsName: config.onnx.predictionsName,
      embeddingsName: config.onnx.embeddingsName,
    );
    final stopwatch = Stopwatch()..start();
    final fileScores = <FileScores>[];
    for (final file in testset.files) {
      final windows = windowsByFile[file.id]!;
      final sparse = <Map<int, double>>[];
      for (var start = 0; start < windows.length; start += _batchSize) {
        final batch = windows.sublist(
          start,
          (start + _batchSize).clamp(0, windows.length),
        );
        final outputs = await model.predictBatch(
          batch,
          windowSamples: windowSamples,
        );
        for (final output in outputs) {
          expect(output.predictions.length, labels.length);
          sparse.add({
            for (var i = 0; i < output.predictions.length; i++)
              if (output.predictions[i] >= testsetScoreFloor)
                i: output.predictions[i],
          });
        }
      }
      fileScores.add(
        FileScores(
          file: file,
          windows: sparse,
          geoScores: geoScoresByFile[file.id],
        ),
      );
    }
    stopwatch.stop();
    await model.dispose();
    final audioSeconds = totalWindows * testsetWindowSeconds;
    final realTimeFactor = audioSeconds / (stopwatch.elapsedMilliseconds / 1e3);
    debugPrint(
      '[testset] raw scores: $audioSeconds s of audio in '
      '${stopwatch.elapsedMilliseconds} ms '
      '(${realTimeFactor.toStringAsFixed(1)}x real time)',
    );

    // --- Full pipeline with default settings --------------------------------
    // The same calls File Analysis makes: batched inference with temporal
    // pooling and the score blacklist, then the location filter.
    final isolate = InferenceIsolate();
    await isolate.start(
      modelFilePath: audioModelPath,
      labelsCsv: labelsCsv,
      config: config,
      scoreBlacklistJson: blacklistJson,
    );
    final pipeline = {
      for (final mode in _pipelineModes.keys)
        mode: <String, Map<String, double>>{},
    };
    final recordingStart = DateTime(2000);
    for (final file in testset.files) {
      final windows = windowsByFile[file.id]!;
      final geoScores = geoScoresByFile[file.id];
      for (final mode in pipeline.keys) {
        pipeline[mode]![file.id] = {};
      }
      isolate.resetPooling();
      for (var start = 0; start < windows.length; start += _batchSize) {
        final end = (start + _batchSize).clamp(0, windows.length);
        final batches = await isolate.inferBatch(
          windows.sublist(start, end),
          windowSeconds: testsetWindowSeconds,
          sensitivity: config.inference.defaultSensitivity,
          confidenceThreshold: threshold,
          timestamps: [
            for (var w = start; w < end; w++)
              recordingStart.add(Duration(seconds: w * testsetWindowSeconds)),
          ],
        );
        for (final detections in batches) {
          for (final mode in _pipelineModes.entries) {
            final kept = SpeciesFilter.restrictToGeoModelSpecies(
              SpeciesFilter.apply(
                detections: detections,
                mode: mode.value,
                geoScores: geoScores,
                geoThreshold: geoThreshold,
                confidenceThreshold: threshold,
              ),
              geoSpeciesNames,
            );
            final found = pipeline[mode.key]![file.id]!;
            for (final Detection d in kept) {
              final name = d.species.scientificName;
              if (d.confidence > (found[name] ?? 0)) found[name] = d.confidence;
            }
          }
        }
      }
    }
    await isolate.stop();

    // --- Report -------------------------------------------------------------
    final evaluation = TestsetEvaluator(
      TestsetEvalInput(
        testset: testset,
        labels: labels,
        scoreBlacklist: blacklist,
        files: fileScores,
        confidenceThreshold: threshold,
        geoThreshold: geoThreshold,
        pipeline: pipeline,
      ),
    ).evaluate();
    final report = <String, Object?>{
      'schema': testsetReportSchema,
      'config': {
        'testset': testsetName,
        'testsetFingerprint': testset.fingerprint,
        'audioModel': config.onnx.modelFile,
        'audioModelVersion': config.version,
        'geoModel': geoConfig['modelFile'],
        'geoModelVersion': geoConfig['version'],
        'confidenceThreshold': threshold,
        'geoThreshold': geoThreshold,
        'pooling': (audioConfig['inference'] as Map)['temporalPooling'],
        'scoreBlacklist': blacklist,
      },
      'environment': {
        'platform': Platform.operatingSystem,
        'abi': Abi.current().toString(),
        'realTimeFactor': double.parse(realTimeFactor.toStringAsFixed(1)),
      },
      'files': testset.files.length,
      'windows': totalWindows,
      ...evaluation,
    };

    final summary = (report['summary']! as Map).cast<String, num>();
    for (final key in summary.keys.toList()..sort()) {
      debugPrint('[testset] $key = ${summary[key]}');
    }
    if (_reportPath.isNotEmpty) {
      final file = File(_reportPath);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        '${const JsonEncoder.withIndent('  ').convert(report)}\n',
      );
      debugPrint('[testset] report written to $_reportPath');
    }
    // One line at a time, so no log line is long enough to be cut.
    for (final line in encodeReportForLog(report)) {
      // ignore: avoid_print
      print(line);
    }

    // --- Checks that hold for any model -------------------------------------
    final labelledSpecies = {
      for (final file in testset.soundscapes) ...testset.speciesInFile(file),
    };
    final modelSpecies = {for (final Species l in labels) l.scientificName};
    expect(
      labelledSpecies.difference(modelSpecies),
      isEmpty,
      reason:
          'Labelled species the audio model has no class for. Rename them in '
          'the report or accept the lower recall knowingly.',
    );
    expect(
      summary['window.ap.raw']!,
      greaterThan(0.2),
      reason:
          'The audio model barely ranks labelled birds above the rest; '
          'inference or decoding is broken.',
    );
    expect(
      summary['pipeline.off.recall']!,
      greaterThan(0.2),
      reason: 'The full pipeline finds almost none of the labelled species.',
    );

    // --- Regression against the baseline ------------------------------------
    final baselineJson = await _readBaseline();
    if (baselineJson == null) {
      fail(
        'No baseline to compare with. On a device, push '
        '$testsetBaselinePath next to the fixtures.',
      );
    }
    final baseline = jsonDecode(baselineJson) as Map<String, dynamic>;
    final current = jsonDecode(jsonEncode(report)) as Map<String, dynamic>;
    final differences = configDifferences(baseline, current);
    expect(
      differences,
      isEmpty,
      reason:
          'The baseline was recorded with different '
          '${differences.join(', ')}. Review this run with '
          '`dart tools/testset_report.dart compare`, then record it as the '
          'new baseline with `dart tools/testset_report.dart accept`.',
    );
    final changes = compareSummaries(baseline, current);
    debugPrint(renderComparison(changes));
    expect(
      [
        for (final change in changes)
          if (change.isRegression)
            '${change.key}: ${change.baseline} -> ${change.current}',
      ],
      isEmpty,
      reason:
          'Worse than the baseline beyond tolerance. If the change is '
          'intended, record a new baseline with '
          '`dart tools/testset_report.dart accept`.',
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}

/// The committed baseline: pushed next to the fixtures for device runs, read
/// from the checkout on desktop.
Future<String?> _readBaseline() async {
  for (final path in [
    '$_fixtureDir/${testsetBaselinePath.split('/').last}',
    '$_fixtureDir/../../$testsetBaselinePath',
    testsetBaselinePath,
  ]) {
    final file = File(path);
    if (file.existsSync()) return file.readAsString();
  }
  return null;
}
