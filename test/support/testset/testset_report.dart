// =============================================================================
// BirdNET Live test set — report comparison
// =============================================================================
//
// Compares the `summary` of two evaluation reports and decides which changes
// are regressions. Pure Dart: used by the integration test (against the
// committed baseline) and by `tools/testset_report.dart`.
// =============================================================================

import 'dart:convert';

/// Version of the report layout. Raise it when `summary` keys change meaning.
const int testsetReportSchema = 1;

/// Path of the committed baseline, relative to the repository root.
const String testsetBaselinePath = 'test/fixtures/testset_v1_baseline.json';

/// Marks the lines the integration test prints the report on, so a device run
/// can be read back from `adb logcat`.
const String testsetLogMarker = 'TESTSET_REPORT';

/// Which way a metric should move.
enum MetricDirection { higherIsBetter, lowerIsBetter, informational }

/// How one summary metric is judged.
class MetricRule {
  const MetricRule(this.direction, {this.absolute = 0, this.relative = 0});

  final MetricDirection direction;

  /// A change within `absolute + relative * |baseline|` is noise, not a
  /// regression. The allowance covers the score differences between x86-64
  /// and arm64 builds of the fp16 model.
  final double absolute;
  final double relative;

  double tolerance(num baseline) => absolute + relative * baseline.abs();
}

/// The rule for summary metric [key].
MetricRule ruleFor(String key) {
  final name = key.split('.').last;
  switch (name) {
    case 'precision' || 'recall' || 'f1' || 'raw' || 'recallAtThreshold':
      return const MetricRule(MetricDirection.higherIsBetter, absolute: 0.03);
    case 'ece':
      return const MetricRule(MetricDirection.lowerIsBetter, absolute: 0.03);
    case 'fp' || 'fpOtherSpecies':
      return const MetricRule(
        MetricDirection.lowerIsBetter,
        absolute: 3,
        relative: 0.1,
      );
    case 'reported' || 'triggersReported':
      // One clip may sit on the threshold and differ between platforms.
      return const MetricRule(MetricDirection.lowerIsBetter, absolute: 1);
    case 'fpWindows' || 'fpClips' || 'fpSpecies' || 'noiseBirdSpecies':
      return const MetricRule(
        MetricDirection.lowerIsBetter,
        absolute: 2,
        relative: 0.1,
      );
  }
  if (key == 'window.ap.blacklist') {
    return const MetricRule(MetricDirection.higherIsBetter, absolute: 0.03);
  }
  return const MetricRule(MetricDirection.informational);
}

/// One metric of two reports side by side.
class MetricChange {
  const MetricChange({
    required this.key,
    required this.baseline,
    required this.current,
    required this.rule,
  });

  final String key;
  final num? baseline;
  final num? current;
  final MetricRule rule;

  num get delta => (current ?? 0) - (baseline ?? 0);

  bool get isRegression {
    final before = baseline;
    final now = current;
    if (before == null) return false;
    // A judged metric that the baseline has and this run lacks was not
    // checked, which must not pass as "no regression".
    if (now == null) return rule.direction != MetricDirection.informational;
    final worse = switch (rule.direction) {
      MetricDirection.higherIsBetter => before - now,
      MetricDirection.lowerIsBetter => now - before,
      MetricDirection.informational => 0,
    };
    return worse > rule.tolerance(before) + 1e-9;
  }

  bool get isImprovement {
    final before = baseline;
    final now = current;
    if (before == null || now == null) return false;
    final better = switch (rule.direction) {
      MetricDirection.higherIsBetter => now - before,
      MetricDirection.lowerIsBetter => before - now,
      MetricDirection.informational => 0,
    };
    return better > rule.tolerance(before) + 1e-9;
  }
}

/// The parts of a report's `config` that decide whether two reports measure
/// the same thing. A baseline is only comparable to a run of the same models
/// with the same tuning.
Map<String, Object?> comparableConfig(Map<String, dynamic> report) {
  final config = (report['config'] as Map?)?.cast<String, dynamic>() ?? {};
  return {
    for (final key in const [
      'testset',
      'testsetFingerprint',
      'audioModel',
      'audioModelVersion',
      'geoModel',
      'geoModelVersion',
      'confidenceThreshold',
      'geoThreshold',
      'pooling',
      'scoreBlacklist',
    ])
      key: config[key],
  };
}

/// Differences between the configs of two reports, empty when comparable.
List<String> configDifferences(
  Map<String, dynamic> baseline,
  Map<String, dynamic> current,
) {
  final before = comparableConfig(baseline);
  final now = comparableConfig(current);
  return [
    for (final key in before.keys)
      if (jsonEncode(_canonical(before[key])) !=
          jsonEncode(_canonical(now[key])))
        key,
    if (baseline['schema'] != current['schema']) 'schema',
  ];
}

/// [value] with map keys sorted and every number as a double, so that `1` and
/// `1.0` or a reordered score blacklist do not count as a difference.
Object? _canonical(Object? value) {
  if (value is num) return value.toDouble();
  if (value is List) return [for (final item in value) _canonical(item)];
  if (value is Map) {
    final keys = [for (final key in value.keys) '$key']..sort();
    return {for (final key in keys) key: _canonical(value[key])};
  }
  return value;
}

/// Every summary metric of [baseline] and [current], in a stable order.
List<MetricChange> compareSummaries(
  Map<String, dynamic> baseline,
  Map<String, dynamic> current,
) {
  final before = (baseline['summary'] as Map).cast<String, dynamic>();
  final now = (current['summary'] as Map).cast<String, dynamic>();
  final keys = {...before.keys, ...now.keys}.toList()..sort();
  return [
    for (final key in keys)
      MetricChange(
        key: key,
        baseline: before[key] as num?,
        current: now[key] as num?,
        rule: ruleFor(key),
      ),
  ];
}

String _format(num? value) {
  if (value == null) return '-';
  return value is int || value == value.roundToDouble() && value.abs() >= 2
      ? value.toInt().toString()
      : value.toStringAsFixed(3);
}

/// A Markdown table of [changes]; rows without a change are left out unless
/// [all] is set.
String renderComparison(List<MetricChange> changes, {bool all = false}) {
  final out = StringBuffer()
    ..writeln('| Metric | Baseline | Now | Change | |')
    ..writeln('|---|---:|---:|---:|---|');
  for (final change in changes) {
    if (!all && change.delta == 0 && change.baseline != null) continue;
    final delta = change.delta;
    final verdict = change.isRegression
        ? 'REGRESSION'
        : change.isImprovement
        ? 'better'
        : '';
    out.writeln(
      '| `${change.key}` | ${_format(change.baseline)} | '
      '${_format(change.current)} | ${delta > 0 ? '+' : ''}${_format(delta)} '
      '| $verdict |',
    );
  }
  return out.toString();
}

/// A Markdown summary of one report.
String renderReport(Map<String, dynamic> report) {
  final config = (report['config'] as Map).cast<String, dynamic>();
  final env = (report['environment'] as Map?)?.cast<String, dynamic>() ?? {};
  final summary = (report['summary'] as Map).cast<String, dynamic>();
  final out = StringBuffer()
    ..writeln('# ${config['testset']} evaluation')
    ..writeln()
    ..writeln('- Audio model: ${config['audioModel']}')
    ..writeln('- Geo-model: ${config['geoModel']}')
    ..writeln(
      '- Confidence threshold ${config['confidenceThreshold']}, '
      'geo threshold ${config['geoThreshold']}',
    )
    ..writeln('- Run on: ${env['platform'] ?? '?'} (${env['abi'] ?? '?'})')
    ..writeln()
    ..writeln('| Metric | Value |')
    ..writeln('|---|---:|');
  for (final key in summary.keys.toList()..sort()) {
    out.writeln('| `$key` | ${_format(summary[key] as num?)} |');
  }

  final blacklist = (report['blacklist'] as Map?)?.cast<String, dynamic>();
  final rows = (blacklist?['falsePositiveSpecies'] as List?) ?? const [];
  if (rows.isNotEmpty) {
    out
      ..writeln()
      ..writeln(
        '## Birds reported where none is labelled '
        '(score >= ${blacklist!['threshold']})',
      )
      ..writeln()
      ..writeln(
        '| Species | False windows | On noise | Files | Max score | '
        'True windows | Sensitivity | Look at |',
      )
      ..writeln('|---|---:|---:|---:|---:|---:|---:|---|');
    for (final row in rows.cast<Map>()) {
      out.writeln(
        '| ${row['commonName']} (*${row['species']}*) | '
        '${row['falseWindows']} | ${row['onNoise']} | ${row['files']} | '
        '${row['maxScore']} | ${row['trueWindows']} | ${row['sensitivity']} | '
        '${row['candidate'] == true ? 'yes' : ''} |',
      );
    }
  }

  final triggers = (report['triggers'] as Map?)?.cast<String, dynamic>();
  final clips = (triggers?['perClip'] as List?) ?? const [];
  if (clips.isNotEmpty) {
    out
      ..writeln()
      ..writeln(
        '## Trigger clips: the named class is not there '
        '(reported at >= ${triggers!['threshold']})',
      )
      ..writeln()
      ..writeln(
        '| Clip | Class | Max score | Sensitivity | Adjusted | '
        'Sensitivity to suppress | Full pipeline |',
      )
      ..writeln('|---|---|---:|---:|---:|---:|---|');
    for (final row in clips.cast<Map>()) {
      final pipeline = (row['reportedByPipeline'] as Map).entries
          .map((e) => '${e.key} ${e.value}')
          .join(', ');
      out.writeln(
        '| ${row['file']} | ${row['commonName']} | ${row['maxScore']} | '
        '${row['sensitivity']} | ${row['maxScoreAdjusted']} | '
        '${row['sensitivityToSuppress']} | $pipeline |',
      );
    }
  }

  final geo = (report['geo'] as Map?)?.cast<String, dynamic>();
  final missed = (geo?['labelledSpeciesBelowThreshold'] as List?) ?? const [];
  if (missed.isNotEmpty) {
    out
      ..writeln()
      ..writeln('## Labelled species the geo-model rates below the threshold')
      ..writeln()
      ..writeln('| File | Species | Geo score |')
      ..writeln('|---|---|---:|');
    for (final row in missed.cast<Map>()) {
      out.writeln('| ${row['file']} | *${row['species']}* | ${row['score']} |');
    }
  }
  return out.toString();
}

/// Split [report] into the marked lines the integration test prints.
List<String> encodeReportForLog(Map<String, Object?> report) {
  final encoded = base64.encode(utf8.encode(jsonEncode(report)));
  const chunk = 700;
  final count = (encoded.length / chunk).ceil();
  return [
    for (var i = 0; i < count; i++)
      '$testsetLogMarker ${i + 1}/$count '
          '${encoded.substring(i * chunk, (i * chunk + chunk).clamp(0, encoded.length))}',
  ];
}

/// Rebuild a report from log output containing [encodeReportForLog] lines.
///
/// Uses the last complete report in [log]; returns null when there is none.
Map<String, dynamic>? decodeReportFromLog(String log) {
  final pattern = RegExp('$testsetLogMarker (\\d+)/(\\d+) ([A-Za-z0-9+/=]+)');
  var chunks = <String>[];
  Map<String, dynamic>? report;
  for (final match in pattern.allMatches(log)) {
    final index = int.parse(match.group(1)!);
    final count = int.parse(match.group(2)!);
    if (index == 1) chunks = [];
    if (index != chunks.length + 1) {
      chunks = [];
      continue;
    }
    chunks.add(match.group(3)!);
    if (index == count) {
      try {
        report = jsonDecode(
          utf8.decode(base64.decode(chunks.join())),
        ) as Map<String, dynamic>;
      } on FormatException {
        // A line the log wrapped or cut: this block is not a report.
      }
      chunks = [];
    }
  }
  return report;
}
