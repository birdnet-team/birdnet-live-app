// =============================================================================
// Score Blacklist Tests
// =============================================================================
//
// Verifies the internal model-tuning JSON that maps English common names to
// a per-label sensitivity for known false-positive labels.
// =============================================================================

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:birdnet_live/features/inference/label_parser.dart';
import 'package:birdnet_live/features/inference/model_config.dart';
import 'package:birdnet_live/features/inference/models/species.dart';
import 'package:birdnet_live/features/inference/post_processor.dart';
import 'package:birdnet_live/features/inference/score_blacklist.dart';
import 'package:flutter_test/flutter_test.dart';

List<Species> _labels() => const [
  Species(
    index: 0,
    scientificName: 'Turdus merula',
    commonName: 'Common Blackbird',
    className: 'Aves',
  ),
  Species(
    index: 1,
    scientificName: 'Vulpes vulpes',
    commonName: 'Red Fox',
    className: 'Mammalia',
  ),
  Species(
    index: 2,
    scientificName: 'Parus major',
    commonName: 'Great Tit',
    className: 'Aves',
  ),
];

void main() {
  group('ScoreBlacklist.parse', () {
    test('parses common-name sensitivities', () {
      final sensitivities = ScoreBlacklist.parse('{"Red Fox": 0.5}');

      expect(sensitivities, {'Red Fox': 0.5});
    });

    test('empty content is a no-op', () {
      expect(ScoreBlacklist.parse('  '), isEmpty);
    });

    test('rejects non-object JSON', () {
      expect(
        () => ScoreBlacklist.parse('["Red Fox", 0.5]'),
        throwsFormatException,
      );
    });

    test('rejects non-numeric sensitivities', () {
      expect(
        () => ScoreBlacklist.parse('{"Red Fox": "0.5"}'),
        throwsFormatException,
      );
    });

    test('rejects sensitivities outside the blacklist range', () {
      expect(
        () => ScoreBlacklist.parse('{"Red Fox": 1.2}'),
        throwsFormatException,
      );
      expect(
        () => ScoreBlacklist.parse('{"Red Fox": -0.1}'),
        throwsFormatException,
      );
    });
  });

  group('ScoreBlacklist.buildBiasVector', () {
    test('builds a dense vector of logit offsets aligned with labels', () {
      final biases = ScoreBlacklist.buildBiasVector(
        labels: _labels(),
        sensitivities: {'Red Fox': 0.5},
      );

      expect(biases, [0.0, -2.5, 0.0]);
    });

    test('a sensitivity of 1.0 leaves the label unchanged', () {
      final biases = ScoreBlacklist.buildBiasVector(
        labels: _labels(),
        sensitivities: {'Red Fox': 1.0},
      );

      // Nothing to do, so no vector: the fast path of an empty blacklist.
      expect(biases, isEmpty);
      expect(
        PostProcessor.applySensitivityAll(
          [0.7, 0.8, 0.9],
          1.0,
          classBiases: biases,
        ),
        [0.7, 0.8, 0.9],
      );
    });

    test(
      'matches model-label English names before localized display names',
      () {
        const labels = [
          Species(
            index: 0,
            scientificName: 'Cygnus olor',
            commonName: 'Mute Swan',
            className: 'Aves',
          ),
        ];
        const localizedDisplayNames = {'Cygnus olor': 'Hoeckerschwan'};

        final biases = ScoreBlacklist.buildBiasVector(
          labels: labels,
          sensitivities: {'Mute Swan': 0.5},
        );
        final adjusted = PostProcessor.applySensitivityAll(
          [0.8],
          1.0,
          classBiases: biases,
        );

        expect(
          localizedDisplayNames[labels.single.scientificName],
          isNot('Mute Swan'),
        );
        expect(
          adjusted.single,
          closeTo(PostProcessor.applySensitivity(0.8, 0.5), 1e-12),
        );
      },
    );

    test('empty blacklist returns an empty no-op vector', () {
      final biases = ScoreBlacklist.buildBiasVector(
        labels: _labels(),
        sensitivities: const {},
      );

      expect(biases, isEmpty);
    });

    test('rejects unknown label names', () {
      expect(
        () => ScoreBlacklist.buildBiasVector(
          labels: _labels(),
          sensitivities: {'Not In This Model': 0.5},
        ),
        throwsFormatException,
      );
    });
  });

  group('Per-label sensitivity', () {
    List<double> adjust(List<double> scores, {double sensitivity = 1.0}) =>
        PostProcessor.applySensitivityAll(
          scores,
          sensitivity,
          classBiases: ScoreBlacklist.buildBiasVector(
            labels: _labels(),
            sensitivities: {'Red Fox': 0.7},
          ),
        );

    test('changes only the listed label', () {
      final adjusted = adjust([0.7, 0.8, 0.9]);

      expect(adjusted[0], 0.7);
      expect(adjusted[1], lessThan(0.8));
      expect(adjusted[2], 0.9);
    });

    test('is the same shift as the user-facing sensitivity', () {
      for (final p in [0.05, 0.35, 0.6, 0.95]) {
        expect(
          adjust([0.5, p, 0.5])[1],
          closeTo(PostProcessor.applySensitivity(p, 0.7), 1e-12),
        );
      }
    });

    test('adds to the sensitivity the user chose', () {
      // 0.7 for the label and 1.2 for everything: -1.5 + 1.0 in logit space.
      final adjusted = adjust([0.6, 0.6, 0.6], sensitivity: 1.2);

      expect(
        adjusted[0],
        closeTo(PostProcessor.applySensitivity(0.6, 1.2), 1e-12),
      );
      expect(
        adjusted[1],
        closeTo(PostProcessor.applySensitivity(0.6, 0.9), 1e-12),
      );
    });

    test('pushes middling scores down and keeps confident ones', () {
      final adjusted = adjust([0.0, 0.5, 0.0]);
      final confident = adjust([0.0, 0.99, 0.0]);

      expect(adjusted[1], lessThan(0.2));
      expect(confident[1], greaterThan(0.95));
    });

    test('keeps the order of scores of one label', () {
      var previous = -1.0;
      for (var p = 0.0; p <= 1.0; p += 0.01) {
        final score = adjust([0.0, p, 0.0])[1];
        expect(score, greaterThanOrEqualTo(previous));
        expect(score, inInclusiveRange(0.0, 1.0));
        previous = score;
      }
    });

    test('handles the ends of the score range and typed model output', () {
      for (final sensitivity in [0.5, 1.0, 1.5]) {
        final adjusted = adjust(
          Float32List.fromList([0.0, 0.0, 1.0]),
          sensitivity: sensitivity,
        );
        final one = adjust([1.0, 1.0, 1.0], sensitivity: sensitivity);
        for (final score in [...adjusted, ...one]) {
          expect(score.isFinite, isTrue);
          expect(score, inInclusiveRange(0.0, 1.0));
        }
        expect(adjusted[1], lessThan(1e-6));
        expect(one[1], greaterThan(0.99));
      }
    });

    test('rejects a vector that does not match the scores', () {
      expect(
        () => PostProcessor.applySensitivityAll(
          [0.5, 0.5],
          1.0,
          classBiases: [0.0, -1.0, 0.0],
        ),
        throwsArgumentError,
      );
    });

    test('the neutral-sensitivity path equals the general one', () {
      final scores = [0.01, 0.4, 0.97];
      final biases = [0.0, -1.5, 0.0];
      final fast = PostProcessor.applySensitivityAll(
        scores,
        1.0,
        classBiases: biases,
      );

      expect(fast, isNot(same(scores)));
      expect(scores, [0.01, 0.4, 0.97]);
      for (var i = 0; i < scores.length; i++) {
        expect(
          fast[i],
          PostProcessor.applySensitivity(scores[i], 1.0, classBias: biases[i]),
        );
      }
    });

    test('without a blacklist the scores are returned untouched', () {
      final scores = [0.7, 0.8, 0.9];

      expect(
        identical(PostProcessor.applySensitivityAll(scores, 1.0), scores),
        isTrue,
      );
    });
  });

  group('Bundled score blacklist', () {
    test('matches the bundled model labels', () {
      final configFile = File('assets/models/model_config.json');
      if (!configFile.existsSync()) return;

      final configJson =
          jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
      final config = ModelConfig.fromJson(
        configJson['audioModel'] as Map<String, dynamic>,
      );

      final blacklistFileName = config.scoreBlacklistFile;
      expect(blacklistFileName, isNotNull);

      final blacklistFile = File('assets/models/$blacklistFileName');
      final labelsFile = File('assets/models/${config.labels.file}');
      if (!blacklistFile.existsSync() || !labelsFile.existsSync()) return;

      final sensitivities = ScoreBlacklist.parse(
        blacklistFile.readAsStringSync(),
      );
      final labels = LabelParser.parse(
        labelsFile.readAsStringSync(),
        config: config.labels,
      );
      final biases = ScoreBlacklist.buildBiasVector(
        labels: labels,
        sensitivities: sensitivities,
      );

      // Checks that every entry names a class of the model and takes
      // effect, not which sensitivities are set: those are tuned against
      // field recordings; see docs/developer/model-update.md.
      expect(sensitivities, isNotEmpty);
      final commonNames = {for (final label in labels) label.commonName};
      expect(commonNames, containsAll(sensitivities.keys));
      expect(
        biases.where((value) => value != 0.0),
        hasLength(sensitivities.values.where((value) => value != 1.0).length),
      );
    });
  });
}
