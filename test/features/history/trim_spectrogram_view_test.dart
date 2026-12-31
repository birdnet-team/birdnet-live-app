// =============================================================================
// Trim Spectrogram View gesture tests
// =============================================================================

import 'dart:ui' as ui;

import 'package:birdnet_live/features/history/session_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _duration = 120.0;

Future<void> _pumpTrimView(
  WidgetTester tester, {
  double start = 0,
  double end = _duration,
  void Function(double, double)? onChanged,
}) async {
  // One image column represents one recording second. No audio or plugins
  // are needed to check which part of the timeline the widget paints.
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(Colors.black, ui.BlendMode.src);
  final picture = recorder.endRecording();
  final image = (await tester.runAsync(() => picture.toImage(120, 8)))!;
  picture.dispose();
  addTearDown(image.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: SizedBox(
          width: 360,
          child: TrimSpectrogramView(
            spectrogramImage: image,
            durationSec: _duration,
            initialStartSec: start,
            initialEndSec: end,
            onChanged: onChanged ?? (_, _) {},
          ),
        ),
      ),
    ),
  );
}

Rect _sourceRect(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(TrimSpectrogramView),
      matching: find.byType(CustomPaint),
    ),
  );
  final canvas = TestRecordingCanvas();
  paint.painter!.paint(canvas, const Size(360, 150));
  final drawImage = canvas.invocations.singleWhere(
    (call) => call.invocation.memberName == #drawImageRect,
  );
  return drawImage.invocation.positionalArguments[1] as Rect;
}

Future<void> _pinch(
  WidgetTester tester,
  Offset center, {
  bool spread = true,
  bool moveAfterLiftingOneFinger = false,
}) async {
  final radius = Offset(spread ? 12 : 124, 0);
  final step = Offset(spread ? 4 : -4, 0);
  final left = await tester.startGesture(center - radius);
  final right = await tester.startGesture(center + radius);
  for (var i = 0; i < 28; i++) {
    await left.moveBy(-step);
    await right.moveBy(step);
  }
  await left.up();
  if (moveAfterLiftingOneFinger) {
    await right.moveTo(center + const Offset(12, 0));
    await right.moveBy(const Offset(6, 0));
  }
  await right.up();
  await tester.pump();
}

Future<void> _drag(WidgetTester tester, Offset start, Offset delta) async {
  final finger = await tester.startGesture(start);
  for (var i = 0; i < 12; i++) {
    await finger.moveBy(delta / 12);
  }
  await finger.up();
  await tester.pump();
}

void main() {
  testWidgets('a pinch keeps the time under the fingers in view', (
    tester,
  ) async {
    await _pumpTrimView(tester);
    final view = find.byType(TrimSpectrogramView);
    expect(_sourceRect(tester).width, _duration);

    await _pinch(tester, tester.getCenter(view));

    final zoomed = _sourceRect(tester);
    expect(zoomed.width, lessThan(60));
    expect(zoomed.center.dx, closeTo(60, 1));
  });

  testWidgets('the same time follows an off-center pinch as it moves', (
    tester,
  ) async {
    await _pumpTrimView(tester);
    final origin = tester.getTopLeft(find.byType(TrimSpectrogramView));
    final left = await tester.startGesture(origin + const Offset(132, 75));
    final right = await tester.startGesture(origin + const Offset(156, 75));
    for (var i = 0; i < 12; i++) {
      await right.moveBy(const Offset(4, 0));
    }
    await tester.pump();
    final initial = _sourceRect(tester);
    expect(initial.width, lessThan(_duration));
    final timeUnderFocalPoint = initial.left + initial.width * 168 / 360;

    for (var i = 0; i < 10; i++) {
      await right.moveBy(const Offset(4, 0));
    }
    await left.up();
    await right.up();
    await tester.pump();

    final zoomed = _sourceRect(tester);
    expect(zoomed.width, lessThan(initial.width));
    expect(
      zoomed.left + zoomed.width * 188 / 360,
      closeTo(timeUnderFocalPoint, 0.01),
    );
  });

  testWidgets('a pinch near a trim handle leaves the pending range alone', (
    tester,
  ) async {
    final changes = <(double, double)>[];
    await _pumpTrimView(
      tester,
      start: 60,
      onChanged: (start, end) => changes.add((start, end)),
    );
    final view = find.byType(TrimSpectrogramView);

    await _pinch(
      tester,
      tester.getCenter(view),
      moveAfterLiftingOneFinger: true,
    );

    expect(changes, everyElement((60.0, _duration)));
    final zoomed = _sourceRect(tester);
    expect(zoomed.width, lessThan(60));

    final startX = (60 - zoomed.left) / zoomed.width * 360;
    final startHandle = tester.getTopLeft(view) + Offset(startX, 75);
    await _drag(tester, startHandle, const Offset(18, 0));
    expect(changes.last.$1, greaterThan(60));
  });

  testWidgets('one finger still drags a handle or pans the zoomed view', (
    tester,
  ) async {
    final changes = <(double, double)>[];
    await _pumpTrimView(
      tester,
      start: 24,
      end: 96,
      onChanged: (start, end) => changes.add((start, end)),
    );
    final view = find.byType(TrimSpectrogramView);
    final startHandle = tester.getTopLeft(view) + const Offset(72, 75);
    await _drag(tester, startHandle, const Offset(36, 0));
    expect(changes.last, (36.0, 96.0));

    final center = tester.getCenter(view);
    await _pinch(tester, center);
    final beforePan = _sourceRect(tester);
    changes.clear();
    await _drag(tester, center, const Offset(-36, 0));

    final afterPan = _sourceRect(tester);
    expect(afterPan.width, closeTo(beforePan.width, 0.01));
    expect(afterPan.left, greaterThan(beforePan.left));
    expect(changes, isEmpty);
  });

  testWidgets('pinching still respects both zoom and timeline limits', (
    tester,
  ) async {
    await _pumpTrimView(tester);
    final center = tester.getCenter(find.byType(TrimSpectrogramView));
    for (var i = 0; i < 4; i++) {
      await _pinch(tester, center);
    }
    expect(_sourceRect(tester).width, closeTo(6, 0.01));

    for (var i = 0; i < 4; i++) {
      await _pinch(tester, center, spread: false);
    }
    expect(_sourceRect(tester), const Rect.fromLTWH(0, 0, _duration, 8));
  });
}
