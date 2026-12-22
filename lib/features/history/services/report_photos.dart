// =============================================================================
// Report Photos — species photos embedded in the HTML report
// =============================================================================
//
// The report carries the app's own bundled photos instead of linking to the
// BirdNET taxonomy API. The API serves whatever photo its latest release has
// under the same address, so a linked photo could change after the export and
// then appear under the credit of the photographer it replaced. An embedded
// photo stays with the credit written next to it, and it needs no internet.
// =============================================================================

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../../../shared/services/taxonomy_service.dart';
import '../../live/live_session.dart';

/// Loads the bundled photo of every species detected in [session].
///
/// Returns `data:` URIs keyed by the species' current scientific name, which
/// is how the report groups its species cards. A species the taxonomy does
/// not know, or whose photo cannot be read, is left out; its card then shows
/// a placeholder without a credit.
Future<Map<String, String>> loadReportPhotos(
  LiveSession session,
  TaxonomyService? taxonomy, {
  AssetBundle? bundle,
}) async {
  if (taxonomy == null) return const {};
  final source = bundle ?? rootBundle;
  final photos = <String, String>{};
  final names = {
    for (final d in session.detections)
      taxonomy.canonicalScientificName(d.scientificName),
  };
  for (final name in names) {
    final species = taxonomy.lookup(name);
    if (species?.birdnetId == null) continue;
    try {
      final data = await source.load(species!.assetImagePath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      photos[name] = 'data:image/webp;base64,${base64Encode(bytes)}';
    } catch (e) {
      // A missing photo must not cost the user the export.
      debugPrint('[ReportPhotos] no photo for $name: $e');
    }
  }
  return photos;
}
