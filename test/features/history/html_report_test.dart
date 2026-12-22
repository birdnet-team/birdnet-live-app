import 'package:flutter_test/flutter_test.dart';

import 'package:birdnet_live/features/history/html_report.dart';
import 'package:birdnet_live/features/live/live_session.dart';
import 'package:birdnet_live/shared/models/altitude_reference.dart';
import 'package:birdnet_live/shared/models/gps_point.dart';
import 'package:birdnet_live/shared/models/weather_snapshot.dart';
import 'package:birdnet_live/shared/services/taxonomy_service.dart';

/// Stands in for an embedded photo.
const _photo = 'data:image/webp;base64,UklGRg==';

LiveSession _sessionWithDetections() {
  final session = LiveSession(
    id: 'session-1',
    type: SessionType.survey,
    startTime: DateTime.utc(2026, 5, 28, 10, 0, 0),
    endTime: DateTime.utc(2026, 5, 28, 10, 15, 0),
    customName: 'Morning <script>alert(1)</script>',
    locationName: 'Forest & Wetland',
    latitude: 50.1234,
    longitude: 8.5678,
    observerName: 'A & B',
    settings: const SessionSettings(
      windowDuration: 3,
      confidenceThreshold: 25,
      inferenceRate: 1.0,
      speciesFilterMode: 'off',
      sensitivity: 1.2,
      poolingMode: 'avg',
      poolingWindows: 3,
      gainLinear: 1.5,
      highPassHz: 200,
    ),
    gpsTrack: [
      GpsPoint(
        latitude: 50.1234,
        longitude: 8.5678,
        timestamp: DateTime.utc(2026, 5, 28, 10, 0, 0),
      ),
    ],
    detections: [
      DetectionRecord(
        scientificName: 'Turdus merula',
        commonName: 'Common <Blackbird>',
        confidence: 0.8,
        timestamp: DateTime.utc(2026, 5, 28, 10, 1, 0),
        latitude: 50.1234,
        longitude: 8.5678,
        note: 'note with <b>tag</b> & symbols',
        reviewStatus: ReviewStatus.confirmed,
        reviewedAt: DateTime.utc(2026, 5, 28, 10, 1, 30),
      ),
    ],
  );
  session.weather = WeatherSnapshot(
    fetchedAt: DateTime.utc(2026, 5, 28, 10, 0, 0),
    temperatureC: 16.2,
    windSpeedMs: 3.0,
    windDirectionDeg: 200,
  );
  return session;
}

void main() {
  group('buildHtmlReport', () {
    test('includes altitude metadata for session, detection, and track', () {
      final session = _sessionWithDetections()..altitude = 42.5;
      session.altitudeReference = AltitudeReference.meanSeaLevel;
      session.detections[0] = DetectionRecord(
        scientificName: 'Turdus merula',
        commonName: 'Blackbird',
        confidence: 0.8,
        timestamp: DateTime.utc(2026, 5, 28, 10, 1),
        latitude: 50.1234,
        longitude: 8.5678,
        altitude: 41.5,
        altitudeReference: AltitudeReference.meanSeaLevel,
      );
      session.gpsTrack[0] = GpsPoint(
        latitude: 50.1234,
        longitude: 8.5678,
        timestamp: DateTime.utc(2026, 5, 28, 10),
        altitude: 42.5,
        altitudeReference: AltitudeReference.meanSeaLevel,
      );

      final html = buildHtmlReport(session);
      expect(html, contains('"sessionAltitude":42.5'));
      expect(html, contains('"alt":41.5'));
      expect(html, contains('"trackAltitude":[{"alt":42.5'));
      expect(html, contains('"altRef":"meanSeaLevel"'));
    });

    test('explains background stop reasons in the report', () {
      final live = _sessionWithDetections()
        ..type = SessionType.live
        ..stopReason = SessionStopReason.backgroundLimit;
      final count = _sessionWithDetections()
        ..type = SessionType.pointCount
        ..stopReason = SessionStopReason.backgrounded;

      expect(buildHtmlReport(live), contains('Background time limit reached'));
      expect(buildHtmlReport(count), contains('App went to background'));
    });

    test('renders escaped fields, map section, and encoded clip names', () {
      final html = buildHtmlReport(
        _sessionWithDetections(),
        clipFileMap: const {0: 'clip #1.wav'},
      );

      expect(html, contains('Morning &lt;script&gt;alert(1)&lt;/script&gt;'));
      expect(html, contains('Forest &amp; Wetland'));
      expect(html, contains('Common &lt;Blackbird&gt;'));
      expect(html, contains('note with &lt;b&gt;tag&lt;/b&gt; &amp; symbols'));
      expect(html, contains('id="map"'));
      expect(html, contains('clip%20%231.wav'));
      expect(html, contains('Confirmed'));
      expect(html, contains('Recording settings'));
    });

    test('badges a rejected detection and leaves unreviewed ones bare', () {
      // Match the rendered pill, not the class name — both CSS rules are in
      // the stylesheet of every report regardless of review state.
      const rejectedPill = '<span class="occ-rejected">Rejected</span>';
      const confirmedPill = '<span class="occ-confirmed">Confirmed</span>';

      final session = _sessionWithDetections();
      session.detections.single.markRejected(
        at: DateTime.utc(2026, 5, 28, 10, 1, 30),
      );
      final rejected = buildHtmlReport(session);
      expect(rejected, contains(rejectedPill));
      expect(rejected, isNot(contains(confirmedPill)));

      session.detections.single.clearReview();
      final bare = buildHtmlReport(session);
      expect(bare, isNot(contains(rejectedPill)));
      expect(bare, isNot(contains(confirmedPill)));
    });

    test('renders full recording player when audioFileName is provided', () {
      final html = buildHtmlReport(
        _sessionWithDetections(),
        audioFileName: 'full session #1.wav',
      );

      expect(html, contains('Full recording'));
      expect(html, contains('full%20session%20%231.wav'));
      expect(html, contains('class="audio-player"'));
      expect(html, contains('class="custom-player"'));
    });

    test('renders compact inference metadata in footer when provided', () {
      final html = buildHtmlReport(
        _sessionWithDetections(),
        metadata: const {
          'app': {'version': '1.2.3', 'buildNumber': '45'},
          'audioModel': {
            'name': 'BirdNET Test Audio',
            'version': '3.0',
            'speciesCount': 5250,
            'audio': {'sampleRate': 32000},
          },
          'geoModel': {
            'name': 'BirdNET Test Geo',
            'version': '3.0.1',
            'speciesCount': 5250,
          },
          'settings': {
            'analysis': {
              'windowDurationSeconds': 3,
              'confidenceThresholdPercent': 25,
              'inferenceRateHz': 1.0,
              'speciesFilterMode': 'geoMerge',
              'sensitivity': 1.2,
              'poolingMode': 'avg',
              'poolingWindows': 3,
            },
            'audio': {
              'gainLinear': 1.5,
              'highPassHz': 200,
              'clipContextSeconds': 2,
            },
          },
        },
      );

      expect(html, contains('Analysis context'));
      expect(html, contains('v1.2.3 build 45'));
      expect(html, contains('BirdNET Test Audio | v3.0 | 5250 species'));
      expect(html, contains('32000 Hz'));
      expect(html, contains('BirdNET Test Geo | v3.0.1 | 5250 species'));
      expect(
        html,
        contains('3s window | 25% min confidence | 1 Hz | sensitivity 1.2'),
      );
      // The report deliberately omits pooling, species filter, and audio
      // preprocessing — those live only in the exported JSON metadata.
      expect(html, isNot(contains('species filter')));
      expect(html, isNot(contains('pooling avg')));
      expect(html, isNot(contains('Audio preprocessing')));
      expect(html, isNot(contains('high-pass 200 Hz')));
    });

    test('shows the taxonomy the BirdNET IDs refer to in the footer', () {
      final html = buildHtmlReport(
        _sessionWithDetections(),
        metadata: const {
          'taxonomy': {
            'name': 'BirdNET+ Taxonomy v0.5-Nov2026',
            'version': '0.5-Nov2026',
          },
        },
      );
      final split = buildHtmlReport(
        _sessionWithDetections(),
        metadata: const {
          'taxonomy': {'name': 'Test Taxonomy', 'version': '0.9'},
        },
      );

      expect(
        html,
        contains(
          '<span class="label">Taxonomy</span>'
          '<span class="value">BirdNET+ Taxonomy v0.5-Nov2026</span>',
        ),
      );
      expect(
        split,
        contains('<span class="value">Test Taxonomy | v0.9</span>'),
      );
      expect(
        buildHtmlReport(_sessionWithDetections()),
        isNot(contains('<span class="label">Taxonomy</span>')),
      );
    });

    test('species cards carry the BirdNET ID when the species resolves', () {
      // `Parus caeruleus` is an older name for the `Cyanistes caeruleus` row,
      // the way a detection stored by an earlier app version resolves.
      final taxonomy = TaxonomyService()
        ..loadFromCsv(
          'birdnet_id,scientific_name,scientific_name_aliases,common_name\n'
          'BN07148,Turdus merula,,Eurasian Blackbird\n'
          'BN02030,Cyanistes caeruleus,Parus caeruleus,Eurasian Blue Tit',
        );
      DetectionRecord det(String sci, String common, int minute) =>
          DetectionRecord(
            scientificName: sci,
            commonName: common,
            confidence: 0.8,
            timestamp: DateTime.utc(2026, 5, 28, 10, minute),
          );
      final session = LiveSession(
        id: 'id-session',
        startTime: DateTime.utc(2026, 5, 28, 10),
        endTime: DateTime.utc(2026, 5, 28, 10, 10),
        settings: const SessionSettings(
          windowDuration: 3,
          confidenceThreshold: 25,
          inferenceRate: 1.0,
          speciesFilterMode: 'off',
        ),
        detections: [
          det('Turdus merula', 'Eurasian Blackbird', 1),
          det('Parus caeruleus', 'Blue Tit', 2),
          det('', 'Distant drumming', 3),
          det('Unknown species', 'Unknown species', 4),
        ],
      );

      final html = buildHtmlReport(session, taxonomy: taxonomy);

      expect(
        html,
        contains('data-sci="turdus merula" data-birdnet-id="BN07148"'),
      );
      expect(html, contains('<span class="birdnet-id">BN07148</span>'));
      expect(
        html,
        contains('data-sci="cyanistes caeruleus" data-birdnet-id="BN02030"'),
      );
      expect(html, contains('<span class="birdnet-id">BN02030</span>'));
      expect('data-birdnet-id='.allMatches(html), hasLength(2));
      expect('<span class="birdnet-id">'.allMatches(html), hasLength(2));
      expect('"birdnetId":'.allMatches(html), hasLength(2));
      expect(html, contains('"birdnetId":"BN02030"'));

      final bare = buildHtmlReport(session);
      expect(bare, isNot(contains('data-birdnet-id=')));
      expect(bare, isNot(contains('"birdnetId"')));
    });

    test('an older and a current name of one species share a card', () {
      // A Survey resumed after a model update holds both names.
      final taxonomy = TaxonomyService()
        ..loadFromCsv(
          'birdnet_id,scientific_name,scientific_name_aliases,common_name\n'
          'BN02030,Cyanistes caeruleus,Parus caeruleus,Eurasian Blue Tit',
        );
      DetectionRecord det(String sci, int minute) => DetectionRecord(
        scientificName: sci,
        commonName: 'Blue Tit',
        confidence: 0.8,
        timestamp: DateTime.utc(2026, 5, 28, 10, minute),
      );
      final session = LiveSession(
        id: 'resumed-session',
        startTime: DateTime.utc(2026, 5, 28, 10),
        endTime: DateTime.utc(2026, 5, 28, 10, 10),
        settings: const SessionSettings(
          windowDuration: 3,
          confidenceThreshold: 25,
          inferenceRate: 1.0,
          speciesFilterMode: 'off',
        ),
        detections: [det('Parus caeruleus', 1), det('Cyanistes caeruleus', 2)],
      );

      final html = buildHtmlReport(
        session,
        taxonomy: taxonomy,
        speciesPhotos: const {'Cyanistes caeruleus': _photo},
      );

      expect('data-sci="cyanistes caeruleus"'.allMatches(html), hasLength(1));
      expect(html, isNot(contains('data-sci="parus caeruleus"')));
      // The photo is embedded once, however many detections share it.
      expect(_photo.allMatches(html), hasLength(1));

      // Without a taxonomy the stored names are all there is to go by.
      final bare = buildHtmlReport(session);
      expect(bare, contains('data-sci="parus caeruleus"'));
      expect(bare, contains('data-sci="cyanistes caeruleus"'));
    });

    test('species cards credit their photo', () {
      final taxonomy = TaxonomyService()
        ..loadFromCsv(
          'birdnet_id,scientific_name,scientific_name_aliases,common_name,'
          'image_author,image_license,image_source\n'
          'BN07148,Turdus merula,,Eurasian Blackbird,'
          'Kent <Ross>,cc-by-sa-3.0-au,iNaturalist\n'
          'BN02030,Cyanistes caeruleus,,Eurasian Blue Tit,'
          'Ryan Schain,© Macaulay Library,Macaulay Library ML68039391\n'
          'BN00001,Erithacus rubecula,,European Robin,,pd,Wikimedia\n'
          'BN00002,Sitta europaea,,Eurasian Nuthatch,,,',
        );
      DetectionRecord det(String sci, int minute) => DetectionRecord(
        scientificName: sci,
        commonName: sci,
        confidence: 0.8,
        timestamp: DateTime.utc(2026, 5, 28, 10, minute),
      );
      final session = LiveSession(
        id: 'credit-session',
        startTime: DateTime.utc(2026, 5, 28, 10),
        endTime: DateTime.utc(2026, 5, 28, 10, 10),
        settings: const SessionSettings(
          windowDuration: 3,
          confidenceThreshold: 25,
          inferenceRate: 1.0,
          speciesFilterMode: 'off',
        ),
        detections: [
          det('Turdus merula', 1),
          det('Cyanistes caeruleus', 2),
          det('Erithacus rubecula', 3),
          det('Sitta europaea', 4),
        ],
      );

      final html = buildHtmlReport(
        session,
        taxonomy: taxonomy,
        speciesPhotos: {
          for (final d in session.detections) d.scientificName: _photo,
        },
      );

      expect(
        html,
        contains(
          'Photo: Kent &lt;Ross&gt; &middot; '
          '<a href="https://creativecommons.org/licenses/by-sa/3.0/au/"'
          ' target="_blank" rel="noopener">CC\u00A0BY-SA\u00A03.0\u00A0AU</a>'
          ' &middot; iNaturalist</div>',
        ),
      );
      expect(
        html,
        contains(
          'Photo: <a href="https://macaulaylibrary.org/asset/68039391"'
          ' target="_blank" rel="noopener">© Ryan Schain / Macaulay Library</a>'
          '</div>',
        ),
      );
      expect(html, contains('Photo: Public domain &middot; Wikimedia</div>'));
      // The nuthatch has no credit data, so its card has no credit line.
      expect('<div class="photo-credit"'.allMatches(html), hasLength(3));
      expect(html, contains('each is credited on its species card'));

      // A card without a photo must not name a photographer.
      final bare = buildHtmlReport(session, taxonomy: taxonomy);
      expect(
        '<div class="placeholder">No image</div>'.allMatches(bare),
        hasLength(4),
      );
      expect(bare, isNot(contains('<div class="photo-credit"')));
      expect(bare, isNot(contains('Species photos by their photographers')));
    });

    test('a report without detections has no photo note', () {
      final session = LiveSession(
        id: 'empty-session',
        startTime: DateTime.utc(2026, 5, 28, 10),
        endTime: DateTime.utc(2026, 5, 28, 10, 10),
        settings: const SessionSettings(
          windowDuration: 3,
          confidenceThreshold: 25,
          inferenceRate: 1.0,
          speciesFilterMode: 'off',
        ),
      );

      final html = buildHtmlReport(session);

      expect(html, isNot(contains('Species photos by their photographers')));
      expect(html, contains('Species data &copy;'));
    });

    test(
      'defaults report cards to collapsed confidence order with audio first',
      () {
        final session = LiveSession(
          id: 'sort-session',
          startTime: DateTime.utc(2026, 5, 28, 10, 0, 0),
          endTime: DateTime.utc(2026, 5, 28, 10, 10, 0),
          settings: const SessionSettings(
            windowDuration: 3,
            confidenceThreshold: 25,
            inferenceRate: 1.0,
            speciesFilterMode: 'off',
          ),
          detections: [
            DetectionRecord(
              scientificName: 'Species alpha',
              commonName: 'Alpha',
              confidence: 0.95,
              timestamp: DateTime.utc(2026, 5, 28, 10, 1, 0),
            ),
            DetectionRecord(
              scientificName: 'Species beta',
              commonName: 'Beta',
              confidence: 0.60,
              timestamp: DateTime.utc(2026, 5, 28, 10, 2, 0),
            ),
            DetectionRecord(
              scientificName: 'Species beta',
              commonName: 'Beta',
              confidence: 0.70,
              timestamp: DateTime.utc(2026, 5, 28, 10, 3, 0),
            ),
          ],
        );

        final html = buildHtmlReport(
          session,
          clipFileMap: const {1: 'beta.wav'},
        );

        expect(html, contains('Detection timeline'));
        expect(html, contains('"timeline":{"bins":'));
        expect(html, contains('<div class="detection collapsed"'));
        expect(
          html,
          contains(
            '<button class="sort-btn active" data-sort="conf">Confidence',
          ),
        );
        expect(html, contains('sortDetections(\'conf\')'));
        expect(html, contains('data-has-audio="1"'));
        expect(html, contains('data-has-audio="0"'));
        expect(html, contains('class="audio-player"'));

        final betaIndex = html.indexOf('data-common="beta"');
        final alphaIndex = html.indexOf('data-common="alpha"');
        expect(betaIndex, isNonNegative);
        expect(alphaIndex, isNonNegative);
        expect(betaIndex, lessThan(alphaIndex));
      },
    );

    test('renders empty-state text for sessions without detections', () {
      final session = LiveSession(
        id: 'empty',
        startTime: DateTime.utc(2026, 5, 28, 10, 0, 0),
        endTime: DateTime.utc(2026, 5, 28, 10, 1, 0),
        settings: const SessionSettings(
          windowDuration: 3,
          confidenceThreshold: 25,
          inferenceRate: 1.0,
          speciesFilterMode: 'off',
        ),
      );

      final html = buildHtmlReport(session);

      expect(html, contains('No detections recorded.'));
      expect(html, isNot(contains('id="map"')));
    });

    // Opening a report must not contact any server: photos are embedded and
    // the map waits for the reader's go-ahead.
    group('asks before loading external content', () {
      test('no photo, map library, or tile is referenced as a resource', () {
        final html = buildHtmlReport(
          _sessionWithDetections(),
          speciesPhotos: const {'Turdus merula': _photo},
        );

        expect(html, contains('<img src="$_photo"'));
        expect(html, isNot(contains('<img src="http')));
        expect(html, isNot(contains('data-src')));
        expect(html, isNot(contains('taxonomy/api/image')));
        expect(html, isNot(contains('<link rel="stylesheet"')));
        expect(html, isNot(contains('<script src=')));
        // Leaflet is added by script, still pinned to its hashes.
        expect(
          html,
          contains(
            "css.integrity = "
            "'sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY='",
          ),
        );
        expect(
          html,
          contains(
            "js.integrity = "
            "'sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo='",
          ),
        );
        // The map is drawn by loadMap(), never straight from the boot code.
        final boot = html.substring(html.indexOf('/* -- Boot'));
        expect(boot, contains('initMapConsent();'));
        expect(boot, isNot(contains('initMap(')));
      });

      test('prompt names the services and offers to remember the answer', () {
        final html = buildHtmlReport(_sessionWithDetections());

        expect(html, contains('<code>unpkg.com</code>'));
        expect(html, contains('<code>tile.openstreetmap.org</code>'));
        expect(html, contains('Load map</button>'));
        expect(html, contains('id="map-remember"'));
        expect(html, contains('id="map-forget"'));
        expect(html, contains('<div id="map" hidden></div>'));
        expect(html, contains('id="map-consent"'));
      });

      test('a report without a position has no prompt', () {
        final session = LiveSession(
          id: 'empty',
          startTime: DateTime.utc(2026, 5, 28, 10, 0, 0),
          endTime: DateTime.utc(2026, 5, 28, 10, 1, 0),
          settings: const SessionSettings(
            windowDuration: 3,
            confidenceThreshold: 25,
            inferenceRate: 1.0,
            speciesFilterMode: 'off',
          ),
        );

        final html = buildHtmlReport(session);

        expect(html, isNot(contains('id="map-consent"')));
      });
    });

    // The report is opened from disk far more often than it is served, so the
    // remote pieces (Leaflet, OSM tiles) have to be able to fail without
    // leaving the reader stuck. See the v1.0.2 bug reports.
    group('degrades gracefully when remote resources are blocked', () {
      test('map card carries a static OpenStreetMap link and notice slot', () {
        final html = buildHtmlReport(_sessionWithDetections());

        // Plain anchor: must not depend on Leaflet or the tile service.
        expect(html, contains('class="map-osm-link"'));
        expect(
          html,
          contains('openstreetmap.org/?mlat=50.12340&amp;mlon=8.56780'),
        );
        expect(html, contains('id="map-notice"'));
        // Tile requests are made identical across browsers.
        expect(html, contains("referrerPolicy: 'no-referrer'"));
        expect(html, contains("tiles.on('tileerror'"));
      });

      test('omits the OpenStreetMap link when the session has no position', () {
        final session = LiveSession(
          id: 'no-gps',
          startTime: DateTime.utc(2026, 5, 28, 10, 0, 0),
          endTime: DateTime.utc(2026, 5, 28, 10, 1, 0),
          settings: const SessionSettings(
            windowDuration: 3,
            confidenceThreshold: 25,
            inferenceRate: 1.0,
            speciesFilterMode: 'off',
          ),
        );

        final html = buildHtmlReport(session);

        expect(html, isNot(contains('class="map-osm-link"')));
      });

      test('audio cards carry a notice slot for missing files', () {
        final html = buildHtmlReport(
          _sessionWithDetections(),
          audioFileName: 'full.wav',
        );

        // One beside the full recording, one in the detections card.
        expect(
          RegExp('class="notice audio-notice"').allMatches(html).length,
          2,
        );
        expect(html, contains("audio.addEventListener('error'"));
        expect(html, contains('extract the whole archive'));
      });
    });
  });
}
