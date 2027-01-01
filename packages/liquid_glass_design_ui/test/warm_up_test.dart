import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

import 'scene.dart';

// A canvas that only notes, in pixels, how far the blurs reach that are drawn on it, three times their strength, and how large the corners are
// that it is cut to.
class _Notes implements Canvas {
  _Notes(this.reaches, this.corners);

  final Set<int> reaches, corners;
  double _scale = 1;

  @override
  void scale(double sx, [double? sy]) => _scale *= sx;

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    final sigma = RegExp(r'blur\(([\d.]+)').firstMatch('${paint.imageFilter}');
    if (sigma == null) return;
    reaches.add((3 * double.parse(sigma[1]!) * _scale).ceil());
  }

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) =>
      corners.add((rrect.blRadiusX * _scale).round());

  @override
  void noSuchMethod(Invocation invocation) {}
}

// What is drawn after the first page so that a browser has compiled it before somebody taps.
void main() {
  SceneBinding.instance;
  setUp(() => WarmUp.web = true);
  tearDown(() => WarmUp.web = false);

  Future<Uint8List> bytes(ui.Picture picture, int wide, int high) async {
    final image = picture.toImageSync(wide, high),
        data = await image.toByteData();
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }

  Future<List<WarmUpDrawing>> all() async {
    await GlassPrograms.load();
    final dot = ui.PictureRecorder();
    Canvas(dot).drawPaint(Paint());
    return WarmUp.drawings(dot.endRecording().toImageSync(64, 64));
  }

  testWidgets('each drawing draws something', (tester) async {
    await tester.runAsync(() async {
      final drawings = await all();
      final blank = <int>[];
      for (final (i, (program: _, :draw, :onPage)) in drawings.indexed) {
        if (onPage) continue;
        final rec = ui.PictureRecorder(), canvas = Canvas(rec);
        draw(canvas);
        final got = await bytes(
          rec.endRecording(),
          WarmUp.size.width.toInt(),
          WarmUp.size.height.toInt(),
        );
        if (got.every((b) => b == 0)) blank.add(i);
      }
      // The package's own shaders show nothing without their figures, and half a pixel at the edge is rounded away.
      expect(blank.length, lessThanOrEqualTo(18), reason: '$blank');
    });
  });

  testWidgets('a browser has all of them, whatever it runs on', (tester) async {
    await tester.runAsync(() async {
      final drawings = await all();
      expect(drawings.length, greaterThan(60));
      expect(drawings.where((d) => d.onPage), isNotEmpty);
    });
  }, variant: TargetPlatformVariant.all());

  testWidgets(
    'a browser has a blur of each reach that Skia has a program for',
    (tester) async {
      await tester.runAsync(() async {
        final reaches = <int>{};
        for (final (program: _, :draw, onPage: _) in await all()) {
          draw(_Notes(reaches, {}));
        }
        for (final (from, to) in const [
          (1, 1),
          (2, 2),
          (3, 3),
          (4, 7),
          (8, 11),
          (12, 99),
        ]) {
          expect(
            reaches.any((reach) => reach >= from && reach <= to),
            isTrue,
            reason: 'none reaches $from to $to pixels, only $reaches',
          );
        }
      });
    },
  );

  testWidgets(
    'a browser has the corners of a card and of a sheet as large as its screen',
    (tester) async {
      addTearDown(tester.view.resetDevicePixelRatio);
      // Skia has a program for those of up to 64 pixels, and one for larger ones.
      for (final (ratio, card, sheet) in const [
        (2.0, 52, 76),
        (3.0, 78, 114),
      ]) {
        tester.view.devicePixelRatio = ratio;
        await tester.runAsync(() async {
          final corners = <int>{};
          for (final (program: _, :draw, onPage: _) in await all()) {
            draw(_Notes({}, corners));
          }
          expect(corners, containsAll([card, sheet]), reason: 'at $ratio');
        });
      }
    },
  );

  testWidgets(
    'an app has each shader once and what parts draw first, all small',
    (tester) async {
      WarmUp.web = false;
      expect(WarmUp.wanted, isTrue);
      expect(WarmUp.size, const Size(64, 64));
      await tester.runAsync(() async {
        final drawings = await all();
        expect(drawings, hasLength(9 + 7 + 2 + 3 + 5 + 5));
        expect(drawings.where((d) => d.onPage), isEmpty);
        expect(drawings.map((d) => d.program).nonNulls.toSet(), {
          ...GlassProgram.values,
        });
        // What a touch needs, a tinted button's first as the page has one; then the edge under a bar for the first scroll, then the rest.
        // A popover's tail comes before what flows from one page to the next.
        expect(drawings.take(7).map((d) => d.program), [
          GlassProgram.glass,
          GlassProgram.lens,
          null,
          null,
          null,
          GlassProgram.tail,
          GlassProgram.group,
        ]);
        for (final (i, (:program, :draw, onPage: _)) in drawings.indexed) {
          if (program != null) continue;
          final rec = ui.PictureRecorder();
          draw(Canvas(rec));
          final got = await bytes(rec.endRecording(), 64, 64);
          expect(got.any((b) => b != 0), isTrue, reason: 'drawing $i');
        }
      });
    },
    variant: TargetPlatformVariant.all(excluding: {TargetPlatform.android}),
  );

  testWidgets('an app on Android has none', (tester) async {
    WarmUp.web = false;
    expect(WarmUp.wanted, isFalse);
    await tester.runAsync(() async => expect(await all(), isEmpty));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('nothing shows of what is drawn on the page', (tester) async {
    await tester.runAsync(() async {
      final onPage = [
        for (final (program: _, :draw, :onPage) in await all())
          if (onPage) draw,
      ];
      expect(onPage, isNotEmpty);
      for (final color in const [
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFF3478F6),
      ]) {
        Future<Uint8List> page([void Function(Canvas canvas)? draw]) {
          final rec = ui.PictureRecorder(), canvas = Canvas(rec);
          canvas.drawColor(color, BlendMode.src);
          draw?.call(canvas);
          return bytes(rec.endRecording(), 400, 300);
        }

        final empty = await page();
        for (final draw in onPage) {
          expect(await page(draw), empty);
        }
      }
    });
  });

  // Runs the warm-up under a host and tells what the page got: a drawing, or none.
  Future<(List<bool> seen, Future<void> Function(bool Function()) goOn)> warm(
    WidgetTester tester,
    void Function() done,
  ) async {
    await tester.runAsync(GlassPrograms.load);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: GlassHost(child: SizedBox.expand()),
      ),
    );
    final trial = GlassPrograms.trial, seen = <bool>[];
    void see() => seen.add(trial.value != null);
    trial.addListener(see);
    addTearDown(() => trial.removeListener(see));
    unawaited(GlassPrograms.warm().then((_) => done()));
    return (
      seen,
      (bool Function() until) async {
        for (var i = 0; i < 3000 && !until(); i++) {
          await tester.pump(const Duration(milliseconds: 20));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 1)),
          );
        }
        expect(until(), isTrue);
      },
    );
  }

  testWidgets('on the page one takes the place of the last', (tester) async {
    final onPage = (await tester.runAsync(all))!.map((d) => d.onPage).toList();
    var rows = 0;
    for (final (i, on) in onPage.indexed) {
      if (on && (i == 0 || !onPage[i - 1])) rows++;
    }
    var done = false;
    final (seen, goOn) = await warm(tester, () => done = true);
    await goOn(() => done);
    expect(seen.where((on) => on).length, onPage.where((on) => on).length);
    expect(seen.where((on) => !on).length, rows, reason: 'only after a row');
    expect(GlassPrograms.trial.value, isNull);
  });

  testWidgets('and goes when somebody comes', (tester) async {
    var done = false;
    final (seen, goOn) = await warm(tester, () => done = true);
    await goOn(() => seen.isNotEmpty);
    final finger = await tester.startGesture(const Offset(10, 10));
    await goOn(() => GlassPrograms.trial.value == null);
    seen.clear();
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(seen, isEmpty, reason: 'a second under a finger');
    await finger.up();
    await goOn(() => done);
  });

  testWidgets('a host shows them for one frame each', (tester) async {
    var drawn = 0;
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: GlassHost(child: SizedBox.expand()),
      ),
    );
    GlassPrograms.trial.value = (_) => drawn++;
    await tester.pump();
    expect(drawn, 1);
    GlassPrograms.trial.value = null;
    await tester.pump();
    expect(drawn, 1);
  });
}
