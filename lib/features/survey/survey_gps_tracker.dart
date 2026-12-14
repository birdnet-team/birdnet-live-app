// =============================================================================
// Survey GPS Tracker — Periodic GPS logging for survey transects
// =============================================================================
//
// Wraps [geolocator] to provide a stream of GPS positions during a survey.
//
//   - Appends [GpsPoint] entries to the session's GPS track.
//   - Computes cumulative distance walked (Haversine via [latlong2]).
//   - Operates in two modes:
//       * **Continuous** — a stream of fixes. On Android these come from the
//         platform `gps` provider (see gps_fix_stream.dart), with geolocator
//         as the fallback when precise satellite fixes are not available. On
//         iOS and Windows they come from geolocator at best accuracy.
//       * **Manual GPS** — single fixes on demand when the app is foregrounded.
//   - The receiver is asked for a fix every second and kept tracking. A
//     receiver that is woken only once per GPS interval has to find its
//     position again each time, and under trees those single fixes are tens
//     of meters off while claiming to be accurate.
//   - Every fix passes the same filter on every platform ([addFix]): an
//     accuracy gate that degrades instead of failing, then all fixes of one
//     GPS interval are combined into one position that ignores the ones that
//     disagree with the rest, then a movement threshold that scales with the
//     reported accuracy and removal of out-and-back spikes.
//   - Track simplification (Douglas-Peucker) runs at finalization time.
//
// All position handling is done in WGS84 (EPSG:4326).
// =============================================================================

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/services/gps_fix_stream.dart';
import '../../core/services/location_service.dart';
import '../../shared/models/gps_point.dart';

/// Tracks GPS position during a survey and maintains the track + distance.
class SurveyGpsTracker {
  SurveyGpsTracker({this.intervalSeconds = defaultIntervalSeconds});

  /// The interval every Survey uses. It is fixed: the receiver runs all
  /// the time anyway, so a longer interval would save no battery and only
  /// give a coarser track.
  static const int defaultIntervalSeconds = 10;

  /// Interval between track positions (seconds).
  ///
  /// Not the rate the receiver runs at: providers are asked for a fix every
  /// [_receiverInterval], and [addFix] combines the fixes of one interval
  /// into one position.
  ///
  /// No distance filter is requested from any provider: [addFix] applies the
  /// movement threshold itself, and it needs the fixes of a stationary
  /// observer to confirm a held point and to tell "standing still" from
  /// "no good fix anymore".
  final int intervalSeconds;

  /// Accumulated GPS track.
  final List<GpsPoint> track = [];

  /// Total distance walked in meters.
  double distanceMeters = 0;

  /// Latest accepted fix (for tagging detections).
  ///
  /// Includes fixes too close to [track]'s last point to be recorded, so a
  /// stationary observer still gets the freshest height, and fixes too coarse
  /// for a track when nothing better is available; speed outliers are
  /// excluded. Not age-gated: the exported fix time lets consumers judge
  /// staleness.
  GpsPoint? get lastPoint => _latestFix;

  GpsPoint? _latestFix;

  StreamSubscription<Object?>? _positionSub;

  /// Whether the tracker is actively listening to GPS.
  bool get isTracking => _positionSub != null;

  /// Called whenever a new GPS point is recorded.
  void Function(GpsPoint point)? onPoint;

  /// Every fix as the provider delivered it, kept in debug builds only, so a
  /// walk can be replayed through the filter afterwards.
  final List<GpsPoint> rawFixes = [];

  /// Pre-populate the track with points from an existing session (resume).
  ///
  /// Also recalculates total distance so the tracker continues seamlessly.
  void seedTrack(List<GpsPoint> existingTrack) {
    track
      ..clear()
      ..addAll(existingTrack);
    _latestFix = track.where((point) => point.measured).lastOrNull;
    _pending = null;
    _window.clear();
    _windowStart = null;
    _lastTrackQualityTime = null;
    _speedOutliers = 0;
    distanceMeters = 0;
    for (var i = 1; i < track.length; i++) {
      distanceMeters += const Distance().as(
        LengthUnit.Meter,
        LatLng(track[i - 1].latitude, track[i - 1].longitude),
        LatLng(track[i].latitude, track[i].longitude),
      );
    }
    debugPrint(
      '[SurveyGpsTracker] seeded ${track.length} points, '
      '${distanceMeters.toStringAsFixed(0)} m',
    );
  }

  /// Start continuous GPS tracking.
  Future<void> startTracking() async {
    if (_positionSub != null) return;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      late final StreamSubscription<GpsPoint> sub;
      sub = androidGpsFixes(interval: _receiverInterval).listen(
        addFix,
        onError: (Object error, StackTrace stackTrace) {
          // Precise location not granted, or the provider is missing or
          // off. Geolocator still delivers whatever the device can.
          debugPrint('[SurveyGpsTracker] gps provider unavailable: $error');
          if (!identical(_positionSub, sub)) return;
          _positionSub = null;
          _startGeolocatorStream();
        },
        cancelOnError: true,
      );
      _positionSub = sub;
    } else {
      _startGeolocatorStream();
    }

    debugPrint(
      '[SurveyGpsTracker] tracking started (interval=${intervalSeconds}s)',
    );
  }

  void _startGeolocatorStream() {
    _positionSub =
        Geolocator.getPositionStream(
          locationSettings: buildLocationSettings(
            // `high` is only "nearest ten meters" on iOS, which lets Core
            // Location answer from Wi-Fi and cell positions.
            accuracy: LocationAccuracy.best,
            intervalDuration: _receiverInterval,
            background: true,
          ),
        ).listen(
          (position) => addFix(_positionToGpsPoint(position, measured: true)),
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('[SurveyGpsTracker] position stream error: $error');
            _positionSub = null;
          },
          onDone: () {
            debugPrint('[SurveyGpsTracker] position stream ended');
            _positionSub = null;
          },
          cancelOnError: true,
        );
  }

  /// Record a single GPS fix (for manual GPS mode).
  Future<GpsPoint?> captureOnce() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: buildLocationSettings(
          timeLimit: const Duration(seconds: 10),
        ),
      );
      final point = _positionToGpsPoint(position, measured: true);
      _addSingleFix(point);
      return point;
    } catch (e) {
      debugPrint('[SurveyGpsTracker] captureOnce failed: $e');
      return null;
    }
  }

  /// Stop GPS tracking.
  Future<void> stopTracking() async {
    final positionSub = _positionSub;
    _positionSub = null;
    if (positionSub != null) {
      try {
        await positionSub.cancel().timeout(const Duration(seconds: 2));
      } on TimeoutException {
        debugPrint('[SurveyGpsTracker] position stream stop timed out');
      } catch (error) {
        debugPrint('[SurveyGpsTracker] position stream stop failed: $error');
      }
    }
    // No later fix will close the interval or confirm the held point.
    _closeWindow();
    _commitPending();
    debugPrint(
      '[SurveyGpsTracker] tracking stopped '
      '(${track.length} points, ${distanceMeters.toStringAsFixed(0)} m)',
    );
  }

  /// Write [rawFixes] next to the session's recordings as `gps_raw.csv`
  /// (debug builds only; a release build has none).
  Future<void> saveRawFixes(String sessionId) async {
    if (rawFixes.isEmpty) return;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/recordings/$sessionId');
      await dir.create(recursive: true);
      final lines = StringBuffer()..writeln('time,lat,lon,accuracy,altitude');
      for (final f in rawFixes) {
        lines.writeln(
          '${f.timestamp.toIso8601String()},${f.latitude},${f.longitude},'
          '${f.accuracy ?? ''},${f.altitude ?? ''}',
        );
      }
      await File('${dir.path}/gps_raw.csv').writeAsString(lines.toString());
      debugPrint('[SurveyGpsTracker] saved ${rawFixes.length} raw fixes');
    } catch (error) {
      debugPrint('[SurveyGpsTracker] saving raw fixes failed: $error');
    }
  }

  /// Simplify the track using Douglas-Peucker algorithm.
  ///
  /// Call after survey finalization to reduce JSON size.
  /// [toleranceMeters] controls simplification aggressiveness. It stays
  /// well below the accuracy of the positions: a larger value keeps only
  /// the corners of a winding path.
  void simplifyTrack({double toleranceMeters = 3}) {
    if (track.length < 3) return;
    final simplified = _douglasPeucker(track, toleranceMeters);
    track
      ..clear()
      ..addAll(simplified);
    debugPrint(
      '[SurveyGpsTracker] track simplified: '
      '${simplified.length} points',
    );
  }

  /// Position at [timestamp], linearly interpolated between the nearest
  /// measured fixes before and after it.
  ///
  /// Outside the track, the first or last measured fix is returned as-is.
  /// An interpolated result has `measured: false`; its height is only set
  /// when both neighbors report one against the same reference surface.
  static GpsPoint? positionAt(List<GpsPoint> track, DateTime timestamp) {
    GpsPoint? before;
    GpsPoint? after;
    for (final p in track) {
      if (!p.measured) continue;
      if (!p.timestamp.isAfter(timestamp)) {
        before = p;
      } else {
        after ??= p;
      }
    }
    if (before == null || after == null) return before ?? after;

    final totalMs = after.timestamp.difference(before.timestamp).inMilliseconds;
    if (totalMs <= 0 || before.timestamp == timestamp) return before;
    final fraction =
        timestamp.difference(before.timestamp).inMilliseconds / totalMs;
    double lerp(double a, double b) => a + (b - a) * fraction;

    final hasHeight =
        before.altitude != null &&
        after.altitude != null &&
        before.altitudeReference == after.altitudeReference;
    final beforeAccuracy = before.altitudeAccuracy;
    final afterAccuracy = after.altitudeAccuracy;
    return GpsPoint(
      latitude: lerp(before.latitude, after.latitude),
      longitude: lerp(before.longitude, after.longitude),
      timestamp: timestamp,
      altitude: hasHeight ? lerp(before.altitude!, after.altitude!) : null,
      // Report the looser of the two uncertainties.
      altitudeAccuracy:
          hasHeight && beforeAccuracy != null && afterAccuracy != null
          ? math.max(beforeAccuracy, afterAccuracy)
          : null,
      altitudeReference: hasHeight ? before.altitudeReference : null,
      measured: false,
    );
  }

  // ── Private ─────────────────────────────────────────────────────────────

  /// How often the receiver is asked for a fix, whatever the GPS interval.
  static const Duration _receiverInterval = Duration(seconds: 1);

  /// Fixes at least this accurate make a track on their own. With the
  /// receiver kept tracking, fixes that report 20 to 30 m still follow the
  /// path under trees.
  static const double _trackAccuracyMeters = 30.0;

  /// Fixes worse than this never enter the track (approximate location,
  /// cell-only positions); they only tag detections.
  static const double _coarseAccuracyMeters = 100.0;

  /// How long a track-quality fix keeps worse ones out. After that the
  /// track continues with what the device still delivers, so a walk under
  /// dense canopy or with imprecise location is sparse instead of empty.
  static const Duration _degradeAfter = Duration(seconds: 60);

  /// Minimum distance (meters) a new point must be from the last one to be
  /// added to the track. A fix's own accuracy raises it, so standing still
  /// with a noisy signal does not draw a scribble.
  static const double _minMoveMeters = 5.0;

  /// Maximum plausible speed in meters per second.
  /// Points implying faster movement are treated as GPS jumps and discarded.
  /// 30 km/h ≈ 8.3 m/s — generous for walking/birding surveys.
  static const double _maxSpeedMps = 8.3;

  /// This many speed outliers in a row mean the point they are measured
  /// from is the wrong one, not the fixes.
  static const int _maxSpeedOutliers = 3;

  /// A fix that moved, held until the next one shows it was not a spike.
  GpsPoint? _pending;

  /// Fixes of the GPS interval that is still running.
  final List<GpsPoint> _window = [];

  /// Time of the fix that closed the previous GPS interval.
  DateTime? _windowStart;

  /// Time of the last track-quality fix, or of the first fix of any quality
  /// while none has arrived yet, so a receiver that is still acquiring gets
  /// the same wait before a worse fix may start the track.
  DateTime? _lastTrackQualityTime;

  int _speedOutliers = 0;

  /// Run one fix of the continuous stream through the track filter.
  ///
  /// A position that moved is held back until the next one arrives, so
  /// [track] trails the stream by one GPS interval. [lastPoint] is the
  /// position of the last finished interval.
  @visibleForTesting
  void addFix(GpsPoint fix) {
    if (kDebugMode) rawFixes.add(fix);

    // Accuracy gate. A fix without a reported accuracy is taken as is.
    final accuracy = fix.accuracy;
    if (accuracy != null && accuracy > _trackAccuracyMeters) {
      final since = fix.timestamp.difference(
        _lastTrackQualityTime ??= fix.timestamp,
      );
      if (since.isNegative) {
        // The earlier fix carried a time from the future (receiver date
        // glitch); start the wait over rather than block until then.
        _lastTrackQualityTime = fix.timestamp;
      }
      if (since < _degradeAfter) {
        // Better than no position at all for tagging detections.
        _latestFix ??= fix;
        return;
      }
      if (accuracy > _coarseAccuracyMeters) {
        if (_coarseFixReplaces(_latestFix, fix)) _latestFix = fix;
        return;
      }
    } else {
      _lastTrackQualityTime = fix.timestamp;
    }

    // GPS interval. The fix that completes an interval closes it, so a
    // provider that only delivers one fix per interval is not delayed, and
    // the very first fix is shown right away. Providers deliver slightly
    // early, hence the tolerance. A fix older than the start of the interval
    // means that start was stamped in the future; it must not hold back
    // everything after it.
    //
    // Fixes from before a gap (signal lost, or a run of fixes the accuracy
    // gate held back) say nothing about where the device is now; without
    // them the fix after the gap stands on its own.
    _window.removeWhere(
      (f) => fix.timestamp.difference(f.timestamp).inSeconds > intervalSeconds,
    );
    final windowStart = _windowStart;
    if (windowStart != null) {
      final elapsedMs = fix.timestamp.difference(windowStart).inMilliseconds;
      final toleranceMs = math.min(1500, intervalSeconds * 200);
      if (elapsedMs < 0) {
        _window.clear();
      } else if (elapsedMs < intervalSeconds * 1000 - toleranceMs) {
        _window.add(fix);
        return;
      }
    }
    _window.add(fix);
    _windowStart = fix.timestamp;
    _closeWindow();
  }

  /// Combine the fixes of the finished GPS interval into one position and
  /// hand it to the track.
  void _closeWindow() {
    if (_window.isEmpty) return;
    final combined = combineFixes(_window);
    _window.clear();
    _consider(combined);
  }

  /// One position for a handful of fixes taken within a few seconds.
  ///
  /// Reflected signals push single fixes far off for a second or two. The
  /// fixes are first reduced to the more accurate ones, then to the half
  /// closest to their median position, and those are averaged by accuracy.
  /// The reported accuracy is the median of the fixes used, not a smaller
  /// number: errors of neighboring fixes are not independent.
  @visibleForTesting
  static GpsPoint combineFixes(List<GpsPoint> fixes) {
    if (fixes.length == 1) return fixes.single;

    // A missing, zero or negative accuracy means unknown, not perfect. Such
    // a fix counts only when no fix of the interval reports one.
    bool known(GpsPoint f) => (f.accuracy ?? 0) > 0;
    var accurate = fixes;
    if (fixes.any(known)) {
      final best = fixes.where(known).map((f) => f.accuracy!).reduce(math.min);
      final limit = math.max(2 * best, best + 5);
      accurate = [
        for (final f in fixes)
          if (known(f) && f.accuracy! <= limit) f,
      ];
    }

    final center = GpsPoint(
      latitude: _median([for (final f in accurate) f.latitude]),
      longitude: _median([for (final f in accurate) f.longitude]),
      timestamp: accurate.first.timestamp,
    );
    final byDistance = [...accurate]
      ..sort((a, b) => _distance(center, a).compareTo(_distance(center, b)));
    // Two fixes cannot outvote each other; both are used.
    final used = accurate.length <= 2
        ? byDistance
        : byDistance.sublist(0, (accurate.length + 1) ~/ 2);

    double weight(GpsPoint f) {
      final accuracy = math.max(f.accuracy ?? 1.0, 1.0);
      return 1 / (accuracy * accuracy);
    }

    double weighted(Iterable<GpsPoint> points, double Function(GpsPoint) of) {
      var sum = 0.0;
      var weights = 0.0;
      for (final f in points) {
        sum += of(f) * weight(f);
        weights += weight(f);
      }
      return sum / weights;
    }

    final reference = used
        .where((f) => f.altitude != null)
        .firstOrNull
        ?.altitudeReference;
    final withHeight = [
      for (final f in used)
        if (f.altitude != null && f.altitudeReference == reference) f,
    ];
    final heightAccuracies = [
      for (final f in withHeight)
        if (f.altitudeAccuracy != null) f.altitudeAccuracy!,
    ];
    final accuracies = [
      for (final f in used)
        if (known(f)) f.accuracy!,
    ];
    final first = used
        .map((f) => f.timestamp)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final offsetMs = weighted(
      used,
      (f) => f.timestamp.difference(first).inMilliseconds.toDouble(),
    );

    return GpsPoint(
      latitude: weighted(used, (f) => f.latitude),
      longitude: weighted(used, (f) => f.longitude),
      accuracy: accuracies.isEmpty ? null : _median(accuracies),
      altitude: withHeight.isEmpty
          ? null
          : weighted(withHeight, (f) => f.altitude!),
      altitudeAccuracy: heightAccuracies.isEmpty
          ? null
          : _median(heightAccuracies),
      altitudeReference: withHeight.isEmpty ? null : reference,
      timestamp: first.add(Duration(milliseconds: offsetMs.round())),
    );
  }

  static double _median(List<double> values) {
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }

  void _consider(GpsPoint fix) {
    final anchor = _pending ?? track.lastOrNull;
    if (anchor == null) {
      // Nothing to compare the first fix against; show it right away.
      _latestFix = fix;
      _commit(fix);
      return;
    }

    final d = _distance(anchor, fix);
    if (d < math.max(_minMoveMeters, fix.accuracy ?? 0)) {
      // A second fix in the same place confirms a held point.
      _latestFix = fix;
      _speedOutliers = 0;
      _commitPending();
      return;
    }
    if (_isSpeedOutlier(anchor, fix, d)) {
      // A lone jump is skipped. A run of them is where the device really is.
      if (++_speedOutliers < _maxSpeedOutliers) return;
    }
    _speedOutliers = 0;

    final pending = _pending;
    if (pending != null) {
      if (_isSpike(track.last, pending, fix)) {
        debugPrint(
          '[SurveyGpsTracker] dropping spike '
          '(${_distance(track.last, pending).toStringAsFixed(0)} m out and back)',
        );
        _pending = null;
        _consider(fix);
        return;
      }
      _commitPending();
    }
    _latestFix = fix;
    _pending = fix;
  }

  /// A manual fix has no following fix to confirm it; record it directly.
  void _addSingleFix(GpsPoint fix) {
    _commitPending();
    final last = track.lastOrNull;
    if (last != null) {
      final d = _distance(last, fix);
      if (d < math.max(_minMoveMeters, fix.accuracy ?? 0)) {
        _latestFix = fix;
        return;
      }
      if (_isSpeedOutlier(last, fix, d)) return;
    }
    _latestFix = fix;
    if ((fix.accuracy ?? 0) > _coarseAccuracyMeters) return;
    _commit(fix);
  }

  /// Whether a fix too coarse for the track should still become the
  /// position detections are tagged with. It replaces a more accurate one
  /// only when that one lies outside the coarse fix's own uncertainty, which
  /// is evidence of having moved rather than of a worse signal.
  static bool _coarseFixReplaces(GpsPoint? current, GpsPoint coarse) {
    if (current == null) return true;
    final currentAccuracy = current.accuracy;
    final coarseAccuracy = coarse.accuracy ?? 0;
    if (currentAccuracy != null && currentAccuracy >= coarseAccuracy) {
      return true;
    }
    return _distance(current, coarse) > coarseAccuracy;
  }

  /// Whether [b] left the path only to come back: the way over [b] is much
  /// longer than the straight line from [a] to [c]. A real turn sharper than
  /// about 45 degrees within one GPS interval looks the same and loses its
  /// tip, which costs less than keeping every position jump.
  static bool _isSpike(GpsPoint a, GpsPoint b, GpsPoint c) {
    final out = _distance(a, b);
    final back = _distance(b, c);
    return out + back > _spikeDetour * _distance(a, c);
  }

  /// How much longer than the direct way a path over one point may be.
  static const double _spikeDetour = 2.5;

  bool _isSpeedOutlier(GpsPoint from, GpsPoint to, double meters) {
    final seconds =
        to.timestamp.difference(from.timestamp).inMilliseconds / 1000.0;
    if (seconds <= 0 || meters / seconds <= _maxSpeedMps) return false;
    debugPrint(
      '[SurveyGpsTracker] skipping speed outlier '
      '(${(meters / seconds).toStringAsFixed(1)} m/s over '
      '${meters.toStringAsFixed(0)} m)',
    );
    return true;
  }

  void _commitPending() {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    _commit(pending);
  }

  void _commit(GpsPoint point) {
    if (track.isNotEmpty) distanceMeters += _distance(track.last, point);
    track.add(point);
    onPoint?.call(point);
  }

  static double _distance(GpsPoint a, GpsPoint b) => const Distance().as(
    LengthUnit.Meter,
    LatLng(a.latitude, a.longitude),
    LatLng(b.latitude, b.longitude),
  );

  GpsPoint _positionToGpsPoint(Position position, {required bool measured}) {
    final location = AppLocation.fromPosition(position);
    return GpsPoint(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: location.altitude,
      altitudeAccuracy: location.altitudeAccuracy,
      altitudeReference: location.altitudeReference,
      accuracy: position.accuracy,
      timestamp: position.timestamp,
      measured: measured,
    );
  }

  /// Douglas-Peucker polyline simplification.
  static List<GpsPoint> _douglasPeucker(
    List<GpsPoint> points,
    double toleranceMeters,
  ) {
    if (points.length < 3) return List.of(points);

    // Find the point with the maximum perpendicular distance.
    double maxDist = 0;
    int maxIndex = 0;
    final first = points.first;
    final last = points.last;

    for (var i = 1; i < points.length - 1; i++) {
      final d = math.max(
        _perpendicularDistance(points[i], first, last),
        _verticalDeviation(points[i], first, last),
      );
      if (d > maxDist) {
        maxDist = d;
        maxIndex = i;
      }
    }

    if (maxDist > toleranceMeters) {
      final left = _douglasPeucker(
        points.sublist(0, maxIndex + 1),
        toleranceMeters,
      );
      final right = _douglasPeucker(points.sublist(maxIndex), toleranceMeters);
      return [...left.sublist(0, left.length - 1), ...right];
    } else {
      return [first, last];
    }
  }

  /// Preserve significant changes in height even on an almost straight path.
  static double _verticalDeviation(
    GpsPoint point,
    GpsPoint start,
    GpsPoint end,
  ) {
    if (point.altitude == null ||
        start.altitude == null ||
        end.altitude == null ||
        point.altitudeReference != start.altitudeReference ||
        point.altitudeReference != end.altitudeReference) {
      return 0;
    }
    final duration = end.timestamp.difference(start.timestamp).inMilliseconds;
    if (duration <= 0) return 0;
    final fraction =
        point.timestamp.difference(start.timestamp).inMilliseconds / duration;
    final expected =
        start.altitude! + (end.altitude! - start.altitude!) * fraction;
    final uncertainty = point.altitudeAccuracy ?? 0;
    return math.max(0, (point.altitude! - expected).abs() - uncertainty);
  }

  /// Approximate perpendicular distance from a point to a line segment
  /// (using flat-Earth approximation, acceptable at GPS scales).
  static double _perpendicularDistance(
    GpsPoint point,
    GpsPoint lineStart,
    GpsPoint lineEnd,
  ) {
    // Convert to meters using rough latitude scaling.
    const metersPerDeg = 111320.0;
    final cosLat = math.cos(point.latitude * math.pi / 180);

    final x = (point.longitude - lineStart.longitude) * metersPerDeg * cosLat;
    final y = (point.latitude - lineStart.latitude) * metersPerDeg;
    final x1 =
        (lineEnd.longitude - lineStart.longitude) * metersPerDeg * cosLat;
    final y1 = (lineEnd.latitude - lineStart.latitude) * metersPerDeg;

    final lineLen = math.sqrt(x1 * x1 + y1 * y1);
    if (lineLen == 0) return math.sqrt(x * x + y * y);

    return (x * y1 - y * x1).abs() / lineLen;
  }
}
