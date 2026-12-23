import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

import 'scene.dart';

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
    return WarmUp.drawings([
      GlassPrograms.glass!,
      GlassPrograms.lens!,
      GlassPrograms.group!,
      GlassPrograms.words!,
      GlassPrograms.tail!,
      GlassPrograms.still!,
      GlassPrograms.blur!,
    ], dot.endRecording().toImageSync(64, 64));
  }

  testWidgets('each drawing draws something', (tester) async {
    await tester.runAsync(() async {
      final drawings = await all();
      final blank = <int>[];
      for (final (i, (:draw, :onPage)) in drawings.indexed) {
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
      // The package's own shaders show nothing without their figures.
      expect(blank.length, lessThanOrEqualTo(7));
    });
  });

  testWidgets('a browser has all of them, whatever it runs on', (tester) async {
    await tester.runAsync(() async {
      final drawings = await all();
      expect(drawings.length, greaterThan(60));
      expect(drawings.where((d) => d.onPage), isNotEmpty);
    });
  }, variant: TargetPlatformVariant.all());

  testWidgets('an app has each shader once and what a menu needs, all small', (
    tester,
  ) async {
    WarmUp.web = false;
    expect(WarmUp.wanted, isTrue);
    expect(WarmUp.size, const Size(64, 64));
    await tester.runAsync(() async {
      final drawings = await all();
      expect(drawings, hasLength(7 + 7 + 2));
      expect(drawings.where((d) => d.onPage), isEmpty);
    });
  }, variant: TargetPlatformVariant.all(excluding: {TargetPlatform.android}));

  testWidgets('an app on Android has none', (tester) async {
    WarmUp.web = false;
    expect(WarmUp.wanted, isFalse);
    await tester.runAsync(() async => expect(await all(), isEmpty));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('nothing shows of what is drawn on the page', (tester) async {
    await tester.runAsync(() async {
      final onPage = [
        for (final (:draw, :onPage) in await all())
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
