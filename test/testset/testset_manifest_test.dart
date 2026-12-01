// Checks that the BirdNET Live test set in the repository is intact and still
// fits the shipped models, without running a model. The evaluation itself is
// integration_test/testset_eval_test.dart.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/testset/testset_archive.dart';
import '../support/testset/testset_manifest.dart';
import '../support/testset/testset_report.dart';

void main() {
  late Testset testset;
  late Map<String, dynamic> modelConfig;
  // Set in a checkout without `git lfs pull` (CI): the zip is a pointer.
  String? missing;

  setUpAll(() async {
    final directory = await ensureTestsetUnpacked();
    if (directory == null) {
      missing = '$testsetZipPath is not checked out (git lfs pull)';
    } else {
      testset = await Testset.load(directory);
    }
    modelConfig = jsonDecode(
      File('assets/models/model_config.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  });

  test('lists 18 soundscapes and 58 noise clips', () {
    if (missing != null) return markTestSkipped(missing!);
    expect(testset.soundscapes, hasLength(18));
    expect(testset.noiseClips, hasLength(58));
    expect(
      testset.noiseClips.where((f) => f.triggerClass != null),
      hasLength(37),
    );
    for (final file in testset.soundscapes) {
      expect(testset.windowSpecies[file.id], hasLength(20), reason: file.id);
      expect(
        testset.speciesInFile(file),
        hasLength(file.birdSpeciesCount),
        reason: file.id,
      );
    }
    for (final file in testset.noiseClips) {
      expect(testset.speciesInFile(file), isEmpty, reason: file.id);
    }
  });

  test('files match SHA256SUMS', () async {
    if (missing != null) return markTestSkipped(missing!);
    for (final entry in testset.checksums.entries) {
      final file = File('${testset.directory}/${entry.key}');
      expect(file.existsSync(), isTrue, reason: '${entry.key} is missing');
      expect(
        sha256.convert(await file.readAsBytes()).toString(),
        entry.value,
        reason: '${entry.key} differs from SHA256SUMS',
      );
    }
    for (final file in testset.files) {
      expect(testset.checksums, contains(file.relativePath));
    }
  });

  test('windows_3s.csv agrees with the label files', () async {
    if (missing != null) return markTestSkipped(missing!);
    for (final file in testset.soundscapes) {
      final windows = List.generate(20, (_) => <String>{});
      final labels = parseCsv(
        await File('${testset.directory}/labels/${file.id}.csv').readAsString(),
      );
      for (final row in labels) {
        if (row['is_bird'] != 'True') continue;
        final start = double.parse(row['start_s']!);
        final end = double.parse(row['end_s']!);
        for (var w = 0; w < windows.length; w++) {
          final from = w * testsetWindowSeconds;
          if (start < from + testsetWindowSeconds && end > from) {
            windows[w].add(row['scientific_name']!);
          }
        }
      }
      expect(testset.windowSpecies[file.id], windows, reason: file.id);
    }
  });

  test('every labelled species is a class of the shipped audio model', () {
    if (missing != null) return markTestSkipped(missing!);
    final audio = modelConfig['audioModel'] as Map<String, dynamic>;
    final labels = audio['labels'] as Map<String, dynamic>;
    final columns = labels['columns'] as Map<String, dynamic>;
    final lines = File('assets/models/${labels['file']}')
        .readAsLinesSync()
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final header = lines.first
        .replaceFirst('﻿', '')
        .split(labels['delimiter'] as String);
    final nameColumn = header.indexOf(columns['scientificName'] as String);
    final modelSpecies = {
      for (final line in lines.skip(1))
        line.split(labels['delimiter'] as String)[nameColumn],
    };
    final labelled = {
      for (final file in testset.soundscapes) ...testset.speciesInFile(file),
    };
    // A model or taxonomy update that renames or drops one of these lowers
    // recall on the test set for a reason that is not the model's hearing.
    expect(labelled.difference(modelSpecies), isEmpty);
  });

  test('baseline was recorded with the shipped models and tuning', () {
    final baselineFile = File(testsetBaselinePath);
    expect(
      baselineFile.existsSync(),
      isTrue,
      reason: 'Run the test set evaluation and accept its report.',
    );
    final baseline =
        jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>;
    final audio = modelConfig['audioModel'] as Map<String, dynamic>;
    final geo = modelConfig['geoModel'] as Map<String, dynamic>;
    final inference = audio['inference'] as Map<String, dynamic>;
    final blacklistFile = audio['scoreBlacklistFile'] as String?;
    final shipped = {
      'schema': testsetReportSchema,
      'config': {
        'testset': testsetName,
        // Without the zip (CI) the content cannot be checked.
        'testsetFingerprint': missing == null
            ? testset.fingerprint
            : (baseline['config'] as Map)['testsetFingerprint'],
        'audioModel': (audio['onnx'] as Map)['modelFile'],
        'audioModelVersion': audio['version'],
        'geoModel': geo['modelFile'],
        'geoModelVersion': geo['version'],
        'confidenceThreshold': inference['defaultConfidenceThreshold'],
        'geoThreshold': geo['defaultThreshold'],
        'pooling': inference['temporalPooling'],
        'scoreBlacklist': blacklistFile == null
            ? <String, dynamic>{}
            : jsonDecode(
                File('assets/models/$blacklistFile').readAsStringSync(),
              ),
      },
    };
    expect(
      configDifferences(baseline, shipped),
      isEmpty,
      reason:
          'The models or their tuning changed since the baseline was '
          'recorded. Run integration_test/testset_eval_test.dart, review the '
          'change with `dart tools/testset_report.dart compare`, and record '
          'it with `dart tools/testset_report.dart accept` '
          '(docs/developer/test-set.md).',
    );
  });
}
