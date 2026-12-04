import 'package:flutter_test/flutter_test.dart';

import 'package:birdnet_live/shared/models/taxonomy_species.dart';
import 'package:birdnet_live/shared/utils/photo_credit.dart';

void main() {
  group('PhotoLicense.parse', () {
    test('a Creative Commons code without a version is 4.0 (iNaturalist)', () {
      final l = PhotoLicense.parse('cc-by-nc')!;
      expect(l.name, 'CC BY-NC');
      expect(l.url, 'https://creativecommons.org/licenses/by-nc/4.0/');
      expect(l.isPublicDomain, isFalse);
    });

    test('every Creative Commons variant the taxonomy uses', () {
      expect(PhotoLicense.parse('cc-by')!.name, 'CC BY');
      expect(PhotoLicense.parse('cc-by-sa')!.name, 'CC BY-SA');
      expect(PhotoLicense.parse('cc-by-nd')!.name, 'CC BY-ND');
      expect(PhotoLicense.parse('cc-by-nc-sa')!.name, 'CC BY-NC-SA');
      expect(
        PhotoLicense.parse('cc-by-nc-nd')!.url,
        'https://creativecommons.org/licenses/by-nc-nd/4.0/',
      );
    });

    test('a version, and a ported license with its region', () {
      final versioned = PhotoLicense.parse('cc-by-sa-2.5')!;
      expect(versioned.name, 'CC BY-SA 2.5');
      expect(versioned.url, 'https://creativecommons.org/licenses/by-sa/2.5/');

      final ported = PhotoLicense.parse('cc-by-sa-3.0-au')!;
      expect(ported.name, 'CC BY-SA 3.0 AU');
      expect(ported.url, 'https://creativecommons.org/licenses/by-sa/3.0/au/');
    });

    test('CC0, public domain, and the GFDL', () {
      expect(PhotoLicense.parse('cc0')!.name, 'CC0');
      expect(
        PhotoLicense.parse('cc0')!.url,
        'https://creativecommons.org/publicdomain/zero/1.0/',
      );

      final pd = PhotoLicense.parse('pd')!;
      expect(pd.isPublicDomain, isTrue);
      expect(pd.url, isNull);

      expect(PhotoLicense.parse('gfdl')!.name, 'GFDL');
      expect(
        PhotoLicense.parse('gfdl')!.url,
        'https://www.gnu.org/licenses/fdl-1.3.html',
      );
      expect(PhotoLicense.parse('gfdl-1.2')!.name, 'GFDL 1.2');
      expect(
        PhotoLicense.parse('gfdl-1.2')!.url,
        'https://www.gnu.org/licenses/fdl-1.2.html',
      );
    });

    test('an unknown code keeps its text, without a link', () {
      final l = PhotoLicense.parse('© Macaulay Library')!;
      expect(l.name, '© Macaulay Library');
      expect(l.url, isNull);
    });

    test('an empty code is no license', () {
      expect(PhotoLicense.parse(null), isNull);
      expect(PhotoLicense.parse(''), isNull);
      expect(PhotoLicense.parse('  '), isNull);
    });
  });

  group('PhotoCredit', () {
    test('an iNaturalist photo links to its license', () {
      const species = TaxonomySpecies(
        scientificName: 'Poecile atricapillus',
        commonName: 'Black-capped Chickadee',
        imageAuthor: 'Kent Ross',
        imageLicense: 'cc-by-nc',
        imageSource: 'iNaturalist',
      );
      final credit = PhotoCredit.of(species)!;
      expect(credit.author, 'Kent Ross');
      expect(credit.license!.name, 'CC BY-NC');
      expect(credit.source, 'iNaturalist');
      expect(credit.isMacaulay, isFalse);
      expect(credit.url, 'https://creativecommons.org/licenses/by-nc/4.0/');
    });

    test('a Macaulay Library photo links to its page', () {
      final credit = PhotoCredit.fromFields(
        author: 'Ryan Schain',
        license: '© Macaulay Library',
        source: 'Macaulay Library ML68039391',
      )!;
      expect(credit.isMacaulay, isTrue);
      expect(credit.macaulayAsset, '68039391');
      expect(credit.url, 'https://macaulaylibrary.org/asset/68039391');
    });

    test('a public domain photo without a photographer', () {
      final credit = PhotoCredit.fromFields(
        author: '',
        license: 'pd',
        source: 'Wikimedia',
      )!;
      expect(credit.author, isNull);
      expect(credit.license!.isPublicDomain, isTrue);
      expect(credit.url, isNull);
    });

    test('no credit when the taxonomy gives none', () {
      expect(PhotoCredit.fromFields(), isNull);
      expect(
        PhotoCredit.fromFields(author: ' ', license: '', source: null),
        isNull,
      );
      expect(
        PhotoCredit.of(
          const TaxonomySpecies(scientificName: 'Parus major', commonName: ''),
        ),
        isNull,
      );
    });
  });
}
