import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show webCaptures;
import 'package:liquid_glass_design_ui/src/shape/flow.dart' show ShapeFlow;

import 'scene.dart';
import 'shape_scene.dart';
import 'shapes.dart';

const _frame = Duration(milliseconds: 16);

class _Dots extends CustomPainter {
  const _Dots(this.down);
  final bool down;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint();
    for (var row = 0; row < 25; row++) {
      for (var col = 0; col < 40; col++) {
        canvas.drawCircle(
          Offset(2.5 + col * 4.8, (down ? 5.0 : 2.0) + row * 7.6),
          1.6,
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Dots oldDelegate) => oldDelegate.down != down;
}

void main() {
  SceneBinding.instance;
  setUpAll(loadFonts);

  testWidgets(
    'each frame lets go of the picture the browser made of the child',
    (t) async {
      await readyForShapes(t);
      final pictures = <ui.Picture>[];
      final made = ui.Image.onCreate;
      webCaptures = true;
      ui.Image.onCreate = (image) {
        made?.call(image);
        if (image.width != 192 || image.height != 192) return;
        // In a browser the scene makes a picture on its way to the image.
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawImage(image, Offset.zero, Paint());
        pictures.add(recorder.endRecording());
      };
      addTearDown(() {
        webCaptures = kIsWeb;
        ui.Image.onCreate = made;
        for (final picture in pictures) {
          if (!picture.debugDisposed) picture.dispose();
        }
      });
      for (var i = 0; i < 12; i++) {
        await t.pumpWidget(
          stage(
            GlassSilhouette(
              child: SizedBox.square(
                dimension: 64,
                child: Align(
                  alignment: Alignment(i / 6 - 1, 0),
                  child: const SizedBox.square(
                    dimension: 24,
                    child: ColoredBox(color: Color(0xFFFFFFFF)),
                  ),
                ),
              ),
            ),
          ),
          duration: _frame,
        );
      }
      expect(pictures, hasLength(12));
      expect(pictures.where((p) => !p.debugDisposed), isEmpty);
    },
  );

  testWidgets(
    'a thousand dots fade without pairing every dot with every other',
    (t) async {
      await readyForShapes(t, const Size.square(208));
      Widget page(bool down) => stage(
        GlassSilhouette(
          value: down,
          child: CustomPaint(
            size: const Size.square(192),
            painter: _Dots(down),
          ),
        ),
      );
      await t.pumpWidget(page(false));
      final before = await see(t, _frame);
      ShapeFlow.candidates = 0;
      await t.pumpWidget(page(true));
      final motion = shapeOf(t).motion;
      for (
        var i = 0;
        i < 12 && motion.veils.isEmpty && motion.flow == null;
        i++
      ) {
        await see(t, _frame);
      }
      expect(ShapeFlow.candidates, 0);
      expect(motion.veils, isNotEmpty);
      expect(motion.flow, isNull);
      for (var i = 0; i < 40 && !motion.isAtRest; i++) {
        await t.pump(_frame);
      }
      expect(motion.isAtRest, isTrue);
      final after = await see(t, _frame);
      expect(after.changed(before).isEmpty, isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(page(true));
      expect(after.rgba, (await see(t, _frame)).rgba);
    },
  );

  for (final (what, size, dpr) in const [
    ('a thin divider', Size(400, 1), 1.0),
    ('a tall divider', Size(1, 400), 1.0),
    ('a large square', Size.square(1024), 3.0),
    ('a very large square', Size.square(4096), 3.0),
  ]) {
    testWidgets('$what changes with pictures that fit on the phone', (t) async {
      await readyForShapes(t);
      final sizes = <Size>[];
      final made = ui.Image.onCreate;
      ui.Image.onCreate = (image) {
        sizes.add(Size(image.width.toDouble(), image.height.toDouble()));
        made?.call(image);
      };
      addTearDown(() => ui.Image.onCreate = made);
      Widget page(bool filled) => stage(
        MediaQuery(
          data: MediaQueryData(devicePixelRatio: dpr),
          child: OverflowBox(
            minWidth: size.width,
            maxWidth: size.width,
            minHeight: size.height,
            maxHeight: size.height,
            child: GlassSilhouette(
              value: filled,
              duration: const Duration(milliseconds: 64),
              child: ColoredBox(
                color: filled
                    ? const Color(0xFFFFFFFF)
                    : const Color(0x00000000),
              ),
            ),
          ),
        ),
      );
      await t.pumpWidget(page(false));
      expect(t.getSize(find.byType(GlassSilhouette)), size);
      void checkSizes() {
        expect(sizes, isNotEmpty);
        expect(
          sizes.map((s) => s.longestSide),
          everyElement(lessThanOrEqualTo(4096)),
        );
        expect(
          sizes.map((s) => s.width * s.height),
          everyElement(lessThanOrEqualTo(2048 * 2048)),
        );
      }

      checkSizes();
      final before = await see(t, _frame);
      await t.pumpWidget(page(true));
      checkSizes();
      final motion = shapeOf(t).motion;
      bool isChanging() => motion.veils.isNotEmpty || motion.flow != null;
      for (var i = 0; i < 8 && !isChanging(); i++) {
        await see(t, _frame);
      }
      expect(isChanging(), isTrue);
      for (var i = 0; i < 8 && !motion.isAtRest; i++) {
        await t.pump(_frame);
      }
      expect(motion.isAtRest, isTrue);
      final after = await see(t, _frame);
      checkSizes();
      expect(after.changed(before, by: 0).isEmpty, isFalse);
    });
  }

  testWidgets('a sentence flows, however long its line is', (t) async {
    await readyForShapes(t, const Size(640, 64));
    Widget page(bool down) => stage(
      GlassSilhouette(
        value: down,
        child: CustomPaint(size: const Size(600, 24), painter: _Letters(down)),
      ),
    );
    await t.pumpWidget(page(false));
    await see(t, _frame);
    await t.pumpWidget(page(true));
    final motion = shapeOf(t).motion;
    for (var i = 0; i < 12 && motion.flow == null; i++) {
      await see(t, _frame);
    }
    expect(motion.flow, isNotNull);
    expect(motion.veils, isEmpty);
  });

  testWidgets('a count that never stops lets go of the digits that vanish', (
    t,
  ) async {
    await readyForShapes(t);
    final count = ValueNotifier('22');
    addTearDown(count.dispose);
    const style = TextStyle(fontFamily: plex, fontSize: 72);
    await t.pumpWidget(
      stage(changing(count, (s) => GlassText(s, style: style))),
    );
    final motion = shapeOf(t).motion;
    count.value = '1';
    for (var i = 0; i < 12 && motion.flow == null; i++) {
      await see(t, _frame);
    }
    final flow = motion.flow!;
    const tick = Duration(milliseconds: 20);
    await t.pump(tick);
    var most = 0;
    for (var i = 0; i < 60; i++) {
      count.value = i.isEven ? '22' : '1';
      for (var frame = 0; frame < 5; frame++) {
        await t.pump(tick);
        if (flow.roomCount > most) most = flow.roomCount;
      }
      expect(motion.flow, same(flow));
      expect(motion.now!.parts.join(), count.value);
    }
    // The two digits and at most four still on their way out.
    expect(most, lessThanOrEqualTo(6));
    for (var i = 0; i < 90 && !motion.isAtRest; i++) {
      await t.pump(_frame);
    }
    expect(motion.isAtRest, isTrue);
    expect(motion.now!.parts.join(), '1');
  });

  for (final text in [false, true]) {
    final what = text
        ? 'clearing a word'
        : 'collapsing a silhouette during a fade';
    testWidgets('$what releases its pictures while it stays mounted', (
      t,
    ) async {
      await readyForShapes(t, const Size.square(400));
      Widget page(int n) => stage(
        text
            ? GlassText(
                n == 0 ? '' : 'Day',
                style: const TextStyle(fontFamily: plex, fontSize: 96),
                change: GlassShapeChange.none,
              )
            : GlassSilhouette(
                value: n,
                change: GlassShapeChange.fade,
                child: SizedBox.square(
                  dimension: n == 0 ? 0 : 384,
                  child: Align(
                    alignment: n == 1
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: const SizedBox.square(
                      dimension: 160,
                      child: ColoredBox(color: Color(0xFFFFFFFF)),
                    ),
                  ),
                ),
              ),
      );
      final images = <ui.Image>[];
      final made = ui.Image.onCreate;
      ui.Image.onCreate = (image) {
        images.add(image);
        made?.call(image);
      };
      addTearDown(() => ui.Image.onCreate = made);
      await t.pumpWidget(page(1));
      final box = shapeOf(t);
      if (!text) {
        await t.pumpWidget(page(2));
        for (var i = 0; i < 10; i++) {
          await t.pump(_frame);
        }
        expect(box.motion.veils, isNotEmpty);
      }
      final shaders = box.shaders.toList();
      expect(shaders, isNotEmpty);
      int held() => images.where((image) => !image.debugDisposed).length;
      expect(held(), greaterThan(0));
      await t.pumpWidget(page(0));
      expect(shapeOf(t), same(box));
      expect(box.size.isEmpty, isTrue);
      expect(held(), 0);
      expect(shaders.every((shader) => shader.debugDisposed), isTrue);
      expect(box.motion.isAtRest, isTrue);
      if (!text) expect(box.motion.now, isNull);
      await t.pumpWidget(page(1));
      final back = await see(t, _frame);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(page(1));
      expect(back.rgba, (await see(t, _frame)).rgba);
    });
  }

  testWidgets('only the last drawing keeps a shader after several fades', (
    t,
  ) async {
    await readyForShapes(t);
    Widget page(String value) => stage(
      GlassText(
        value,
        style: const TextStyle(fontFamily: plex, fontSize: 72),
        change: GlassShapeChange.fade,
      ),
    );
    await t.pumpWidget(page('1'));
    final box = shapeOf(t);
    for (final digit in ['2', '3', '4', '5']) {
      await t.pumpWidget(page(digit));
      for (var i = 0; i < 9; i++) {
        await t.pump(_frame);
      }
    }
    final during = box.shaders.toList();
    expect(during.length, greaterThan(2));
    for (var i = 0; i < 40; i++) {
      await t.pump(_frame);
    }
    expect(box.motion.isAtRest, isTrue);
    expect(box.motion.now!.parts.join(), '5');
    expect(box.shaders, hasLength(1));
    expect(during.where((shader) => !shader.debugDisposed), [
      box.shaders.single,
    ]);
  });
}

// Thirty strokes on a line.
class _Letters extends CustomPainter {
  const _Letters(this.down);

  final bool down;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 30; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * 20 + 4, down ? 8 : 4, 8, down ? 12 : 16),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_Letters old) => old.down != down;
}
