// =============================================================================
// BirdNET Live test set — unpacking
// =============================================================================
//
// The repository tracks the test set as one zip in Git LFS
// (assets/test_fixtures/birdnet_live_testset_v1.zip). Tests and tools work on
// an unpacked copy next to it, which git ignores. This unpacks the zip when
// the copy is missing or was made from a different zip.
// =============================================================================

import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import 'testset_manifest.dart';

/// Path of the tracked zip, relative to the repository root.
const String testsetZipPath = '$testsetRepoPath.zip';

/// Records which zip the unpacked copy was made from.
const String _markerName = '.unpacked_from';

/// Make sure the unpacked test set in [directory] matches [zipPath].
///
/// Returns the directory, or null when the zip is a Git LFS pointer (a
/// checkout without `git lfs pull`, as on CI) and there is nothing to unpack.
Future<String?> ensureTestsetUnpacked({
  String zipPath = testsetZipPath,
  String directory = testsetRepoPath,
}) async {
  final zip = File(zipPath);
  if (!zip.existsSync() || await isLfsPointer(zip)) return null;

  final bytes = await zip.readAsBytes();
  final digest = sha256.convert(bytes).toString();
  final marker = File('$directory/$_markerName');
  if (marker.existsSync() && marker.readAsStringSync().trim() == digest) {
    return directory;
  }

  final target = Directory(directory);
  if (target.existsSync()) await target.delete(recursive: true);
  for (final entry in ZipDecoder().decodeBytes(bytes)) {
    if (!entry.isFile) continue;
    // Entries are written below the target only.
    if (entry.name.split(RegExp(r'[/\\]')).contains('..')) {
      throw FormatException('Unsafe path in $zipPath: ${entry.name}');
    }
    final file = File('$directory/${entry.name}');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(entry.content);
  }
  await marker.writeAsString('$digest\n');
  return directory;
}
