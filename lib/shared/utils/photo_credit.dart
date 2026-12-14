// =============================================================================
// Photo Credit — photographer, license, and source of a species photo
// =============================================================================
//
// The bundled species photos come from the BirdNET taxonomy: most from
// iNaturalist under Creative Commons licenses, the rest from Wikimedia Commons
// or © Macaulay Library. Their licenses ask for the photographer and the
// license wherever a photo is shown. [PhotoCredit.of] turns a taxonomy
// entry's `image_author`, `image_license`, and `image_source` into the credit
// the species details and the HTML report show. Only the report links the
// license; the app shows it as plain text.
//
// ### Usage
//
// ```dart
// final credit = PhotoCredit.of(species); // null without a credit
// credit?.license?.name; // "CC BY-NC"
// credit?.url;           // the license's page, or the Macaulay photo's page
// ```
// =============================================================================

import '../models/taxonomy_species.dart';

/// A photo license, as the species details show it.
class PhotoLicense {
  const PhotoLicense({
    required this.name,
    this.url,
    this.isPublicDomain = false,
  });

  /// Short name, such as "CC BY-NC" or "CC BY-SA 3.0 AU".
  ///
  /// Empty for a public domain photo: the UI shows its localized label instead.
  final String name;

  /// The license's page, or null when there is none to link to.
  final String? url;

  /// Whether the photo is in the public domain (taxonomy code `pd`).
  final bool isPublicDomain;

  static final _creativeCommons = RegExp(
    r'^cc-(by(?:-nc)?(?:-sa|-nd)?)(?:-(\d\.\d)(?:-([a-z]{2}))?)?$',
  );
  static final _gfdl = RegExp(r'^gfdl(?:-(\d\.\d))?$');

  /// Parses a taxonomy license code, such as `cc-by-nc`, `cc-by-sa-3.0-au`,
  /// `cc0`, `pd`, `gfdl-1.2`, or `© Macaulay Library`.
  ///
  /// Creative Commons codes without a version are iNaturalist's, whose
  /// licenses are version 4.0. An unknown code keeps its text, without a
  /// link. Returns null for an empty code.
  static PhotoLicense? parse(String? code) {
    final text = code?.trim() ?? '';
    if (text.isEmpty) return null;
    final lower = text.toLowerCase();

    final cc = _creativeCommons.firstMatch(lower);
    if (cc != null) {
      final kind = cc.group(1)!;
      final version = cc.group(2);
      final region = cc.group(3);
      final name = StringBuffer('CC ${kind.toUpperCase()}');
      if (version != null) name.write(' $version');
      if (region != null) name.write(' ${region.toUpperCase()}');
      return PhotoLicense(
        name: name.toString(),
        url:
            'https://creativecommons.org/licenses/$kind/${version ?? '4.0'}/'
            '${region != null ? '$region/' : ''}',
      );
    }
    if (lower == 'cc0') {
      return const PhotoLicense(
        name: 'CC0',
        url: 'https://creativecommons.org/publicdomain/zero/1.0/',
      );
    }
    if (lower == 'pd') {
      return const PhotoLicense(name: '', isPublicDomain: true);
    }
    final gfdl = _gfdl.firstMatch(lower);
    if (gfdl != null) {
      final version = gfdl.group(1);
      return PhotoLicense(
        name: version != null ? 'GFDL $version' : 'GFDL',
        // Without a version there is no one license text to link to.
        url: version != null
            ? 'https://www.gnu.org/licenses/fdl-$version.html'
            : null,
      );
    }
    return PhotoLicense(name: text);
  }
}

/// The credit of a species photo.
class PhotoCredit {
  const PhotoCredit({
    this.author,
    this.license,
    this.source,
    this.macaulayAsset,
  });

  /// The photographer.
  final String? author;

  /// The photo's license.
  final PhotoLicense? license;

  /// Where the photo comes from, such as "iNaturalist" or "Wikimedia".
  final String? source;

  /// The Macaulay Library asset number, for a Macaulay Library photo.
  ///
  /// Such a photo is credited as Macaulay Library credits its photos:
  /// "© photographer / Macaulay Library", linked to the photo's page.
  final String? macaulayAsset;

  static final _macaulaySource = RegExp(r'^Macaulay Library ML(\d+)$');

  /// Whether this is a Macaulay Library photo.
  bool get isMacaulay => macaulayAsset != null;

  /// The page the credit links to: the Macaulay Library photo's page, or the
  /// license's page. Null when there is none.
  String? get url => isMacaulay
      ? 'https://macaulaylibrary.org/asset/$macaulayAsset'
      : license?.url;

  /// The credit of [species]' photo, or null when the taxonomy gives none.
  static PhotoCredit? of(TaxonomySpecies species) => fromFields(
    author: species.imageAuthor,
    license: species.imageLicense,
    source: species.imageSource,
  );

  /// The credit from the taxonomy's `image_author`, `image_license`, and
  /// `image_source`, or null when all three are empty.
  static PhotoCredit? fromFields({
    String? author,
    String? license,
    String? source,
  }) {
    String? nonEmpty(String? s) =>
        (s == null || s.trim().isEmpty) ? null : s.trim();
    final a = nonEmpty(author);
    final l = PhotoLicense.parse(license);
    final s = nonEmpty(source);
    if (a == null && l == null && s == null) return null;
    final asset = s == null ? null : _macaulaySource.firstMatch(s)?.group(1);
    return PhotoCredit(author: a, license: l, source: s, macaulayAsset: asset);
  }
}
