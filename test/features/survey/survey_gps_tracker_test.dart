// =============================================================================
// Survey GPS Tracker Tests — track filter and Android gps-provider fixes
// =============================================================================

import 'dart:math' as math;

import 'package:birdnet_live/core/services/gps_fix_stream.dart';
import 'package:birdnet_live/features/survey/survey_gps_tracker.dart';
import 'package:birdnet_live/shared/models/altitude_reference.dart';
import 'package:birdnet_live/shared/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2025, 7, 1, 8);
  const baseLat = 52.52;
  const baseLon = 13.405;
  const metersPerDegree = 111320.0;

  /// A fix [north]/[east] meters from the base, [seconds] after the start.
  GpsPoint fix(
    int seconds, {
    double north = 0,
    double east = 0,
    double? accuracy = 4,
  }) {
    return GpsPoint(
      latitude: baseLat + north / metersPerDegree,
      longitude:
          baseLon +
          east / (metersPerDegree * math.cos(baseLat * math.pi / 180)),
      accuracy: accuracy,
      timestamp: start.add(Duration(seconds: seconds)),
    );
  }

  test('the first fix is recorded right away', () {
    final tracker = SurveyGpsTracker();
    final recorded = <GpsPoint>[];
    tracker.onPoint = recorded.add;

    tracker.addFix(fix(0));

    expect(tracker.track, hasLength(1));
    expect(recorded, hasLength(1));
    expect(tracker.lastPoint, same(tracker.track.single));
  });

  test('a steady walk is kept, one fix behind until tracking stops', () async {
    final tracker = SurveyGpsTracker();
    for (var i = 0; i <= 5; i++) {
      tracker.addFix(fix(i * 10, north: i * 13.0));
    }

    expect(tracker.track, hasLength(5));
    // The newest fix still tags detections while it waits for confirmation.
    expect(
      tracker.lastPoint!.timestamp,
      start.add(const Duration(seconds: 50)),
    );

    await tracker.stopTracking();
    expect(tracker.track, hasLength(6));
    expect(tracker.distanceMeters, closeTo(65, 1));
  });

  test('an out-and-back position jump is dropped', () async {
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0));
    tracker.addFix(fix(10, north: 13));
    tracker.addFix(fix(20, north: 26, east: 70)); // the jump
    tracker.addFix(fix(30, north: 39));
    tracker.addFix(fix(40, north: 52));
    await tracker.stopTracking();

    expect(tracker.track, hasLength(4));
    expect(tracker.distanceMeters, closeTo(52, 1));
  });

  test('a right-angle turn is not mistaken for a jump', () async {
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0));
    tracker.addFix(fix(10, north: 13));
    tracker.addFix(fix(20, north: 13, east: 13));
    tracker.addFix(fix(30, north: 13, east: 26));
    await tracker.stopTracking();

    expect(tracker.track, hasLength(4));
  });

  test('standing still with a noisy signal adds no points', () async {
    final tracker = SurveyGpsTracker();
    const wander = [
      [0.0, 0.0],
      [9.0, -6.0],
      [-8.0, 7.0],
      [11.0, 4.0],
      [-5.0, -10.0],
    ];
    for (var i = 0; i < wander.length; i++) {
      tracker.addFix(
        fix(i * 10, north: wander[i][0], east: wander[i][1], accuracy: 15),
      );
    }
    await tracker.stopTracking();

    expect(tracker.track, hasLength(1));
    expect(tracker.distanceMeters, 0);
    expect(
      tracker.lastPoint!.timestamp,
      start.add(const Duration(seconds: 40)),
    );
  });

  test('a fix that implies an impossible speed is skipped', () async {
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0));
    tracker.addFix(fix(10, north: 300));
    await tracker.stopTracking();

    expect(tracker.track, hasLength(1));
    expect(tracker.lastPoint!.timestamp, start);
  });

  test('a run of speed outliers moves the track to where they are', () async {
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0));
    for (var i = 1; i <= 4; i++) {
      tracker.addFix(fix(i * 10, north: 3000, east: i * 13.0));
    }
    await tracker.stopTracking();

    expect(tracker.track.length, greaterThan(1));
    expect(
      tracker.lastPoint!.timestamp,
      start.add(const Duration(seconds: 40)),
    );
  });

  test('a fix in the same place records the held point', () {
    final tracker = SurveyGpsTracker();
    final recorded = <GpsPoint>[];
    tracker.onPoint = recorded.add;
    tracker.addFix(fix(0));
    tracker.addFix(fix(10, north: 13));
    expect(recorded, hasLength(1));

    tracker.addFix(fix(20, north: 14));

    expect(recorded, hasLength(2));
    expect(tracker.distanceMeters, closeTo(13, 0.5));
  });

  test('a fix stamped in the future does not stall the track', () async {
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0));
    tracker.addFix(fix(10, north: 13));
    tracker.addFix(fix(86400, north: 26));
    for (var i = 3; i <= 8; i++) {
      tracker.addFix(fix(i * 10, north: i * 13.0));
    }
    await tracker.stopTracking();

    expect(tracker.track.length, greaterThanOrEqualTo(7));
    expect(
      tracker.lastPoint!.timestamp,
      start.add(const Duration(seconds: 80)),
    );
  });

  test(
    'fixes arriving faster than the GPS interval make one point each',
    () async {
      final tracker = SurveyGpsTracker(intervalSeconds: 10);
      for (var s = 0; s <= 40; s += 2) {
        tracker.addFix(fix(s, north: s * 1.3));
      }
      await tracker.stopTracking();

      expect(tracker.track, hasLength(5));
    },
  );

  group('accuracy', () {
    test('a worse fix is ignored while a good one is recent', () async {
      final tracker = SurveyGpsTracker();
      tracker.addFix(fix(0));
      tracker.addFix(fix(10, north: 60, accuracy: 45));
      await tracker.stopTracking();

      expect(tracker.track, hasLength(1));
      expect(tracker.lastPoint!.timestamp, start);
    });

    test('the track continues with worse fixes once good ones stop', () async {
      final tracker = SurveyGpsTracker();
      tracker.addFix(fix(0));
      tracker.addFix(fix(70, north: 90, accuracy: 45));
      tracker.addFix(fix(140, north: 180, accuracy: 45));
      await tracker.stopTracking();

      expect(tracker.track, hasLength(3));
    });

    test('imprecise fixes alone still make a sparse track', () async {
      final tracker = SurveyGpsTracker();
      // The first minute is left for a better fix to arrive. After that,
      // under 40 m of movement stays inside the reported 40 m uncertainty.
      for (var i = 0; i <= 10; i++) {
        tracker.addFix(fix(i * 10, north: i * 13.0, accuracy: 40));
      }
      await tracker.stopTracking();

      expect(tracker.track, hasLength(2));
      expect(
        tracker.track.first.timestamp,
        start.add(const Duration(seconds: 60)),
      );
    });

    test('a coarse first fix does not become the track start', () async {
      final tracker = SurveyGpsTracker();
      tracker.addFix(fix(0, east: 60, accuracy: 60));
      // Still tags detections until something better arrives.
      expect(tracker.track, isEmpty);
      expect(tracker.lastPoint!.timestamp, start);

      for (var i = 1; i <= 5; i++) {
        tracker.addFix(fix(i * 10, north: (i - 1) * 13.0));
      }
      await tracker.stopTracking();

      expect(tracker.track, hasLength(5));
      expect(tracker.distanceMeters, closeTo(52, 1));
    });

    test('a coarse fix that agrees with a good one does not replace it', () {
      final tracker = SurveyGpsTracker();
      tracker.addFix(fix(0));
      tracker.addFix(fix(70, north: 400, accuracy: 500));
      expect(tracker.lastPoint!.timestamp, start);

      // Outside its own uncertainty: the device has moved.
      tracker.addFix(fix(140, north: 900, accuracy: 500));
      expect(
        tracker.lastPoint!.timestamp,
        start.add(const Duration(seconds: 140)),
      );
      expect(tracker.track, hasLength(1));
    });

    test('approximate location tags detections but draws no track', () async {
      final tracker = SurveyGpsTracker();
      tracker.addFix(fix(0, accuracy: 2000));
      tracker.addFix(fix(600, north: 1500, accuracy: 2000));
      await tracker.stopTracking();

      expect(tracker.track, isEmpty);
      expect(tracker.distanceMeters, 0);
      expect(
        tracker.lastPoint!.timestamp,
        start.add(const Duration(seconds: 600)),
      );
    });
  });

  group('fixes every second', () {
    /// Walk north at [speed] m/s with a fix per second. Every fix is off by
    /// a few meters; [jumpAt] seconds get a fix [jumpMeters] to the east.
    List<GpsPoint> walk({
      required int seconds,
      double speed = 1.3,
      double noise = 4,
      Set<int> jumpAt = const {},
      double jumpMeters = 90,
    }) {
      final random = math.Random(7);
      return [
        for (var s = 0; s <= seconds; s++)
          fix(
            s,
            north: s * speed + (random.nextDouble() - 0.5) * 2 * noise,
            east:
                (random.nextDouble() - 0.5) * 2 * noise +
                (jumpAt.contains(s) ? jumpMeters : 0),
            accuracy: 8 + random.nextDouble() * 6,
          ),
      ];
    }

    double eastOf(GpsPoint p) =>
        (p.longitude - baseLon) *
        metersPerDegree *
        math.cos(baseLat * math.pi / 180);

    test('one position per GPS interval', () async {
      final tracker = SurveyGpsTracker();
      walk(seconds: 120).forEach(tracker.addFix);
      await tracker.stopTracking();

      // 156 m at one position per 10 s, minus those the movement threshold
      // merges because they lie within their own accuracy.
      expect(tracker.track.length, inInclusiveRange(6, 14));
      expect(tracker.distanceMeters, closeTo(156, 12));
      for (final p in tracker.track) {
        expect(eastOf(p).abs(), lessThan(5));
      }
    });

    test('jumps of a few seconds do not reach the track', () async {
      final tracker = SurveyGpsTracker();
      walk(
        seconds: 240,
        jumpAt: {33, 34, 35, 71, 118, 119, 120, 121, 200, 201},
      ).forEach(tracker.addFix);
      await tracker.stopTracking();

      for (final p in tracker.track) {
        expect(eastOf(p).abs(), lessThan(6));
      }
      expect(tracker.distanceMeters, closeTo(312, 25));
    });

    test('standing still does not draw a scribble', () async {
      final tracker = SurveyGpsTracker();
      walk(seconds: 300, speed: 0, noise: 6).forEach(tracker.addFix);
      await tracker.stopTracking();

      // The first fix is shown as it comes, so it may lie a few meters off
      // the combined positions that follow.
      expect(tracker.track.length, lessThanOrEqualTo(2));
      expect(tracker.distanceMeters, lessThan(15));
    });

    test(
      'the freshest position for detections is at most one interval old',
      () {
        final tracker = SurveyGpsTracker();
        walk(seconds: 65).forEach(tracker.addFix);

        final age = start
            .add(const Duration(seconds: 65))
            .difference(tracker.lastPoint!.timestamp);
        expect(age, lessThanOrEqualTo(const Duration(seconds: 15)));
      },
    );
  });

  group('after a gap', () {
    test('the first fix after lost signal is the position right away', () {
      final tracker = SurveyGpsTracker();
      for (var s = 0; s <= 5; s++) {
        tracker.addFix(fix(s, north: s * 1.3));
      }
      tracker.addFix(fix(300, north: 300));

      expect(
        tracker.lastPoint!.timestamp,
        start.add(const Duration(seconds: 300)),
      );
    });

    test('fixes from before a run of imprecise ones are not reused', () {
      final tracker = SurveyGpsTracker();
      for (var s = 0; s <= 5; s++) {
        tracker.addFix(fix(s, north: s * 1.3, accuracy: 8));
      }
      for (var s = 6; s <= 66; s++) {
        tracker.addFix(fix(s, north: s * 1.3, accuracy: 40));
      }

      expect(
        tracker.lastPoint!.timestamp.isAfter(
          start.add(const Duration(seconds: 60)),
        ),
        isTrue,
      );
    });
  });

  group('combineFixes', () {
    test('a fix without a usable accuracy does not outrank the others', () {
      for (final unknown in <double?>[null, 0, -1]) {
        final combined = SurveyGpsTracker.combineFixes([
          for (var s = 0; s < 4; s++) fix(s, accuracy: 6),
          fix(4, north: 80, accuracy: unknown),
        ]);
        final north = (combined.latitude - baseLat) * metersPerDegree;
        expect(north.abs(), lessThan(1), reason: 'accuracy $unknown');
      }
    });

    test('fixes that all lack an accuracy are still combined', () {
      final combined = SurveyGpsTracker.combineFixes([
        for (var s = 0; s < 5; s++) fix(s, north: s.toDouble(), accuracy: null),
      ]);
      final north = (combined.latitude - baseLat) * metersPerDegree;
      expect(north, closeTo(2, 1.1));
      expect(combined.accuracy, isNull);
    });

    test('two fixes are averaged instead of dropping the newer one', () {
      final combined = SurveyGpsTracker.combineFixes([
        fix(0),
        fix(5, north: 6),
      ]);
      final north = (combined.latitude - baseLat) * metersPerDegree;
      expect(north, closeTo(3, 0.1));
      expect(combined.timestamp, start.add(const Duration(milliseconds: 2500)));
    });

    test('a single fix is returned unchanged', () {
      final only = fix(3, north: 5);
      expect(SurveyGpsTracker.combineFixes([only]), same(only));
    });

    test('ignores the fixes that disagree with the rest', () {
      final combined = SurveyGpsTracker.combineFixes([
        fix(1, north: 1),
        fix(2, north: 2, east: 120),
        fix(3, north: 3),
        fix(4, north: 4, east: 150),
        fix(5, north: 5),
      ]);

      expect(combined.longitude, closeTo(baseLon, 1e-6));
      expect(combined.accuracy, 4);
      expect(
        combined.timestamp.difference(start).inSeconds,
        inInclusiveRange(1, 5),
      );
    });

    test('ignores fixes much less accurate than the best one', () {
      final combined = SurveyGpsTracker.combineFixes([
        fix(1, accuracy: 5),
        fix(2, east: 30, accuracy: 18),
        fix(3, east: 30, accuracy: 19),
        fix(4, east: 30, accuracy: 19),
        fix(5, accuracy: 6),
      ]);

      expect(combined.longitude, closeTo(baseLon, 1e-6));
      expect(combined.accuracy, lessThan(7));
    });

    test('averages height over fixes with the same reference', () {
      GpsPoint withHeight(int seconds, double altitude) {
        final f = fix(seconds);
        return GpsPoint(
          latitude: f.latitude,
          longitude: f.longitude,
          accuracy: f.accuracy,
          altitude: altitude,
          altitudeAccuracy: 3,
          altitudeReference: AltitudeReference.wgs84Ellipsoid,
          timestamp: f.timestamp,
        );
      }

      final combined = SurveyGpsTracker.combineFixes([
        withHeight(1, 100),
        withHeight(2, 104),
        withHeight(3, 102),
      ]);

      expect(combined.altitude, closeTo(102, 2.1));
      expect(combined.altitudeAccuracy, 3);
      expect(combined.altitudeReference, AltitudeReference.wgs84Ellipsoid);
    });
  });

  test('a position far off the path for a whole interval is dropped', () async {
    // Shape of a jump recorded in the field: 180 m to the side, then back
    // onto the path 130 m further on.
    final tracker = SurveyGpsTracker();
    tracker.addFix(fix(0, accuracy: 15));
    tracker.addFix(fix(60, north: 20, accuracy: 15));
    tracker.addFix(fix(120, north: 20, east: -183, accuracy: 15));
    tracker.addFix(fix(180, north: 25, east: 136, accuracy: 15));
    tracker.addFix(fix(240, north: 60, east: 150, accuracy: 15));
    await tracker.stopTracking();

    expect(tracker.track, hasLength(4));
    expect(
      tracker.track.every(
        (p) =>
            (p.longitude - baseLon) *
                metersPerDegree *
                math.cos(baseLat * math.pi / 180) >
            -1,
      ),
      isTrue,
    );
  });

  group('gpsPointFromFix', () {
    test('maps a full fix and marks the height as ellipsoidal', () {
      final point = gpsPointFromFix({
        'lat': 52.5,
        'lon': 13.4,
        'acc': 3.5,
        'alt': 80.25,
        'vAcc': 2.0,
        't': start.millisecondsSinceEpoch,
      });

      expect(point.latitude, 52.5);
      expect(point.longitude, 13.4);
      expect(point.accuracy, 3.5);
      expect(point.altitude, 80.25);
      expect(point.altitudeAccuracy, 2.0);
      expect(point.altitudeReference, AltitudeReference.wgs84Ellipsoid);
      expect(point.timestamp, start);
      expect(point.measured, isTrue);
    });

    test('leaves height fields empty when the fix has no height', () {
      final point = gpsPointFromFix({
        'lat': 52,
        'lon': 13,
        't': start.millisecondsSinceEpoch,
      });

      expect(point.accuracy, isNull);
      expect(point.altitude, isNull);
      expect(point.altitudeAccuracy, isNull);
      expect(point.altitudeReference, isNull);
    });
  });
}
