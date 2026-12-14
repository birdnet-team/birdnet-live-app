// =============================================================================
// BirdNET Live test set — manifest reader
// =============================================================================
//
// Reads the unpacked test set (`assets/test_fixtures/birdnet_live_testset_v1/`,
// see `testset_archive.dart`): the file list with place and time
// (`metadata.csv`), the species present in each 3 s window
// (`windows_3s.csv`), and the checksums (`SHA256SUMS`).
//
// Pure Dart with no Flutter imports, so `flutter test`, the integration test,
// and `tools/testset_report.dart` can all use it. The dataset layout is
// described in the README next to the data.
// =============================================================================

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Folder name of the test set inside the fixtures directory.
const String testsetName = 'birdnet_live_testset_v1';

/// Path of the unpacked test set in a checkout, relative to the repository
/// root. Git ignores it; the tracked file is the zip next to it.
const String testsetRepoPath = 'assets/test_fixtures/$testsetName';

/// Length of the windows `windows_3s.csv` is labelled in.
const int testsetWindowSeconds = 3;

/// Whether a clip is a labelled soundscape or a noise clip without birds.
enum TestsetKind { soundscape, noise }

/// One audio file of the test set.
class TestsetFile {
  const TestsetFile({
    required this.id,
    required this.relativePath,
    required this.kind,
    required this.latitude,
    required this.longitude,
    required this.localStart,
    required this.birdSpeciesCount,
    required this.busyness,
    this.triggerClass,
  });

  /// Identifier such as `ss09_north_europe_dawn` or `nz08_app_wind`.
  final String id;

  /// Path below the test set folder, e.g. `audio/ss09_north_europe_dawn.flac`.
  final String relativePath;

  final TestsetKind kind;
  final double? latitude;
  final double? longitude;

  /// Local time of the first sample, where the source publishes one.
  final DateTime? localStart;

  /// Number of labelled bird species (0 for noise clips).
  final int birdSpeciesCount;

  /// `empty`, `sparse`, `moderate`, `dense`, or `no birds`; empty for noise.
  final String busyness;

  /// For a trigger clip, the English common name of the model class the clip
  /// is known to set off although a listener heard neither a bird nor that
  /// sound (`slot` is `<class> trigger`); null for every other file.
  final String? triggerClass;

  /// Noise clips in which BirdNET V3.0 is known to score a bird although a
  /// listener confirmed there is none.
  bool get isKnownFalsePositive => id.endsWith('_fp');

  /// Whether the geo-model can be asked about this file: it needs a place and
  /// a date.
  bool get hasGeoContext =>
      latitude != null && longitude != null && localStart != null;
}

String? _triggerClass(String slot) {
  const suffix = ' trigger';
  if (!slot.endsWith(suffix)) return null;
  return slot.substring(0, slot.length - suffix.length);
}

/// The test set as read from disk.
class Testset {
  const Testset({
    required this.directory,
    required this.files,
    required this.windowSpecies,
    this.checksums = const {},
  });

  /// Absolute or relative path of the test set folder.
  final String directory;

  /// Every audio file, in `metadata.csv` order.
  final List<TestsetFile> files;

  /// For each soundscape id, the scientific names of the bird species
  /// labelled in each consecutive 3 s window.
  final Map<String, List<Set<String>>> windowSpecies;

  /// SHA-256 of every file, keyed by path below the test set folder.
  final Map<String, String> checksums;

  Iterable<TestsetFile> get soundscapes =>
      files.where((f) => f.kind == TestsetKind.soundscape);

  Iterable<TestsetFile> get noiseClips =>
      files.where((f) => f.kind == TestsetKind.noise);

  /// Scientific names of all bird species labelled anywhere in [file].
  Set<String> speciesInFile(TestsetFile file) => {
    for (final window in windowSpecies[file.id] ?? const <Set<String>>[])
      ...window,
  };

  /// Identifies the content of the test set: a hash over the checksums of
  /// all its files. Reports carry it, so a baseline recorded with another
  /// version of the zip is not compared with this one.
  String get fingerprint {
    final paths = checksums.keys.toList()..sort();
    return sha256
        .convert(
          utf8.encode([for (final p in paths) '$p ${checksums[p]}'].join('\n')),
        )
        .toString()
        .substring(0, 16);
  }

  String pathOf(TestsetFile file) => '$directory/${file.relativePath}';

  /// Read the manifest files below [directory].
  static Future<Testset> load(String directory) async {
    final metadata = parseCsv(
      await File('$directory/metadata.csv').readAsString(),
    );
    final files = <TestsetFile>[
      for (final row in metadata)
        TestsetFile(
          id: row['id']!,
          relativePath: row['file']!,
          kind: row['kind'] == 'soundscape'
              ? TestsetKind.soundscape
              : TestsetKind.noise,
          latitude: double.tryParse(row['latitude'] ?? ''),
          longitude: double.tryParse(row['longitude'] ?? ''),
          localStart: DateTime.tryParse(row['local_start'] ?? ''),
          birdSpeciesCount: int.tryParse(row['bird_species'] ?? '') ?? 0,
          busyness: row['busyness'] ?? '',
          triggerClass: _triggerClass(row['slot'] ?? ''),
        ),
    ];
    final idByPath = {for (final f in files) f.relativePath: f.id};

    final windowSpecies = <String, List<Set<String>>>{};
    for (final row in parseCsv(
      await File('$directory/windows_3s.csv').readAsString(),
    )) {
      final id = idByPath[row['file']];
      if (id == null) {
        throw FormatException(
          'windows_3s.csv names ${row['file']}, which metadata.csv does not',
        );
      }
      final windows = windowSpecies.putIfAbsent(id, () => []);
      final expectedStart = windows.length * testsetWindowSeconds;
      if (double.parse(row['start_s']!) != expectedStart) {
        throw FormatException(
          'windows_3s.csv: window ${windows.length} of $id starts at '
          '${row['start_s']} s, expected $expectedStart s',
        );
      }
      windows.add({
        for (final name in row['species']!.split(';'))
          if (name.trim().isNotEmpty) name.trim(),
      });
    }

    final checksums = <String, String>{};
    for (final line in await File('$directory/SHA256SUMS').readAsLines()) {
      if (line.trim().isEmpty) continue;
      final separator = line.indexOf(' ');
      checksums[line.substring(separator).trim().replaceFirst('*', '')] = line
          .substring(0, separator);
    }

    return Testset(
      directory: directory,
      files: files,
      windowSpecies: windowSpecies,
      checksums: checksums,
    );
  }
}

/// Whether [file] is a Git LFS pointer instead of the file itself, as in a
/// checkout made without `git lfs pull`.
Future<bool> isLfsPointer(File file) async {
  if (await file.length() > 1024) return false;
  final head = await file.openRead(0, 40).first;
  return String.fromCharCodes(head).startsWith('version https://git-lfs');
}

/// Parse RFC 4180 CSV with a header row into one map per record.
List<Map<String, String>> parseCsv(String content) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < content.length; i++) {
    final char = content[i];
    if (quoted) {
      if (char == '"') {
        if (i + 1 < content.length && content[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(char);
      }
    } else if (char == '"') {
      quoted = true;
    } else if (char == ',') {
      row.add(field.toString());
      field.clear();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
        i++;
      }
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
    } else {
      field.write(char);
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }
  if (rows.isEmpty) return const [];

  final header = rows.first;
  return [
    for (final values in rows.skip(1))
      if (values.length > 1 || values.first.isNotEmpty)
        {
          for (var i = 0; i < header.length; i++)
            header[i]: i < values.length ? values[i] : '',
        },
  ];
}
