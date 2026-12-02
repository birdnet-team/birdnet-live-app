// =============================================================================
// Dependency audit — discontinued, retracted, or vulnerable pub packages
// =============================================================================
//
// Reads `dart pub outdated --json` for every package in pubspec.lock (direct,
// dev, and transitive) and exits with 1 when the locked version of one is
//
//   - affected by a security advisory on pub.dev,
//   - retracted by its publisher, or
//   - discontinued.
//
// Run from the repository root after `flutter pub get`:
//
//   dart tools/dependency_audit.dart
//
// The weekly CI run calls it. See docs/developer/dependencies.md.
// =============================================================================

import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final result = await Process.run(
    Platform.resolvedExecutable,
    ['pub', 'outdated', '--json'],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (result.exitCode != 0) {
    stderr.writeln(result.stderr);
    stderr.writeln('dart pub outdated failed (exit ${result.exitCode}).');
    exit(2);
  }

  final report = jsonDecode(result.stdout as String) as Map<String, dynamic>;
  final packages = (report['packages'] as List).cast<Map<String, dynamic>>();
  final findings = <String>[];

  for (final package in packages) {
    final name = package['package'] as String;
    final current = (package['current'] as Map?)?['version'] ?? '?';
    final label = '$name $current (${package['kind']})';
    if (package['isCurrentAffectedByAdvisory'] == true) {
      findings.add('$label: security advisory, see '
          'https://pub.dev/packages/$name/versions');
    }
    if (package['isCurrentRetracted'] == true) {
      findings.add('$label: this version was retracted by its publisher');
    }
    if (package['isDiscontinued'] == true) {
      final replacement = package['replacedBy'];
      findings.add('$label: discontinued'
          '${replacement == null ? '' : ', replaced by $replacement'}');
    }
  }

  if (findings.isEmpty) {
    stdout.writeln('${packages.length} packages checked: none discontinued, '
        'retracted, or affected by an advisory.');
    return;
  }

  stderr.writeln('Dependency audit found ${findings.length} problem(s):');
  for (final finding in findings) {
    stderr.writeln('  - $finding');
  }
  stderr.writeln('What to do: docs/developer/dependencies.md');
  exit(1);
}
