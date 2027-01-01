import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// An image that is there at once, or when the test says so.
class _Photo extends ImageProvider<_Photo> {
  _Photo([this.image]);

  final ui.Image? image;
  int loads = 0;
  Completer<ImageInfo> _ready = Completer();

  void finish(ui.Image image) =>
      _ready.complete(ImageInfo(image: image.clone()));
  void fail() => _ready.completeError(StateError('no photo'));

  @override
  Future<_Photo> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Photo key, ImageDecoderCallback decode) {
    loads++;
    if (image case final image?) {
      return OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image.clone())),
      );
    }
    _ready = Completer();
    return OneFrameImageStreamCompleter(_ready.future);
  }
}

// Every place has a colour of its own, without a hard edge.
Future<ui.Image> _paint(int width, int height) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final all = Offset.zero & Size(width.toDouble(), height.toDouble());
  canvas
    ..drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF000000), Color(0xFFFF0000)],
        ).createShader(all),
    )
    ..drawRect(
      all,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF000000), Color(0xFF00FF00)],
        ).createShader(all),
    );
  final picture = recorder.endRecording();
  return picture.toImage(width, height).whenComplete(picture.dispose);
}

void main() {
  final own = LeakTesting.settings;
  setUpAll(() {
    LeakTesting.settings = own.withIgnored(
      notDisposed: {'ImageStreamCompleterHandle': null},
    );
  });
  tearDownAll(() => LeakTesting.settings = own);

  late ui.Image wide;
  late _Photo photo;
  RawImageCrop? crop;
  late List<RawImageCrop> changes;
  late RawImageCropDetails details, framed;
  late StateSetter change;

  setUp(() async {
    // 4 to 3. In a space of 400 by 300 a pixel is a pixel.
    wide = await _paint(400, 300);
    photo = _Photo(wide);
    crop = null;
    changes = [];
  });
  tearDown(() {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    wide.dispose();
  });

  final area = find.byKey(const ValueKey('area'));

  // The space is 400 by 300 in the middle of 800 by 600, from (200, 150).
  Widget page({
    List<RawImageCropShape> shapes = const [RawImageCropShape.free()],
    ImageProvider? image,
    EdgeInsets padding = EdgeInsets.zero,
    Size space = const Size(400, 300),
    bool isStill = true,
    bool isEnabled = true,
    TextDirection direction = TextDirection.ltr,
  }) => harness(
    reduceMotion: isStill,
    textDirection: direction,
    Center(
      child: RepaintBoundary(
        key: const ValueKey('area'),
        child: SizedBox.fromSize(
          size: space,
          child: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return RawImageCropper(
                image: image ?? photo,
                value: crop,
                onChanged: isEnabled
                    ? (value) => setState(() {
                        crop = value;
                        changes.add(value);
                      })
                    : null,
                shapes: shapes,
                padding: padding,
                loadingBuilder: (context, progress) => const Text('loading'),
                errorBuilder: (context, retry) =>
                    GestureDetector(onTap: retry, child: const Text('again')),
                layoutBuilder: (context, d, image) {
                  details = d;
                  return image;
                },
                frameBuilder: (context, d) {
                  framed = d;
                  return const SizedBox.expand();
                },
              );
            },
          ),
        ),
      ),
    ),
  );

  Future<void> pump(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    await tester.pump();
  }

  Future<void> drag(
    WidgetTester tester,
    Offset from,
    Offset by, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final gesture = await tester.startGesture(
      tester.getTopLeft(area) + from,
      kind: kind,
    );
    // A mouse sends several moves in a frame.
    for (var i = 1; i <= 8; i++) {
      await gesture.moveTo(tester.getTopLeft(area) + from + by * (i / 8));
      if (i.isEven) await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.up();
    await tester.pump();
  }

  // What is in the frame is what toImage cuts.
  Future<void> expectSame(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final frame = framed.frame;
    await tester.runAsync(() async {
      final box = tester.renderObject<RenderRepaintBoundary>(area);
      final screen = await box.toImage();
      final cut = await crop!.toImage(photo, width: 4000);
      final onScreen = (await screen.toByteData())!;
      final inCut = (await cut.toByteData())!;
      int at(ByteData bytes, ui.Image image, double x, double y, int channel) =>
          bytes.getUint8(
            (y.floor().clamp(0, image.height - 1) * image.width +
                        x.floor().clamp(0, image.width - 1)) *
                    4 +
                channel,
          );
      for (final x in [.05, .3, .5, .8, .95]) {
        for (final y in [.05, .4, .6, .95]) {
          for (final channel in [0, 1]) {
            expect(
              at(inCut, cut, x * cut.width, y * cut.height, channel),
              closeTo(
                at(
                  onScreen,
                  screen,
                  frame.left + x * frame.width,
                  frame.top + y * frame.height,
                  channel,
                ),
                4,
              ),
              reason: '$crop at $x, $y, channel $channel',
            );
          }
        }
      }
      screen.dispose();
      cut.dispose();
    });
  }

  testWidgets('starts with the largest part of the first shape', (t) async {
    for (final (shape, rect) in [
      (const RawImageCropShape.free(), const Rect.fromLTWH(0, 0, 400, 300)),
      (const RawImageCropShape.square(), const Rect.fromLTWH(50, 0, 300, 300)),
      (const RawImageCropShape.circle(), const Rect.fromLTWH(50, 0, 300, 300)),
      (
        const RawImageCropShape.ratio(16, 9),
        const Rect.fromLTWH(0, 38, 400, 225),
      ),
      (
        const RawImageCropShape.ratio(1, 3),
        const Rect.fromLTWH(150, 0, 100, 300),
      ),
    ]) {
      crop = null;
      changes.clear();
      await pump(t, page(shapes: [shape]));
      expect(changes, [RawImageCrop(rect: rect)], reason: '$shape');
      expect(details.crop, crop);
      expect(details.shape, shape);
      expect(details.reset, isNull);
      expect(details.zoomOut, isNull);
      expect(details.zoomIn, isNotNull);
      await expectSame(t);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a value that fits stays as it is, without a call', (t) async {
    final random = math.Random(3);
    for (var i = 0; i < 60; i++) {
      final ratio = [null, 16 / 9, 1.0, .75][i % 4];
      final width = 30.0 + random.nextInt(120);
      final height = ratio == null
          ? 30.0 + random.nextInt(120)
          : (width / ratio).roundToDouble();
      crop = RawImageCrop(
        rect: Rect.fromLTWH(
          60.0 + random.nextInt(100),
          60.0 + random.nextInt(40),
          width,
          height,
        ),
        angle: (random.nextInt(200) - 100) / 10,
      );
      await pump(
        t,
        page(
          shapes: [
            if (ratio == null)
              const RawImageCropShape.free()
            else
              RawImageCropShape.ratio(ratio, 1),
          ],
        ),
      );
      expect(changes, isEmpty, reason: 'from $crop to $changes');
      expect(details.crop, crop);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the shape of a value is found among the shapes', (t) async {
    const shapes = [
      RawImageCropShape.ratio(16, 9),
      RawImageCropShape.square(),
      RawImageCropShape.ratio(3, 1),
    ];
    crop = const RawImageCrop(
      rect: Rect.fromLTWH(20, 20, 50, 149),
      quarterTurns: 1,
    );
    await pump(t, page(shapes: shapes));
    expect(details.shape, shapes.last);
    expect(changes, isEmpty);
    // One that is none of them becomes the first, with its middle and its size.
    crop = const RawImageCrop(rect: Rect.fromLTWH(100, 100, 40, 90));
    await t.pumpWidget(const SizedBox());
    await pump(t, page(shapes: shapes));
    expect(details.shape, shapes.first);
    expect(changes.single.rect, const Rect.fromLTWH(80, 123, 80, 45));
  });

  testWidgets('a mouse moves the image, as far as the frame stays full', (
    t,
  ) async {
    await pump(t, page(shapes: const [RawImageCropShape.square()]));
    await drag(t, const Offset(200, 150), const Offset(30, 10));
    expect(crop!.rect, const Rect.fromLTWH(20, 0, 300, 300));
    await expectSame(t);
    await drag(t, const Offset(200, 150), const Offset(300, 0));
    expect(crop!.rect.left, 0);
    await drag(t, const Offset(200, 150), const Offset(-300, 0));
    expect(crop!.rect.left, 100);
    expect(details.isMoving, isFalse);
  });

  testWidgets('a finger pulls it past the edge, and it goes back', (t) async {
    await pump(
      t,
      page(shapes: const [RawImageCropShape.square()], isStill: false),
    );
    final gesture = await t.startGesture(t.getCenter(area));
    await gesture.moveBy(const Offset(100, 0));
    await t.pump();
    await gesture.moveBy(const Offset(100, 0));
    await t.pump();
    expect(details.isMoving, isTrue);
    // The value is never past it.
    expect(crop!.rect.left, 0);
    Future<int> red(WidgetTester t) async => (await t.runAsync(() async {
      final image = await t.renderObject<RenderRepaintBoundary>(area).toImage();
      final bytes = (await image.toByteData())!;
      final at = (150 * image.width + 60) * 4;
      final alpha = bytes.getUint8(at + 3);
      image.dispose();
      return alpha;
    }))!;
    expect(await red(t), 0);
    await t.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await t.pumpAndSettle();
    expect(await red(t), 255);
    await expectSame(t);
  });

  testWidgets('a fling goes on, and the value with it', (t) async {
    crop = const RawImageCrop(rect: Rect.fromLTWH(150, 100, 100, 100));
    await pump(
      t,
      page(shapes: const [RawImageCropShape.square()], isStill: false),
    );
    await t.fling(area, const Offset(-60, 0), 900);
    await t.pump();
    final after = crop!.rect;
    expect(after.left, greaterThan(190));
    await t.pumpAndSettle();
    expect(crop!.rect, after);
    await expectSame(t);
  });

  testWidgets('turned by degrees the part gets smaller around its middle, and '
      'is as large as before when it is turned back', (t) async {
    await pump(t, page());
    details.onAngleChanged!(7);
    await t.pump();
    expect(details.angle, 7);
    expect(details.isTurning, isTrue);
    expect(crop!.angle, 7);
    expect(crop!.rect.width, closeTo(400 * .866, 4));
    expect(crop!.rect.center.dx, closeTo(200, 1));
    await expectSame(t);
    expect(details.isTurning, isFalse);
    details.onAngleChanged!(-45);
    await t.pump();
    expect(crop!.rect.width, closeTo(400 * .606, 4));
    details.onAngleChanged!(-60);
    await t.pump();
    expect(crop!.angle, -45);
    details.onAngleChanged!(0);
    await t.pump();
    expect(crop, const RawImageCrop(rect: Rect.fromLTWH(0, 0, 400, 300)));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('turns by 90 degrees and mirrors, as it is seen', (t) async {
    await pump(t, page(shapes: const [RawImageCropShape.ratio(16, 9)]));
    details.turnRight!();
    await t.pump();
    expect(crop!.quarterTurns, 1);
    expect(crop!.size, const Size(300, 169));
    await expectSame(t);
    details.onAngleChanged!(5);
    await t.pump();
    await expectSame(t);
    // Mirrored, what leaned right leans left.
    details.mirror!();
    await t.pump();
    expect(crop!.isMirrored, isTrue);
    expect(details.angle, -5);
    expect(crop!.angle, 5);
    await expectSame(t);
    // And right is right again.
    details.turnRight!();
    await t.pump();
    expect(crop!.quarterTurns, 0);
    await expectSame(t);
    details.onAngleChanged!(3);
    await t.pump();
    expect(crop!.angle, -3);
    await expectSame(t);
    await drag(t, const Offset(200, 150), const Offset(20, 8));
    await expectSame(t);
    details.reset!();
    await t.pump();
    expect(crop, const RawImageCrop(rect: Rect.fromLTWH(0, 38, 400, 225)));
    expect(details.reset, isNull);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('four turns are none', (t) async {
    await pump(t, page());
    final seen = <int>[];
    for (var i = 0; i < 4; i++) {
      details.turnLeft!();
      await t.pump();
      seen.add(crop!.quarterTurns);
    }
    expect(seen, [3, 2, 1, 0]);
    expect(details.reset, isNull);
  });

  testWidgets('another shape keeps the middle and the size', (t) async {
    const shapes = [
      RawImageCropShape.ratio(4, 1),
      RawImageCropShape.square(),
      RawImageCropShape.free(),
    ];
    crop = const RawImageCrop(rect: Rect.fromLTWH(100, 100, 200, 50));
    await pump(t, page(shapes: shapes));
    details.onShapeChanged!(shapes[1]);
    await t.pump();
    expect(crop!.rect, const Rect.fromLTWH(150, 75, 100, 100));
    details.onShapeChanged!(shapes[0]);
    await t.pump();
    expect(crop!.rect, const Rect.fromLTWH(100, 100, 200, 50));
    expect(framed.handles, hasLength(4));
    details.onShapeChanged!(shapes[2]);
    await t.pump();
    expect(crop!.rect, const Rect.fromLTWH(100, 100, 200, 50));
    expect(framed.handles, hasLength(8));
  });

  group('a handle', () {
    testWidgets(
      'moves its corner, and the frame fills its space a moment later',
      (t) async {
        await pump(t, page());
        await drag(t, const Offset(399, 299), const Offset(-100, -60));
        expect(crop!.rect, const Rect.fromLTWH(0, 0, 300, 240));
        expect(framed.frame, const Rect.fromLTWH(0, 0, 300, 240));
        await expectSame(t);
        expect(framed.frame, const Rect.fromLTWH(12.5, 0, 375, 300));
        expect(crop!.rect, const Rect.fromLTWH(0, 0, 300, 240));
      },
    );

    testWidgets('of a side moves only that', (t) async {
      await pump(t, page());
      await drag(t, const Offset(0, 120), const Offset(80, 50));
      expect(crop!.rect, const Rect.fromLTWH(80, 0, 320, 300));
      await expectSame(t);
      await drag(
        t,
        framed.frame.topCenter + const Offset(40, 2),
        const Offset(10, 30),
      );
      expect(crop!.rect.left, 80);
      expect(crop!.rect.top, greaterThan(25));
      await expectSame(t);
    });

    testWidgets('of a ratio keeps the ratio, and a circle has none', (t) async {
      await pump(t, page(shapes: const [RawImageCropShape.square()]));
      expect(framed.handles, hasLength(4));
      await drag(t, const Offset(350, 299), const Offset(-100, -60));
      expect(crop!.rect, const Rect.fromLTWH(50, 0, 220, 220));
      await expectSame(t);
      // Its sides are the image's.
      await drag(t, const Offset(50, 150), const Offset(20, 0));
      expect(crop!.rect.size, const Size(220, 220));
      await t.pumpWidget(const SizedBox());
      crop = null;
      await pump(t, page(shapes: const [RawImageCropShape.circle()]));
      expect(framed.handles, isEmpty);
      await drag(t, const Offset(349, 299), const Offset(-10, 0));
      expect(crop!.rect, const Rect.fromLTWH(60, 0, 300, 300));
    });

    testWidgets('pulled out makes the image smaller, as far as it goes', (
      t,
    ) async {
      crop = const RawImageCrop(rect: Rect.fromLTWH(100, 100, 80, 60));
      await pump(t, page(padding: const EdgeInsets.all(20)));
      await drag(t, framed.frame.centerRight, const Offset(15, 0));
      final wider = crop!.rect;
      expect(wider.width, 83);
      expect((wider.left, wider.top, wider.height), (100, 100, 60));
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 30; i++) {
        await drag(t, framed.frame.centerRight, const Offset(40, 0));
        await t.pump(const Duration(seconds: 1));
      }
      expect(crop!.rect, const Rect.fromLTRB(100, 100, 400, 160));
      await expectSame(t);
    });

    testWidgets('stops at the edge of a turned image', (t) async {
      await pump(t, page());
      details.onAngleChanged!(10);
      await t.pump();
      details.zoomIn!();
      await t.pump();
      for (final corner in [Alignment.topLeft, Alignment.bottomRight]) {
        for (var i = 0; i < 6; i++) {
          await drag(
            t,
            corner.withinRect(framed.frame),
            Offset(corner.x, corner.y) * 60,
          );
          await expectSame(t);
        }
      }
    });

    testWidgets('leaves enough to hold', (t) async {
      await pump(t, page());
      await drag(t, const Offset(399, 299), const Offset(-500, -500));
      expect(framed.frame.shortestSide, greaterThanOrEqualTo(44));
      await t.pump(const Duration(seconds: 1));
      expect(crop!.rect.shortestSide, greaterThan(20));
    });

    testWidgets('has its cursor', (t) async {
      await pump(t, page());
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      Future<MouseCursor?> over(Offset at) async {
        await mouse.moveTo(t.getTopLeft(area) + at);
        await t.pump();
        await mouse.moveTo(t.getTopLeft(area) + at + const Offset(.5, 0));
        await t.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      }

      expect(await over(const Offset(200, 150)), SystemMouseCursors.grab);
      expect(
        await over(const Offset(2, 2)),
        SystemMouseCursors.resizeUpLeftDownRight,
      );
      expect(
        await over(const Offset(398, 2)),
        SystemMouseCursors.resizeUpRightDownLeft,
      );
      expect(
        await over(const Offset(2, 150)),
        SystemMouseCursors.resizeLeftRight,
      );
      expect(
        await over(const Offset(200, 298)),
        SystemMouseCursors.resizeUpDown,
      );
    });
  });

  group('zooms', () {
    // The point of the image under [at] of the space.
    Offset under(Offset at) {
      final rect = crop!.rect, frame = framed.frame;
      return rect.topLeft + (at - frame.topLeft) * (rect.width / frame.width);
    }

    testWidgets('with the wheel to the pointer', (t) async {
      await pump(t, page());
      const at = Offset(300, 90);
      final point = under(at);
      final mouse = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(t.getTopLeft(area) + at);
      for (var i = 0; i < 5; i++) {
        await t.sendEventToBinding(mouse.scroll(const Offset(0, -50)));
        await t.pump();
      }
      expect(crop!.rect.width, lessThan(160));
      expect((under(at) - point).distance, lessThan(1));
      for (var i = 0; i < 9; i++) {
        await t.sendEventToBinding(mouse.scroll(const Offset(0, 50)));
        await t.pump();
      }
      expect(crop!.rect, const Rect.fromLTWH(0, 0, 400, 300));
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('with a trackpad: two fingers move, a pinch zooms', (t) async {
      crop = const RawImageCrop(rect: Rect.fromLTWH(100, 100, 200, 150));
      await pump(t, page());
      // In a browser.
      final pad = TestPointer(1, PointerDeviceKind.trackpad)
        ..hover(t.getCenter(area));
      await t.sendEventToBinding(pad.scroll(const Offset(20, 0)));
      await t.pump();
      expect(crop!.rect, const Rect.fromLTWH(110, 100, 200, 150));
      await t.sendEventToBinding(pad.scale(1.25));
      await t.pump();
      expect(crop!.rect, const Rect.fromLTWH(130, 115, 160, 120));
      // On a Mac.
      final gesture = await t.createGesture(kind: PointerDeviceKind.trackpad);
      await gesture.panZoomStart(t.getCenter(area));
      await gesture.panZoomUpdate(t.getCenter(area), scale: .8);
      await t.pump();
      await gesture.panZoomUpdate(t.getCenter(area), scale: .5);
      await t.pump();
      await gesture.panZoomEnd();
      await t.pump();
      expect(crop!.rect.width, closeTo(320, 1));
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('with a double tap to the finger, and back', (t) async {
      await pump(t, page());
      Future<void> twice(Offset at) async {
        await t.tapAt(t.getTopLeft(area) + at);
        await t.pump(const Duration(milliseconds: 60));
        await t.tapAt(t.getTopLeft(area) + at);
        await t.pump(const Duration(seconds: 1));
      }

      await twice(const Offset(100, 90));
      expect(crop!.rect, const Rect.fromLTWH(60, 54, 160, 120));
      await expectSame(t);
      await twice(const Offset(300, 90));
      expect(crop!.rect, const Rect.fromLTWH(0, 0, 400, 300));
    });

    testWidgets('with two fingers, which also turn it once they mean to', (
      t,
    ) async {
      await pump(t, page());
      final center = t.getCenter(area);
      final one = await t.startGesture(center - const Offset(60, 0));
      final two = await t.startGesture(center + const Offset(60, 0));
      Future<void> at(double distance, double degrees) async {
        final to = Offset.fromDirection(degrees * math.pi / 180, distance);
        await one.moveTo(center - to);
        await two.moveTo(center + to);
        await t.pump();
      }

      await at(80, 2);
      await at(120, 6);
      expect(crop!.rect.width, closeTo(200, 20));
      expect(crop!.angle, 0);
      await at(120, 12);
      await at(120, 24);
      expect(crop!.angle, inInclusiveRange(8, 16));
      await one.up();
      expect(details.isMoving, isTrue);
      await two.up();
      await t.pump();
      expect(details.isMoving, isFalse);
      await expectSame(t);
    });

    testWidgets('not further than one can see its pixels', (t) async {
      await pump(t, page());
      var steps = 0;
      while (details.zoomIn != null) {
        details.zoomIn!();
        await t.pump();
        if (++steps > 20) fail('no end');
      }
      expect(crop!.rect.width, closeTo(400 / 3, 2));
      details.zoomOut!();
      await t.pump();
      expect(details.zoomIn, isNotNull);
      await t.pump(const Duration(seconds: 1));
    });
  });

  testWidgets('the keyboard moves, zooms and turns it', (t) async {
    crop = const RawImageCrop(rect: Rect.fromLTWH(100, 100, 240, 180));
    await pump(t, page());
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(framed.isFocused, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(crop!.rect.topLeft, const Offset(104, 100));
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pump();
    expect(crop!.rect.topLeft, const Offset(104, 70));
    await t.sendKeyEvent(LogicalKeyboardKey.equal, character: '+');
    await t.pump();
    expect(crop!.rect.width, 150);
    await t.sendKeyEvent(LogicalKeyboardKey.minus, character: '-');
    await t.pump();
    expect(crop!.rect.width, 240);
    await t.sendKeyEvent(LogicalKeyboardKey.bracketRight, character: ']');
    await t.pump();
    expect(crop!.quarterTurns, 1);
    await t.sendKeyEvent(LogicalKeyboardKey.bracketLeft, character: '[');
    await t.pump();
    expect(crop!.quarterTurns, 0);
    // To the left side of a free shape, which moves by itself.
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(framed.isFocused, isFalse);
    final side = framed.activeHandle!;
    final before = crop!.rect;
    expect(side.x == 0 || side.y == 0, isTrue);
    await t.sendKeyEvent(
      side.x == 0
          ? LogicalKeyboardKey.arrowDown
          : LogicalKeyboardKey.arrowRight,
    );
    await t.pump();
    expect(crop!.rect, isNot(before));
    expect(
      crop!.rect.size.width == before.width ||
          crop!.rect.size.height == before.height,
      isTrue,
    );
    await t.pump(const Duration(seconds: 1));
  });

  group('a screen reader', () {
    testWidgets('hears the edges, and moves each of a free shape', (t) async {
      final handle = t.ensureSemantics();
      crop = const RawImageCrop(rect: Rect.fromLTWH(40, 30, 200, 150));
      await pump(t, page());
      final image = t.getSemantics(find.bySemanticsLabel('Crop image'));
      expect(
        image.value,
        'Left edge 10%, Top edge 10%, Right edge 60%, Bottom edge 60%',
      );
      final left = find.semantics.byLabel('Left edge');
      expect(
        left,
        isSemantics(
          value: '10%',
          increasedValue: '15%',
          decreasedValue: '5%',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      t.semantics.increase(left);
      await t.pump();
      expect(crop!.rect, const Rect.fromLTRB(60, 30, 240, 180));
      t.semantics.decrease(find.semantics.byLabel('Bottom edge'));
      await t.pump();
      expect(crop!.rect, const Rect.fromLTRB(60, 30, 240, 165));
      await t.pump(const Duration(seconds: 1));
      handle.dispose();
    });

    testWidgets('moves and zooms a part of a fixed shape', (t) async {
      final handle = t.ensureSemantics();
      crop = const RawImageCrop(rect: Rect.fromLTWH(100, 30, 150, 150));
      await pump(t, page(shapes: const [RawImageCropShape.circle()]));
      t.semantics.increase(find.semantics.byLabel('Horizontal position'));
      await t.pump();
      expect(crop!.rect.left, 120);
      t.semantics.decrease(find.semantics.byLabel('Vertical position'));
      await t.pump();
      expect(crop!.rect.top, 15);
      expect(
        find.semantics.byLabel('Zoom'),
        isSemantics(value: '200%', isSlider: true),
      );
      t.semantics.decrease(find.semantics.byLabel('Zoom'));
      await t.pump();
      expect(crop!.rect.width, 240);
      await t.pump(const Duration(seconds: 1));
      // Whole from top to bottom there is no way up or down.
      details.zoomOut!();
      await t.pump();
      expect(find.semantics.byLabel('Vertical position'), findsNothing);
      await t.pump(const Duration(seconds: 1));
      handle.dispose();
    });

    testWidgets('hears the edges as the image is turned', (t) async {
      final handle = t.ensureSemantics();
      crop = const RawImageCrop(
        rect: Rect.fromLTWH(40, 30, 200, 150),
        quarterTurns: 1,
      );
      await pump(t, page());
      String value() =>
          t.getSemantics(find.bySemanticsLabel('Crop image')).value;
      expect(
        value(),
        'Left edge 40%, Top edge 10%, Right edge 90%, Bottom edge 60%',
      );
      details.mirror!();
      await t.pump();
      expect(
        value(),
        'Left edge 10%, Top edge 10%, Right edge 60%, Bottom edge 60%',
      );
      handle.dispose();
    });
  });

  testWidgets('leaves the edge of a page to the finger that swipes it back', (
    t,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      harness(
        Navigator(
          key: navigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      ),
    );
    unawaited(
      navigator.currentState!.push(
        _SwipedRoute(
          (context) => StatefulBuilder(
            builder: (context, setState) => RawImageCropper(
              image: photo,
              value: crop,
              onChanged: (value) => setState(() => crop = value),
              shapes: const [RawImageCropShape.square()],
              frameBuilder: (context, d) {
                framed = d;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final before = crop!.rect;
    await t.dragFrom(const Offset(8, 300), const Offset(60, 0));
    await t.pumpAndSettle();
    expect(crop!.rect, before);
    await t.dragFrom(const Offset(40, 300), const Offset(60, 0));
    await t.pumpAndSettle();
    expect(crop!.rect, isNot(before));
  });

  testWidgets('is as it was when the system takes the finger away', (t) async {
    const before = RawImageCrop(rect: Rect.fromLTWH(100, 75, 200, 150));
    crop = before;
    await pump(t, page(isStill: false));
    for (final at in const [Alignment.center, Alignment.centerLeft]) {
      final gesture = await t.startGesture(
        t.getTopLeft(area) + at.withinRect(details.frame),
      );
      for (var i = 0; i < 5; i++) {
        await gesture.moveBy(const Offset(12, 0));
        await t.pump();
      }
      expect(crop, isNot(before));
      await gesture.cancel();
      expect(crop, before);
      await t.pumpAndSettle();
      await expectSame(t);
    }
  });

  testWidgets('loads, fails and tries again', (t) async {
    final late = _Photo();
    await pump(t, page(image: late));
    expect(details.crop, isNull);
    expect(details.turnLeft, isNull);
    expect(find.text('loading'), findsNothing);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('loading'), findsOneWidget);
    late.fail();
    await t.pump();
    await t.pump();
    await t.tap(find.text('again'));
    await t.pump();
    expect(late.loads, 2);
    late.finish(wide);
    await t.pump();
    await t.pump();
    expect(crop!.rect, const Rect.fromLTWH(0, 0, 400, 300));
    expect(changes, hasLength(1));
    expect(details.turnLeft, isNotNull);
  });

  testWidgets('takes another value, another image and no presses', (t) async {
    await pump(t, page());
    const other = RawImageCrop(rect: Rect.fromLTWH(10, 20, 100, 75));
    changes.clear();
    change(() => crop = other);
    await t.pump();
    await t.pump();
    expect(details.crop, other);
    expect(changes, isEmpty);
    await expectSame(t);
    change(() => crop = null);
    await t.pump();
    await t.pump();
    expect(crop!.rect, const Rect.fromLTWH(0, 0, 400, 300));
    final tall = (await t.runAsync(() => _paint(100, 200)))!;
    crop = null;
    photo = _Photo(tall);
    await pump(t, page());
    expect(crop!.rect, const Rect.fromLTWH(0, 0, 100, 200));
    await expectSame(t);
    await pump(t, page(isEnabled: false));
    expect(details.turnLeft, isNull);
    await drag(t, const Offset(200, 150), const Offset(30, 10));
    expect(crop!.rect, const Rect.fromLTWH(0, 0, 100, 200));
    tall.dispose();
  });

  testWidgets('stays in its place in right-to-left text', (t) async {
    await pump(
      t,
      page(
        shapes: const [RawImageCropShape.square()],
        direction: TextDirection.rtl,
      ),
    );
    await drag(t, const Offset(200, 150), const Offset(30, 0));
    expect(crop!.rect.left, 20);
    await expectSame(t);
  });
}

// A page that a finger swipes back, as on iOS.
class _SwipedRoute extends PageRoute<void> {
  _SwipedRoute(this.child);

  final WidgetBuilder child;

  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Builder(builder: child);
}
