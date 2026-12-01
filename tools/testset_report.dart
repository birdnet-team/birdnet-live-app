// =============================================================================
// Test set evaluation reports — show, compare, accept
// =============================================================================
//
// Works on the JSON report that integration_test/testset_eval_test.dart
// writes. Run from the repository root:
//
//   dart tools/testset_report.dart unpack
//   dart tools/testset_report.dart show    <report.json>
//   dart tools/testset_report.dart compare <report.json> [baseline.json]
//   dart tools/testset_report.dart accept  <report.json>
//   dart tools/testset_report.dart logcat  <logcat.txt> <report.json>
//
// `unpack` unpacks assets/test_fixtures/birdnet_live_testset_v1.zip (Git LFS)
// into the ignored folder next to it; it does nothing when that is current.
// `compare` exits with 1 when a headline number is worse than the baseline
// beyond its tolerance, and with 2 when the two reports were made with
// different models or tuning and are not comparable. `accept` records a
// report as the committed baseline (test/fixtures/testset_v1_baseline.json).
// `logcat` rebuilds the report from the log of a device run.
//
// See docs/developer/test-set.md.
// =============================================================================

import 'dart:convert';
import 'dart:io';

import '../test/support/testset/testset_archive.dart';
import '../test/support/testset/testset_report.dart';

Map<String, dynamic> _read(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('No such file: $path');
    exit(64);
  }
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

Never _usage() {
  stderr.writeln(
    'Usage: dart tools/testset_report.dart '
    '<unpack | show|compare|accept|logcat <file> [file]>',
  );
  exit(64);
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty && args.first == 'unpack') {
    final directory = await ensureTestsetUnpacked();
    if (directory == null) {
      stderr.writeln('$testsetZipPath is missing; run `git lfs pull`.');
      exit(1);
    }
    stdout.writeln('Test set ready in $directory');
    return;
  }
  if (args.length < 2) _usage();
  switch (args.first) {
    case 'show':
      stdout.write(renderReport(_read(args[1])));

    case 'compare':
      final current = _read(args[1]);
      final baseline = _read(args.length > 2 ? args[2] : testsetBaselinePath);
      final differences = configDifferences(baseline, current);
      final changes = compareSummaries(baseline, current);
      stdout.write(renderComparison(changes, all: true));
      final regressions = changes.where((c) => c.isRegression).toList();
      stdout
        ..writeln()
        ..writeln(
          '${regressions.length} regression(s), '
          '${changes.where((c) => c.isImprovement).length} improvement(s) '
          'beyond tolerance.',
        );
      if (differences.isNotEmpty) {
        stdout.writeln(
          'Not the same setup as the baseline; differs in: '
          '${differences.join(', ')}.',
        );
        exit(2);
      }
      if (regressions.isNotEmpty) exit(1);

    case 'accept':
      final report = _read(args[1]);
      File(testsetBaselinePath).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(report)}\n',
      );
      stdout.writeln('Baseline written to $testsetBaselinePath');

    case 'logcat':
      if (args.length < 3) _usage();
      // adb on Windows may write UTF-16 when redirected from PowerShell.
      final bytes = File(args[1]).readAsBytesSync();
      final utf16 = bytes.length > 1 && bytes[0] == 0xFF && bytes[1] == 0xFE;
      final log = utf16
          ? String.fromCharCodes(bytes.buffer.asUint16List(2))
          : utf8.decode(bytes, allowMalformed: true);
      final report = decodeReportFromLog(log);
      if (report == null) {
        stderr.writeln('No complete $testsetLogMarker block in ${args[1]}');
        exit(1);
      }
      File(args[2])
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert(report)}\n',
        );
      stdout.writeln('Report written to ${args[2]}');

    default:
      _usage();
  }
}
