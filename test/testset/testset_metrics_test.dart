// Unit tests of the test set metrics and report comparison on hand-made
// scores, so the numbers of the evaluation report can be trusted.

import 'package:birdnet_live/features/inference/models/species.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/testset/testset_manifest.dart';
import '../support/testset/testset_metrics.dart';
import '../support/testset/testset_report.dart';

const _labels = [
  Species(
    index: 0,
    scientificName: 'Parus major',
    commonName: 'Great Tit',
    className: 'Aves',
  ),
  Species(
    index: 1,
    scientificName: 'Turdus merula',
    commonName: 'Common Blackbird',
    className: 'Aves',
  ),
  Species(
    index: 2,
    scientificName: 'Phasianus colchicus',
    commonName: 'Common Pheasant',
    className: 'Aves',
  ),
  Species(
    index: 3,
    scientificName: 'Canis familiaris',
    commonName: 'Domestic Dog',
    className: 'Mammalia',
  ),
];

const _soundscape = TestsetFile(
  id: 'ss',
  relativePath: 'audio/ss.flac',
  kind: TestsetKind.soundscape,
  latitude: 52.7,
  longitude: 23.8,
  localStart: null,
  birdSpeciesCount: 2,
  busyness: 'sparse',
);
const _noise = TestsetFile(
  id: 'nz',
  relativePath: 'audio/nz.flac',
  kind: TestsetKind.noise,
  latitude: null,
  longitude: null,
  localStart: null,
  birdSpeciesCount: 0,
  busyness: '',
);

/// One soundscape of three windows with three labels, and one noise clip.
const _testset = Testset(
  directory: '',
  files: [_soundscape, _noise],
  windowSpecies: {
    'ss': [
      {'Parus major', 'Turdus merula'},
      {'Turdus merula'},
      {},
    ],
  },
);
const _labelled = 3;

void main() {
  const testset = _testset;
  const soundscape = _soundscape;
  const noise = _noise;

  TestsetEvaluator evaluator({
    Map<String, double> blacklist = const {},
    Map<String, double>? geoScores,
  }) {
    return TestsetEvaluator(
      TestsetEvalInput(
        testset: testset,
        labels: _labels,
        scoreBlacklist: blacklist,
        confidenceThreshold: 0.35,
        geoThreshold: 0.03,
        files: [
          FileScores(
            file: soundscape,
            geoScores: geoScores,
            windows: [
              // Window 0: Great Tit found, Blackbird missed, Pheasant wrong.
              {0: 0.9, 1: 0.2, 2: 0.6, 3: 0.8},
              // Window 1: Great Tit is not labelled here, but is in the file.
              {0: 0.5},
              const {},
            ],
          ),
          FileScores(
            file: noise,
            geoScores: null,
            windows: [
              {2: 0.7, 3: 0.95},
            ],
          ),
        ],
      ),
    );
  }

  test('counts true and false positives of birds only', () {
    final counts = evaluator().scoreSoundscapes('raw', 0.35);
    expect(counts.tp, 1);
    expect(counts.fp, 2);
    expect(counts.fpSameFile, 1);
    expect(counts.fn, _labelled - 1);
  });

  test('score blacklist applies to every variant but raw', () {
    final e = evaluator(blacklist: {'Common Pheasant': 0.1});
    expect(e.scoreSoundscapes('raw', 0.35).fp, 2);
    expect(e.scoreSoundscapes('off', 0.35).fp, 1);

    final summary = (e.evaluate()['summary']! as Map).cast<String, num>();
    expect(summary['noise.raw.fpWindows'], 1);
    expect(summary['noise.blacklist.fpWindows'], 0);
  });

  test('location filters use the geo-model scores of the file', () {
    final e = evaluator(
      geoScores: {
        'Parus major': 0.95,
        'Turdus merula': 0.9,
        'Phasianus colchicus': 0.0,
      },
    );
    expect(e.scoreSoundscapes('off', 0.35).fp, 2);
    final excluded = e.scoreSoundscapes('geoExclude', 0.35);
    expect(excluded.tp, 1);
    expect(excluded.fp, 1, reason: 'the pheasant is not on the local list');
  });

  test('blacklist section ranks species that fire where none is labelled', () {
    final section = evaluator().blacklist();
    final rows = (section['falsePositiveSpecies']! as List).cast<Map>();
    expect(rows.single['commonName'], 'Common Pheasant');
    expect(rows.single['falseWindows'], 2);
    expect(rows.single['onNoise'], 1);
    expect(rows.single['candidate'], isTrue);
  });

  test('trigger clips measure the blacklist entry of their class', () {
    const trigger = TestsetFile(
      id: 'nz_trigger',
      relativePath: 'audio/nz_trigger.flac',
      kind: TestsetKind.noise,
      latitude: null,
      longitude: null,
      localStart: null,
      birdSpeciesCount: 0,
      busyness: '',
      triggerClass: 'Common Pheasant',
    );
    Map<String, Object> section(Map<String, double> blacklist) =>
        TestsetEvaluator(
          TestsetEvalInput(
            testset: const Testset(
              directory: '',
              files: [trigger],
              windowSpecies: {},
            ),
            labels: _labels,
            scoreBlacklist: blacklist,
            confidenceThreshold: 0.35,
            geoThreshold: 0.03,
            files: [
              FileScores(
                file: trigger,
                geoScores: null,
                windows: [
                  {2: 0.4, 0: 0.9},
                  {2: 0.7},
                ],
              ),
            ],
            pipeline: {
              'off': {
                trigger.id: {'Phasianus colchicus': 0.6},
              },
            },
          ),
        ).triggers();

    final plain = section(const {});
    expect(plain['clips'], 1);
    expect(plain['reportedRaw'], 1);
    expect(plain['reportedWithBlacklist'], 1);
    expect(plain['reportedByPipeline'], {'off': 1});
    final row = (plain['perClip']! as List).single as Map;
    expect(row['maxScore'], 0.7);
    expect(row['sensitivityToSuppress'], 0.7);

    final listed = section(const {'Common Pheasant': 0.4});
    expect(listed['reportedRaw'], 1);
    expect(listed['reportedWithBlacklist'], 0);
  });

  test('average precision rewards ranking labelled birds first', () {
    final ap = evaluator().averagePrecision('raw');
    // Ranked: Great Tit 0.9 (hit), Pheasant 0.6, Great Tit 0.5, Blackbird
    // 0.2 (hit at rank 4).
    expect(ap, closeTo((1 / 1 + 2 / 4) / _labelled, 1e-9));
  });

  test('pipeline section compares species per file', () {
    final e = TestsetEvaluator(
      TestsetEvalInput(
        testset: testset,
        labels: _labels,
        scoreBlacklist: const {},
        files: const [],
        confidenceThreshold: 0.35,
        geoThreshold: 0.03,
        pipeline: {
          'off': {
            soundscape.id: {'Parus major': 0.9, 'Phasianus colchicus': 0.5},
            noise.id: {'Canis familiaris': 0.9},
          },
        },
      ),
    );
    final section = e.pipeline()['off']! as Map<String, Object>;
    final counts = section['soundscapes']! as Map<String, Object>;
    expect(counts['tp'], 1);
    expect(counts['fp'], 1);
    expect(section['noiseBirdSpecies'], 0);
    expect(section['otherClassDetections'], 1);
  });

  group('report comparison', () {
    Map<String, dynamic> report(Map<String, num> summary, {String? model}) => {
      'schema': testsetReportSchema,
      'config': {'audioModel': model ?? 'a.onnx'},
      'summary': summary,
    };

    test('flags a change beyond tolerance in the bad direction only', () {
      final changes = compareSummaries(
        report({'window.raw.f1': 0.60, 'noise.raw.fpWindows': 4, 'x.y': 1}),
        report({'window.raw.f1': 0.55, 'noise.raw.fpWindows': 1, 'x.y': 9}),
      );
      final byKey = {for (final c in changes) c.key: c};
      expect(byKey['window.raw.f1']!.isRegression, isTrue);
      expect(byKey['noise.raw.fpWindows']!.isImprovement, isTrue);
      expect(byKey['x.y']!.isRegression, isFalse);
    });

    test('tolerates small differences between platforms', () {
      final changes = compareSummaries(
        report({'window.raw.f1': 0.60, 'window.raw.fp': 50}),
        report({'window.raw.f1': 0.58, 'window.raw.fp': 57}),
      );
      expect(changes.where((c) => c.isRegression), isEmpty);
    });

    test('a judged metric missing from the run is a regression', () {
      final changes = compareSummaries(
        report({'window.raw.f1': 0.60, 'x.y': 1}),
        report({}),
      );
      final byKey = {for (final c in changes) c.key: c};
      expect(byKey['window.raw.f1']!.isRegression, isTrue);
      expect(byKey['x.y']!.isRegression, isFalse);
    });

    test('number format and key order are not config differences', () {
      Map<String, dynamic> withBlacklist(Map<String, num> blacklist) => {
        'schema': testsetReportSchema,
        'config': {'scoreBlacklist': blacklist},
        'summary': <String, num>{},
      };
      expect(
        configDifferences(
          withBlacklist({'Blue Jay': 1.0, 'Red Fox': 0.5}),
          withBlacklist({'Red Fox': 0.5, 'Blue Jay': 1}),
        ),
        isEmpty,
      );
      expect(
        configDifferences(
          withBlacklist({'Blue Jay': 1.0}),
          withBlacklist({'Blue Jay': 0.9}),
        ),
        ['scoreBlacklist'],
      );
    });

    test('a damaged log block is not a report', () {
      final lines = encodeReportForLog(report({'window.raw.f1': 0.6}));
      expect(decodeReportFromLog('${lines.single}='), isNull);
    });

    test('reports are only comparable with the same models', () {
      expect(configDifferences(report({}), report({})), isEmpty);
      expect(configDifferences(report({}), report({}, model: 'b.onnx')), [
        'audioModel',
      ]);
    });

    test('report survives the log round trip', () {
      final original = report({'window.raw.f1': 0.6});
      final log = encodeReportForLog(original)
          .map((line) => '11-30 12:00:00.000 I/flutter (123): $line')
          .join('\n');
      expect(decodeReportFromLog(log), original);
    });
  });
}
