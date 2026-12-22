// =============================================================================
// BirdNET Live test set — metrics
// =============================================================================
//
// Turns model scores on the test set into the numbers of the evaluation
// report. Scores come from the real models (see
// `integration_test/testset_eval_test.dart`); everything here is pure Dart
// and uses the app's own `SpeciesFilter`, `ExploreTierScale`, and score
// sensitivities, so a change to those shows up in the report.
//
// What is scored: bird species per 3 s window of the soundscapes, against the
// human labels. The model's other classes (mammals, frogs, insects, sound
// classes) have no labels in the test set and are counted but never scored.
//
// The set is small (18 minutes of soundscapes, 58 noise clips). The numbers
// are for comparing one build with another, not for accuracy claims.
// =============================================================================

import 'dart:math' as math;

import 'package:birdnet_live/features/inference/geo_abundance.dart';
import 'package:birdnet_live/features/inference/models/detection.dart';
import 'package:birdnet_live/features/inference/models/species.dart';
import 'package:birdnet_live/features/inference/post_processor.dart';
import 'package:birdnet_live/features/inference/score_blacklist.dart';
import 'package:birdnet_live/features/inference/species_filter.dart';

import 'testset_manifest.dart';

/// Scores below this are not kept; they never reach a detection.
const double testsetScoreFloor = 0.01;

/// Confidence thresholds of the sweep.
const List<double> testsetThresholds = [
  0.1,
  0.15,
  0.2,
  0.25,
  0.3,
  0.35,
  0.4,
  0.5,
  0.6,
  0.7,
  0.8,
  0.9,
];

/// Geo-model thresholds at which labelled species are checked.
const List<double> testsetGeoThresholds = [0.01, 0.03, 0.05, 0.1, 0.2];

/// Score variants of the report. `raw` is the model output; every other
/// variant has the score blacklist applied and is named after the location
/// filter that follows it.
const List<String> testsetVariants = [
  'raw',
  'off',
  'geoExclude',
  'geoAdaptive',
  'geoMerge',
];

const Map<String, SpeciesFilterMode> _filterModes = {
  'raw': SpeciesFilterMode.off,
  'off': SpeciesFilterMode.off,
  'geoExclude': SpeciesFilterMode.geoExclude,
  'geoAdaptive': SpeciesFilterMode.geoAdaptive,
  'geoMerge': SpeciesFilterMode.geoMerge,
};

/// Model output for one audio file.
class FileScores {
  const FileScores({
    required this.file,
    required this.windows,
    required this.geoScores,
  });

  final TestsetFile file;

  /// Raw scores at or above [testsetScoreFloor] for each consecutive 3 s
  /// window, keyed by class index.
  final List<Map<int, double>> windows;

  /// Geo-model scores by scientific name, or null when the file has no place
  /// or no date.
  final Map<String, double>? geoScores;
}

/// Everything the report is computed from.
class TestsetEvalInput {
  const TestsetEvalInput({
    required this.testset,
    required this.labels,
    required this.scoreBlacklist,
    required this.files,
    required this.confidenceThreshold,
    required this.geoThreshold,
    this.pipeline = const {},
  });

  final Testset testset;

  /// The audio model's classes, in output order.
  final List<Species> labels;

  /// Sensitivities by English common name, as in the shipped JSON.
  final Map<String, double> scoreBlacklist;

  final List<FileScores> files;

  /// The app's default confidence threshold (0–1).
  final double confidenceThreshold;

  /// The app's default geo-model threshold for the exclude filter.
  final double geoThreshold;

  /// Detections of the full inference pipeline with default score settings:
  /// filter mode → file id → scientific name → highest confidence.
  final Map<String, Map<String, Map<String, double>>> pipeline;
}

/// True and false positives and misses.
class Counts {
  int tp = 0;

  /// False positives, including [fpSameFile].
  int fp = 0;

  /// False positives of a species that is labelled elsewhere in the same
  /// file. Many of these are faint or boundary calls rather than errors.
  int fpSameFile = 0;

  int fn = 0;

  double get precision => tp + fp == 0 ? 1.0 : tp / (tp + fp);
  double get recall => tp + fn == 0 ? 1.0 : tp / (tp + fn);
  double get f1 => 2 * tp + fp + fn == 0 ? 1.0 : 2 * tp / (2 * tp + fp + fn);

  void add(Counts other) {
    tp += other.tp;
    fp += other.fp;
    fpSameFile += other.fpSameFile;
    fn += other.fn;
  }

  Map<String, Object> toJson() => {
    'tp': tp,
    'fp': fp,
    'fpSameFile': fpSameFile,
    'fn': fn,
    'precision': _round(precision),
    'recall': _round(recall),
    'f1': _round(f1),
  };
}

double _round(double value) => (value * 10000).roundToDouble() / 10000;

bool _isBird(Species species) => species.className == 'Aves';

/// Computes the evaluation report from model scores.
class TestsetEvaluator {
  TestsetEvaluator(this.input)
    : _sensitivities = [
        for (final label in input.labels)
          input.scoreBlacklist[label.commonName] ?? 1.0,
      ];

  final TestsetEvalInput input;

  /// Sensitivity of each class from the score blacklist; 1.0 when not listed.
  final List<double> _sensitivities;

  /// [raw] as the app scores class [index] at neutral user sensitivity: with
  /// the class's own sensitivity from the score blacklist.
  double _adjusted(int index, double raw) => PostProcessor.applySensitivity(
    raw,
    1.0,
    classBias: ScoreBlacklist.biasFor(_sensitivities[index]),
  );

  // ---------------------------------------------------------------------------
  // Detections of one window
  // ---------------------------------------------------------------------------

  /// Detections of every class in [scores] at or above [threshold], after the
  /// score blacklist (not for `raw`) and the variant's location filter.
  List<Detection> detections(
    Map<int, double> scores,
    String variant,
    double threshold,
    Map<String, double>? geoScores,
  ) {
    final found = <Detection>[];
    for (final entry in scores.entries) {
      final score = variant == 'raw'
          ? entry.value
          : _adjusted(entry.key, entry.value);
      if (score >= threshold) {
        found.add(
          Detection(species: input.labels[entry.key], confidence: score),
        );
      }
    }
    found.sort((a, b) => b.confidence.compareTo(a.confidence));
    return SpeciesFilter.apply(
      detections: found,
      mode: _filterModes[variant]!,
      geoScores: geoScores,
      geoThreshold: input.geoThreshold,
      confidenceThreshold: threshold,
    );
  }

  Set<String> _birds(List<Detection> detections) => {
    for (final d in detections)
      if (_isBird(d.species)) d.species.scientificName,
  };

  // ---------------------------------------------------------------------------
  // Window-level scoring
  // ---------------------------------------------------------------------------

  /// Bird detections of all soundscape windows against the labels.
  Counts scoreSoundscapes(String variant, double threshold) {
    final total = Counts();
    for (final scores in input.files) {
      if (scores.file.kind != TestsetKind.soundscape) continue;
      total.add(_scoreFile(scores, variant, threshold));
    }
    return total;
  }

  Counts _scoreFile(FileScores scores, String variant, double threshold) {
    final counts = Counts();
    final truth = input.testset.windowSpecies[scores.file.id] ?? const [];
    final inFile = input.testset.speciesInFile(scores.file);
    for (var w = 0; w < scores.windows.length; w++) {
      final expected = w < truth.length ? truth[w] : const <String>{};
      final predicted = _birds(
        detections(scores.windows[w], variant, threshold, scores.geoScores),
      );
      for (final name in predicted) {
        if (expected.contains(name)) {
          counts.tp++;
        } else {
          counts.fp++;
          if (inFile.contains(name)) counts.fpSameFile++;
        }
      }
      counts.fn += expected.difference(predicted).length;
    }
    return counts;
  }

  /// Windows and clips with a bird detection among the files [where] selects.
  /// Every such detection is false: the files contain no bird.
  Map<String, int> _birdFalseAlarms(
    String variant,
    double threshold,
    bool Function(TestsetFile file) where,
  ) {
    var windows = 0;
    var files = 0;
    for (final scores in input.files) {
      if (!where(scores.file)) continue;
      var hit = false;
      for (final window in scores.windows) {
        if (_birds(detections(window, variant, threshold, scores.geoScores))
            .isNotEmpty) {
          windows++;
          hit = true;
        }
      }
      if (hit) files++;
    }
    return {'windows': windows, 'files': files};
  }

  /// Average precision of bird scores over all soundscape windows: the area
  /// under the precision-recall curve, independent of any threshold.
  double averagePrecision(String variant) {
    final scored = <(double, bool)>[];
    var positives = 0;
    for (final scores in input.files) {
      if (scores.file.kind != TestsetKind.soundscape) continue;
      final truth = input.testset.windowSpecies[scores.file.id] ?? const [];
      for (var w = 0; w < scores.windows.length; w++) {
        final expected = w < truth.length ? truth[w] : const <String>{};
        positives += expected.length;
        for (final d in detections(scores.windows[w], variant, 0, null)) {
          if (!_isBird(d.species)) continue;
          scored.add((
            d.confidence,
            expected.contains(d.species.scientificName),
          ));
        }
      }
    }
    if (positives == 0) return 0;
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    var hits = 0;
    var sum = 0.0;
    for (var i = 0; i < scored.length; i++) {
      if (scored[i].$2) {
        hits++;
        sum += hits / (i + 1);
      }
    }
    return sum / positives;
  }

  // ---------------------------------------------------------------------------
  // Audio score calibration
  // ---------------------------------------------------------------------------

  /// How often a bird score in each 0.1-wide band is correct, on the
  /// soundscapes with the score blacklist applied and no location filter.
  Map<String, Object> reliability() {
    const firstBin = 1; // 0.1–0.2
    final count = List<int>.filled(10, 0);
    final correct = List<int>.filled(10, 0);
    final confidence = List<double>.filled(10, 0);
    for (final scores in input.files) {
      if (scores.file.kind != TestsetKind.soundscape) continue;
      final truth = input.testset.windowSpecies[scores.file.id] ?? const [];
      for (var w = 0; w < scores.windows.length; w++) {
        final expected = w < truth.length ? truth[w] : const <String>{};
        for (final d in detections(scores.windows[w], 'off', 0.1, null)) {
          if (!_isBird(d.species)) continue;
          final bin = math.min(9, (d.confidence * 10).floor());
          count[bin]++;
          confidence[bin] += d.confidence;
          if (expected.contains(d.species.scientificName)) correct[bin]++;
        }
      }
    }
    final total = count.skip(firstBin).fold<int>(0, (a, b) => a + b);
    var ece = 0.0;
    final bins = <Map<String, Object>>[];
    for (var bin = firstBin; bin < 10; bin++) {
      final n = count[bin];
      final accuracy = n == 0 ? 0.0 : correct[bin] / n;
      final meanConfidence = n == 0 ? 0.0 : confidence[bin] / n;
      if (total > 0) ece += n / total * (meanConfidence - accuracy).abs();
      bins.add({
        'from': bin / 10,
        'to': (bin + 1) / 10,
        'detections': n,
        'correct': correct[bin],
        'meanScore': _round(meanConfidence),
        'fractionCorrect': _round(accuracy),
      });
    }
    return {'detections': total, 'ece': _round(ece), 'bins': bins};
  }

  // ---------------------------------------------------------------------------
  // Geo-model
  // ---------------------------------------------------------------------------

  /// What the geo-model says about the species that were actually recorded.
  Map<String, Object> geo() {
    final perFile = <Map<String, Object>>[];
    final labelledScores = <double>[];
    final tiers = {for (final tier in ExploreTier.values) tier.name: 0};
    final belowThreshold = <Map<String, Object>>[];

    for (final scores in input.files) {
      final geoScores = scores.geoScores;
      if (geoScores == null) continue;
      final listSize = geoScores.values
          .where((v) => v >= kAbundanceInclusionThreshold)
          .length;
      final scale = ExploreTierScale.fromGeoScores(geoScores);
      final species = <Map<String, Object>>[];
      for (final name
          in input.testset.speciesInFile(scores.file).toList()..sort()) {
        final score = geoScores[name];
        if (score == null) continue;
        final tier = score >= kAbundanceInclusionThreshold
            ? scale.tierFor(score).name
            : 'notListed';
        labelledScores.add(score);
        if (tier != 'notListed') tiers[tier] = tiers[tier]! + 1;
        species.add({'species': name, 'score': _round(score), 'tier': tier});
        if (score < input.geoThreshold) {
          belowThreshold.add({
            'file': scores.file.id,
            'species': name,
            'score': _round(score),
          });
        }
      }
      perFile.add({
        'file': scores.file.id,
        'localListSize': listSize,
        'abundantFloor': _round(scale.minRawFor(ExploreTier.abundant)),
        if (species.isNotEmpty) 'labelledSpecies': species,
      });
    }

    labelledScores.sort();
    final pairs = labelledScores.length;
    return {
      'filesWithGeoContext': perFile.length,
      'labelledSpeciesPairs': pairs,
      'medianScoreOfLabelledSpecies': pairs == 0
          ? 0.0
          : _round(labelledScores[pairs ~/ 2]),
      'recall': {
        for (final threshold in {...testsetGeoThresholds, input.geoThreshold})
          '$threshold': pairs == 0
              ? 1.0
              : _round(
                  labelledScores.where((s) => s >= threshold).length / pairs,
                ),
      },
      'tiersOfLabelledSpecies': tiers,
      'labelledSpeciesBelowThreshold': belowThreshold,
      'perFile': perFile,
    };
  }

  // ---------------------------------------------------------------------------
  // Score blacklist
  // ---------------------------------------------------------------------------

  /// False positives per bird species at the default threshold, and what the
  /// current entries do. Evidence for the hand-curated blacklist; nothing
  /// here changes it.
  Map<String, Object> blacklist() {
    final threshold = input.confidenceThreshold;
    final stats = <int, _SpeciesStats>{};
    final entryRaw = <int, int>{};
    final entryAdjusted = <int, int>{};

    for (final scores in input.files) {
      final truth = input.testset.windowSpecies[scores.file.id] ?? const [];
      final inFile = input.testset.speciesInFile(scores.file);
      final isNoise = scores.file.kind == TestsetKind.noise;
      for (var w = 0; w < scores.windows.length; w++) {
        final expected = w < truth.length ? truth[w] : const <String>{};
        for (final entry in scores.windows[w].entries) {
          final species = input.labels[entry.key];
          final raw = entry.value;
          final adjusted = _adjusted(entry.key, raw);
          if (_sensitivities[entry.key] != 1.0) {
            if (raw >= threshold) {
              entryRaw[entry.key] = (entryRaw[entry.key] ?? 0) + 1;
            }
            if (adjusted >= threshold) {
              entryAdjusted[entry.key] = (entryAdjusted[entry.key] ?? 0) + 1;
            }
          }
          if (!_isBird(species) || raw < threshold) continue;

          final s = stats.putIfAbsent(entry.key, _SpeciesStats.new);
          final name = species.scientificName;
          if (expected.contains(name)) {
            s.tp++;
            if (adjusted >= threshold) s.tpAdjusted++;
            continue;
          }
          if (inFile.contains(name)) {
            s.fpSameFile++;
            continue;
          }
          if (isNoise) {
            s.fpNoise++;
          } else {
            s.fpOtherSpecies++;
          }
          if (adjusted >= threshold) s.fpAdjusted++;
          s.files.add(scores.file.id);
          s.maxScore = math.max(s.maxScore, raw);
        }
      }
    }

    final rows = <Map<String, Object>>[];
    final ranked = stats.entries.where((e) => e.value.falseAlarms > 0).toList()
      ..sort((a, b) {
        final byCount = b.value.falseAlarms.compareTo(a.value.falseAlarms);
        return byCount != 0
            ? byCount
            : b.value.maxScore.compareTo(a.value.maxScore);
      });
    for (final entry in ranked.take(40)) {
      final species = input.labels[entry.key];
      final s = entry.value;
      rows.add({
        'species': species.scientificName,
        'commonName': species.commonName,
        'falseWindows': s.falseAlarms,
        'onNoise': s.fpNoise,
        'files': s.files.length,
        'maxScore': _round(s.maxScore),
        'trueWindows': s.tp,
        'sensitivity': _sensitivities[entry.key],
        'falseWindowsAdjusted': s.fpAdjusted,
        // A species to look at: never right here, and wrong more than once.
        'candidate': s.tp == 0 && s.falseAlarms >= 2,
      });
    }

    final entries = <Map<String, Object>>[];
    for (var i = 0; i < input.labels.length; i++) {
      if (_sensitivities[i] == 1.0) continue;
      final s = stats[i];
      entries.add({
        'commonName': input.labels[i].commonName,
        'sensitivity': _sensitivities[i],
        'windowsAboveThresholdRaw': entryRaw[i] ?? 0,
        'windowsAboveThresholdAdjusted': entryAdjusted[i] ?? 0,
        if (_isBird(input.labels[i])) ...{
          'trueWindowsRaw': s?.tp ?? 0,
          'trueWindowsAdjusted': s?.tpAdjusted ?? 0,
          'falseWindowsRaw': s?.falseAlarms ?? 0,
          'falseWindowsAdjusted': s?.fpAdjusted ?? 0,
        },
      });
    }
    entries.sort(
      (a, b) => (b['windowsAboveThresholdRaw']! as int).compareTo(
        a['windowsAboveThresholdRaw']! as int,
      ),
    );

    return {
      'threshold': threshold,
      'falsePositiveSpecies': rows,
      'candidates': rows.where((r) => r['candidate'] == true).length,
      'entries': entries,
      'entriesObserved': entries
          .where((e) => (e['windowsAboveThresholdRaw']! as int) > 0)
          .length,
    };
  }

  // ---------------------------------------------------------------------------
  // Full pipeline (species per file)
  // ---------------------------------------------------------------------------

  /// Bird species the full pipeline reported per file against the species
  /// labelled in that file.
  Map<String, Object> pipeline() {
    final scientificNames = {
      for (final label in input.labels)
        if (_isBird(label)) label.scientificName,
    };
    final result = <String, Object>{};
    for (final mode in input.pipeline.keys) {
      final total = Counts();
      var noiseSpecies = 0;
      var noiseClips = 0;
      var otherClasses = 0;
      final perFile = <Map<String, Object>>[];
      for (final file in input.testset.files) {
        final detected = input.pipeline[mode]![file.id] ?? const {};
        final birds = detected.keys.where(scientificNames.contains).toSet();
        otherClasses += detected.length - birds.length;
        final truth = input.testset.speciesInFile(file);
        final falseSpecies = birds.difference(truth).toList()..sort();
        if (file.kind == TestsetKind.noise) {
          noiseSpecies += birds.length;
          if (birds.isNotEmpty) noiseClips++;
        } else {
          total
            ..tp += birds.intersection(truth).length
            ..fp += falseSpecies.length
            ..fn += truth.difference(birds).length;
        }
        perFile.add({
          'file': file.id,
          'labelled': truth.length,
          'found': birds.intersection(truth).length,
          'falseSpecies': {
            for (final name in falseSpecies) name: _round(detected[name]!),
          },
        });
      }
      result[mode] = {
        'soundscapes': total.toJson()..remove('fpSameFile'),
        'noiseBirdSpecies': noiseSpecies,
        'noiseClipsWithBird': noiseClips,
        'otherClassDetections': otherClasses,
        'perFile': perFile,
      };
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Report
  // ---------------------------------------------------------------------------

  /// The sections of the report this class computes.
  ///
  /// `summary` is the flat list of headline numbers that
  /// `testset_report.dart` compares between two runs.
  Map<String, Object> evaluate() {
    final threshold = input.confidenceThreshold;
    bool isNoise(TestsetFile f) => f.kind == TestsetKind.noise;
    bool isBirdless(TestsetFile f) =>
        f.kind == TestsetKind.soundscape && f.birdSpeciesCount == 0;

    final sweep = <String, Object>{};
    final atDefault = <String, Counts>{};
    final noise = <String, Map<String, int>>{};
    final birdless = <String, Map<String, int>>{};
    for (final variant in testsetVariants) {
      sweep[variant] = [
        for (final t in testsetThresholds)
          {
            'threshold': t,
            ...scoreSoundscapes(variant, t).toJson(),
            'noiseWindows': _birdFalseAlarms(variant, t, isNoise)['windows']!,
          },
      ];
      atDefault[variant] = scoreSoundscapes(variant, threshold);
      noise[variant] = _birdFalseAlarms(variant, threshold, isNoise);
      birdless[variant] = _birdFalseAlarms(variant, threshold, isBirdless);
    }

    final ap = {
      'raw': _round(averagePrecision('raw')),
      'off': _round(averagePrecision('off')),
    };
    final calibration = reliability();
    final geoSection = geo();
    final blacklistSection = blacklist();
    final pipelineSection = pipeline();

    final summary = <String, num>{
      'window.ap.raw': ap['raw']!,
      'window.ap.blacklist': ap['off']!,
      'calibration.ece': calibration['ece']! as num,
    };
    for (final variant in testsetVariants) {
      final counts = atDefault[variant]!;
      final key = variant == 'off' ? 'blacklist' : variant;
      summary['window.$key.precision'] = _round(counts.precision);
      summary['window.$key.recall'] = _round(counts.recall);
      summary['window.$key.f1'] = _round(counts.f1);
      summary['window.$key.fp'] = counts.fp;
      summary['window.$key.fpOtherSpecies'] = counts.fp - counts.fpSameFile;
      summary['noise.$key.fpWindows'] = noise[variant]!['windows']!;
      summary['noise.$key.fpClips'] = noise[variant]!['files']!;
      summary['birdless.$key.fpWindows'] = birdless[variant]!['windows']!;
    }
    final geoRecall = geoSection['recall']! as Map<String, Object>;
    summary['geo.recallAtThreshold'] =
        geoRecall['${input.geoThreshold}']! as num;
    summary['geo.medianScore'] =
        geoSection['medianScoreOfLabelledSpecies']! as num;
    summary['blacklist.candidates'] = blacklistSection['candidates']! as num;
    final triggerSection = triggers();
    summary['trigger.clips'] = triggerSection['clips']! as num;
    summary['trigger.raw.reported'] = triggerSection['reportedRaw']! as num;
    summary['trigger.blacklist.reported'] =
        triggerSection['reportedWithBlacklist']! as num;
    for (final entry
        in (triggerSection['reportedByPipeline']! as Map<String, int>)
            .entries) {
      summary['pipeline.${entry.key}.triggersReported'] = entry.value;
    }
    for (final entry in pipelineSection.entries) {
      final section = entry.value as Map<String, Object>;
      final counts = section['soundscapes']! as Map<String, Object>;
      summary['pipeline.${entry.key}.precision'] = counts['precision']! as num;
      summary['pipeline.${entry.key}.recall'] = counts['recall']! as num;
      summary['pipeline.${entry.key}.f1'] = counts['f1']! as num;
      summary['pipeline.${entry.key}.fpSpecies'] = counts['fp']! as num;
      summary['pipeline.${entry.key}.noiseBirdSpecies'] =
          section['noiseBirdSpecies']! as num;
    }

    return {
      'summary': summary,
      'window': {
        'defaultThreshold': threshold,
        'averagePrecision': ap,
        'sweep': sweep,
      },
      'calibration': calibration,
      'geo': geoSection,
      'blacklist': blacklistSection,
      'pipeline': pipelineSection,
      'triggers': triggerSection,
      'noise': [
        for (final scores in input.files)
          if (scores.file.kind == TestsetKind.noise) _noiseRow(scores),
      ],
    };
  }

  /// What the model does with the class each trigger clip is known to set
  /// off. The clips were chosen because that class scores high although a
  /// listener heard neither a bird nor that sound, so every report of the
  /// class is false. This is the direct measure of a score blacklist entry.
  Map<String, Object> triggers() {
    final byName = {for (final s in input.labels) s.commonName: s};
    final threshold = input.confidenceThreshold;
    final rows = <Map<String, Object>>[];
    final unknown = <String>[];
    var reportedRaw = 0;
    var reportedAdjusted = 0;
    final byPipeline = {for (final mode in input.pipeline.keys) mode: 0};

    for (final scores in input.files) {
      final name = scores.file.triggerClass;
      if (name == null) continue;
      final species = byName[name];
      if (species == null) {
        unknown.add(name);
        continue;
      }
      var raw = 0.0;
      for (final window in scores.windows) {
        final score = window[species.index] ?? 0.0;
        if (score > raw) raw = score;
      }
      final sensitivity = _sensitivities[species.index];
      final adjusted = _adjusted(species.index, raw);
      if (raw >= threshold) reportedRaw++;
      if (adjusted >= threshold) reportedAdjusted++;
      final pipeline = <String, double>{};
      for (final mode in input.pipeline.keys) {
        final confidence =
            input.pipeline[mode]![scores.file.id]?[species.scientificName];
        if (confidence == null) continue;
        pipeline[mode] = _round(confidence);
        byPipeline[mode] = byPipeline[mode]! + 1;
      }
      rows.add({
        'file': scores.file.id,
        'commonName': name,
        'className': species.className,
        'sensitivity': sensitivity,
        'maxScore': _round(raw),
        'maxScoreAdjusted': _round(adjusted),
        // The sensitivity that would bring this clip just below the threshold.
        'sensitivityToSuppress': raw < threshold
            ? 1.0
            : _sensitivityBelow(raw, threshold),
        'reportedByPipeline': pipeline,
      });
    }
    return {
      'threshold': threshold,
      'clips': rows.length,
      'reportedRaw': reportedRaw,
      'reportedWithBlacklist': reportedAdjusted,
      'reportedByPipeline': byPipeline,
      'classesNotInModel': unknown,
      'perClip': rows,
    };
  }

  /// The highest sensitivity, in steps of 0.01, at which a class scoring
  /// [raw] stays below [threshold]; 0.0 when none does.
  static double _sensitivityBelow(double raw, double threshold) {
    double logit(double p) {
      final pp = p.clamp(1e-7, 1.0 - 1e-7);
      return math.log(pp / (1.0 - pp));
    }

    final exact =
        1.0 +
        (logit(threshold) - logit(raw)) / ScoreBlacklist.logitsPerSensitivity;
    final below = ((exact * 100 - 1e-9).ceil() - 1) / 100;
    return below.clamp(0.0, 1.0);
  }

  /// Strongest bird score of a noise clip, before and after the blacklist.
  Map<String, Object> _noiseRow(FileScores scores) {
    Species? top;
    var raw = 0.0;
    for (final window in scores.windows) {
      for (final entry in window.entries) {
        final species = input.labels[entry.key];
        if (_isBird(species) && entry.value > raw) {
          raw = entry.value;
          top = species;
        }
      }
    }
    return {
      'file': scores.file.id,
      'windows': scores.windows.length,
      'knownFalsePositive': scores.file.isKnownFalsePositive,
      'topBird': top?.commonName ?? '',
      'topBirdScore': _round(raw),
      'topBirdScoreAdjusted': _round(
        top == null ? 0 : _adjusted(top.index, raw),
      ),
    };
  }
}

class _SpeciesStats {
  int tp = 0;
  int tpAdjusted = 0;
  int fpSameFile = 0;
  int fpOtherSpecies = 0;
  int fpNoise = 0;
  int fpAdjusted = 0;
  double maxScore = 0;
  final Set<String> files = {};

  /// Detections of a species that is not in the file at all.
  int get falseAlarms => fpOtherSpecies + fpNoise;
}
