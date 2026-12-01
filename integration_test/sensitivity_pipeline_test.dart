// =============================================================================
// Sensitivity through the inference pipeline — Integration Test
// =============================================================================
//
// Checks on the real audio model that the sensitivity a session is started
// with, and the per-label sensitivity of the score blacklist, arrive in the
// detections exactly as `PostProcessor.applySensitivity` defines them:
//
// 1. Without temporal pooling, every detection's confidence is the raw model
//    score shifted by the session sensitivity plus the label's own offset,
//    for labels on the blacklist and labels that are not.
// 2. With each pooling mode, raising the sensitivity never removes a species
//    and lowering it never adds one.
//
// Every mode (Live Mode, Point Count, Survey, ARU Mode, File Analysis, Batch
// Analysis) runs inference through `InferenceIsolate`, which is what this
// test drives.
//
// It reads the bundled model and three files of the test set and writes
// nothing into the app's data. Unpack and push the test set as for
// `testset_eval_test.dart` (docs/developer/test-set.md).
//
// Desktop (from the repository root):
//   flutter test integration_test/sensitivity_pipeline_test.dart -d windows \
//     --dart-define=TEST_FIXTURES_DIR=<repo>/assets/test_fixtures
// =============================================================================

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:birdnet_live/core/services/asset_pack_service.dart';
import 'package:birdnet_live/features/inference/classifier_model.dart';
import 'package:birdnet_live/features/inference/inference_isolate.dart';
import 'package:birdnet_live/features/inference/label_parser.dart';
import 'package:birdnet_live/features/inference/model_config.dart';
import 'package:birdnet_live/features/inference/post_processor.dart';
import 'package:birdnet_live/features/inference/score_blacklist.dart';
import 'package:birdnet_live/features/recording/audio_decoder.dart';

const _fixtureDir = String.fromEnvironment(
  'TEST_FIXTURES_DIR',
  defaultValue: '/data/local/tmp/test_fixtures',
);
const _testsetDir = '$_fixtureDir/birdnet_live_testset_v1';

/// A soundscape with many species, and two clips in which a label of the
/// score blacklist scores high.
const _files = [
  'audio/ss09_north_europe_dawn.flac',
  'audio/nz52_app_western_barn_owl_trigger_fp.flac',
  'audio/nz32_app_blue_jay_trigger_fp.flac',
];

/// The range of the sensitivity setting, and its neutral value.
const _sensitivities = [0.5, 0.75, 1.0, 1.25, 1.5];

const _poolingModes = ['off', 'avg', 'max', 'lme', 'adaptive_lme_peak'];

/// Detections below this are not compared; far below any usable threshold.
const _floor = 0.05;

const _windowSeconds = 3;
const _batchSize = 4;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sensitivity reaches the detections of every pooling mode', (
    tester,
  ) async {
    expect(
      File('$_testsetDir/${_files.first}').existsSync(),
      isTrue,
      reason:
          'Test set not found in $_testsetDir. Run '
          '`dart tools/testset_report.dart unpack`, then push '
          'assets/test_fixtures to the device or set TEST_FIXTURES_DIR.',
    );

    final configMap = jsonDecode(
      await rootBundle.loadString('assets/models/model_config.json'),
    ) as Map<String, dynamic>;
    final config = ModelConfig.fromJson(
      configMap['audioModel'] as Map<String, dynamic>,
    );
    final labelsCsv = await rootBundle.loadString(
      'assets/models/${config.labels.file}',
    );
    final labels = LabelParser.parse(labelsCsv, config: config.labels);
    final blacklistJson = await rootBundle.loadString(
      'assets/models/${config.scoreBlacklistFile}',
    );
    final biases = ScoreBlacklist.buildBiasVector(
      labels: labels,
      sensitivities: ScoreBlacklist.parse(blacklistJson),
    );
    expect(biases.where((b) => b != 0.0), isNotEmpty);

    final modelPath = await AssetPackService.resolveModelPath(
      fileName: config.onnx.modelFile,
      version: config.version,
    );
    final windowSamples = config.audio.sampleRate * _windowSeconds;

    // --- Audio and raw model scores -----------------------------------------
    final windowsByFile = <String, List<Float32List>>{};
    for (final file in _files) {
      final audio = await AudioDecoder.decodeFile('$_testsetDir/$file');
      windowsByFile[file] = [
        for (var w = 0; w < audio.totalSamples ~/ windowSamples; w++)
          audio.readFloat32(w * windowSamples, windowSamples),
      ];
      expect(windowsByFile[file], isNotEmpty, reason: file);
    }

    final model = ClassifierModel();
    await model.loadModelFromFile(
      modelPath,
      inputName: config.onnx.inputName,
      predictionsName: config.onnx.predictionsName,
      embeddingsName: config.onnx.embeddingsName,
    );
    final rawByFile = <String, List<List<double>>>{};
    for (final file in _files) {
      final windows = windowsByFile[file]!;
      final raw = <List<double>>[];
      for (var start = 0; start < windows.length; start += _batchSize) {
        final outputs = await model.predictBatch(
          windows.sublist(start, (start + _batchSize).clamp(0, windows.length)),
          windowSamples: windowSamples,
        );
        raw.addAll([for (final output in outputs) output.predictions]);
      }
      rawByFile[file] = raw;
    }
    await model.dispose();

    // --- The pipeline every mode uses ---------------------------------------
    final isolate = InferenceIsolate();
    await isolate.start(
      modelFilePath: modelPath,
      labelsCsv: labelsCsv,
      config: config,
      scoreBlacklistJson: blacklistJson,
    );
    addTearDown(isolate.stop);

    Future<List<Map<int, double>>> run(
      String file,
      double sensitivity, {
      required bool pooling,
      required double threshold,
    }) async {
      final windows = windowsByFile[file]!;
      final start = DateTime(2000);
      isolate.resetPooling();
      final result = <Map<int, double>>[];
      for (var from = 0; from < windows.length; from += _batchSize) {
        final to = (from + _batchSize).clamp(0, windows.length);
        final batches = await isolate.inferBatch(
          windows.sublist(from, to),
          windowSeconds: _windowSeconds,
          sensitivity: sensitivity,
          confidenceThreshold: threshold,
          topK: labels.length,
          useTemporalPooling: pooling,
          timestamps: [
            for (var w = from; w < to; w++)
              start.add(Duration(seconds: w * _windowSeconds)),
          ],
        );
        result.addAll([
          for (final detections in batches)
            {for (final d in detections) d.species.index: d.confidence},
        ]);
      }
      return result;
    }

    // --- 1. Exact scores without pooling ------------------------------------
    var compared = 0;
    var comparedListed = 0;
    for (final file in _files) {
      final raw = rawByFile[file]!;
      for (final sensitivity in _sensitivities) {
        final detected = await run(
          file,
          sensitivity,
          pooling: false,
          threshold: _floor,
        );
        expect(detected, hasLength(raw.length));
        for (var w = 0; w < raw.length; w++) {
          final expected = <int, double>{};
          for (var i = 0; i < raw[w].length; i++) {
            final score = PostProcessor.applySensitivity(
              raw[w][i],
              sensitivity,
              classBias: biases[i],
            );
            // Leave out scores so close to the floor that the two model
            // runs may land on different sides of it.
            if (score >= _floor * 1.1) expected[i] = score;
          }
          for (final entry in expected.entries) {
            final where =
                '$file window $w ${labels[entry.key].commonName} '
                'at sensitivity $sensitivity';
            expect(detected[w], contains(entry.key), reason: where);
            expect(
              detected[w][entry.key],
              closeTo(entry.value, 2e-3),
              reason: where,
            );
            compared++;
            if (biases[entry.key] != 0.0) comparedListed++;
          }
          // Nothing clearly above the floor that the raw scores do not
          // account for.
          for (final entry in detected[w].entries) {
            if (entry.value >= _floor * 1.2) {
              expect(
                expected,
                contains(entry.key),
                reason:
                    '$file window $w: unexpected '
                    '${labels[entry.key].commonName} ${entry.value}',
              );
            }
          }
        }
      }
    }
    debugPrint(
      '[sensitivity] $compared scores match, $comparedListed of them for '
      'labels on the score blacklist',
    );
    expect(compared, greaterThan(100));
    expect(
      comparedListed,
      greaterThan(0),
      reason: 'No blacklisted label was exercised.',
    );

    // --- 2. Every pooling mode: more sensitivity, never fewer species -------
    final threshold = config.inference.defaultConfidenceThreshold;
    for (final mode in _poolingModes) {
      isolate.setPoolingMode(mode);
      for (final file in _files) {
        Set<int>? previous;
        final counts = <int>[];
        for (final sensitivity in _sensitivities) {
          final detected = await run(
            file,
            sensitivity,
            pooling: true,
            threshold: threshold,
          );
          final species = {for (final window in detected) ...window.keys};
          for (final window in detected) {
            for (final confidence in window.values) {
              expect(confidence, inInclusiveRange(threshold, 1.0));
            }
          }
          if (previous != null) {
            expect(
              species,
              containsAll(previous),
              reason:
                  '$mode, $file: a species was lost when the sensitivity '
                  'went up to $sensitivity',
            );
          }
          previous = species;
          counts.add(species.length);
        }
        debugPrint('[sensitivity] $mode ${file.split('/').last}: $counts');
        if (file == _files.first) {
          expect(
            counts.last,
            greaterThan(counts.first),
            reason: '$mode: the sensitivity has no effect on $file',
          );
        }
      }
    }
    isolate.setPoolingMode(null);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
