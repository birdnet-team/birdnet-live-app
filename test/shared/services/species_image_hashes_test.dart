// Every bundled species photo is tied to its credit by a digest, see "Photos
// and their credits" in docs/developer/species-bundle.md. The bundle build
// checks the photos themselves; this test checks that the digests belong to
// the shipped taxonomy and leave no species out.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final pins = jsonDecode(
    File('tools/species_image_hashes.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final hashes = (pins['sha256'] as Map<String, dynamic>)
      .cast<String, String>();

  test('the photo digests belong to the shipped taxonomy version', () {
    final config = jsonDecode(
      File('assets/models/model_config.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(
      pins['taxonomy_version'],
      (config['taxonomy'] as Map<String, dynamic>)['version'],
      reason: 'Run python tools/pin_species_images.py',
    );
  });

  test('every species has a photo digest or a stored photo', () {
    // One row per line, with the BirdNET ID in the first column.
    final ids = [
      for (final line in File(
        'assets/models/taxonomy.csv',
      ).readAsLinesSync().skip(1))
        if (line.isNotEmpty) line.split(',').first,
    ];
    expect(ids, isNotEmpty);
    final digest = RegExp(r'^[0-9a-f]{64}$');
    final missing = [
      for (final id in ids)
        if (!digest.hasMatch(hashes[id] ?? '') &&
            !File('tools/retired_species_images/$id.webp').existsSync())
          id,
    ];
    expect(missing, isEmpty, reason: 'Run python tools/pin_species_images.py');
  });
}
