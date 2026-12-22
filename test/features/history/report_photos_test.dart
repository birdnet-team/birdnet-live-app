import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:birdnet_live/features/history/services/report_photos.dart';
import 'package:birdnet_live/features/history/session_export.dart';
import 'package:birdnet_live/features/live/live_session.dart';
import 'package:birdnet_live/shared/services/taxonomy_service.dart';

class _Bundle extends CachingAssetBundle {
  final requested = <String>[];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    if (key.contains('BN00002')) throw StateError('missing asset');
    // A view into a larger buffer: only its own bytes may be encoded.
    return ByteData.sublistView(Uint8List.fromList([9, 1, 2, 3, 9]), 1, 4);
  }
}

LiveSession _session(List<String> names) => LiveSession(
  id: 'photos',
  startTime: DateTime.utc(2026, 5, 28, 10),
  endTime: DateTime.utc(2026, 5, 28, 10, 10),
  settings: const SessionSettings(
    windowDuration: 3,
    confidenceThreshold: 25,
    inferenceRate: 1.0,
    speciesFilterMode: 'off',
  ),
  detections: [
    for (final name in names)
      DetectionRecord(
        scientificName: name,
        commonName: name,
        confidence: 0.8,
        timestamp: DateTime.utc(2026, 5, 28, 10, 1),
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads each photo once, under the current name', () async {
    final taxonomy = TaxonomyService()
      ..loadFromCsv(
        'birdnet_id,scientific_name,scientific_name_aliases,common_name\n'
        'BN02030,Cyanistes caeruleus,Parus caeruleus,Eurasian Blue Tit\n'
        'BN00002,Sitta europaea,,Eurasian Nuthatch',
      );
    final bundle = _Bundle();

    final photos = await loadReportPhotos(
      _session([
        'Parus caeruleus',
        'Cyanistes caeruleus',
        'Sitta europaea',
        'My own species',
      ]),
      taxonomy,
      bundle: bundle,
    );

    // The unreadable photo and the unknown species are left out.
    expect(photos, {
      'Cyanistes caeruleus':
          'data:image/webp;base64,${base64Encode([1, 2, 3])}',
    });
    expect(bundle.requested, [
      'assets/species_images/BN02030.webp',
      'assets/species_images/BN00002.webp',
    ]);
  });

  test('loads nothing without a taxonomy', () async {
    final bundle = _Bundle();
    expect(
      await loadReportPhotos(_session(['Parus major']), null, bundle: bundle),
      isEmpty,
    );
    expect(bundle.requested, isEmpty);
  });

  test('an exported report embeds the photo of each species', () async {
    // The bundled photos are build output and missing from a fresh checkout,
    // so each asset answers with its own path instead.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
      'flutter/assets',
      (message) async => message,
    );
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
    final taxonomy = TaxonomyService()
      ..loadFromCsv(File('assets/models/taxonomy.csv').readAsStringSync());
    // A species, an older name of one, and a sound class.
    final session = _session(['Parus major', 'Accipiter gentilis', 'Siren']);

    final path = await buildSessionExport(
      session,
      formats: const {'csv'},
      includeAudio: false,
      includeHtmlReport: true,
      taxonomy: taxonomy,
    );
    addTearDown(() => File(path!).deleteSync());

    final report = ZipDecoder()
        .decodeBytes(File(path!).readAsBytesSync())
        .firstWhere((f) => f.name.endsWith('_report.html'));
    final html = utf8.decode(report.content as List<int>);
    for (final d in session.detections) {
      final species = taxonomy.lookup(d.scientificName)!;
      expect(species.assetImagePath, startsWith('assets/species_images/BN'));
      final photo = base64Encode(utf8.encode(species.assetImagePath));
      expect(
        html,
        contains('<img src="data:image/webp;base64,$photo"'),
        reason: d.scientificName,
      );
    }
  });
}
