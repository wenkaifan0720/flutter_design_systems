import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/shape/picture.dart';
import 'package:liquid_glass_design_ui/src/silhouette.dart' show GlassShapeBox;

import 'scene.dart';
import 'shape_scene.dart';
import 'shapes.dart';

const _frame = Duration(milliseconds: 16);
const _style = TextStyle(fontFamily: plex, fontSize: 64);

Future<void> _flow(WidgetTester t) async {
  final motion = shapeOf(t).motion;
  for (var i = 0; i < 12 && motion.flow == null; i++) {
    await see(t, _frame);
  }
  expect(motion.flow, isNotNull);
}

Widget _drawing(int value, Size size, double side, double x) => GlassSilhouette(
  value: value,
  child: SizedBox.fromSize(
    size: size,
    child: Align(
      alignment: Alignment(x, 0),
      child: SizedBox.square(
        dimension: side,
        child: const ColoredBox(color: Color(0xFFFFFFFF)),
      ),
    ),
  ),
);

void _web() {
  PictureReader.debugOnWeb = true;
  addTearDown(() => PictureReader.debugOnWeb = false);
}

void main() {
  SceneBinding.instance;
  setUpAll(loadFonts);

  testWidgets('a drawing that changes every frame lets go of old pictures', (
    t,
  ) async {
    await readyForShapes(t);
    _web();
    // Keep the first read in flight even after the drawing is taken down.
    final read = Completer<ByteData?>();
    PictureReader.debugRead = (_) => read.future;
    addTearDown(() => PictureReader.debugRead = null);
    final pictures = <ui.Image>[];
    final create = ui.Image.onCreate;
    ui.Image.onCreate = (image) {
      create?.call(image);
      if (image.width == 576 && image.height == 192) pictures.add(image);
    };
    addTearDown(() => ui.Image.onCreate = create);
    Widget page(int i) => stage(
      GlassSettings(
        glass: false,
        child: _drawing(i, const Size(300, 100), 56, i / 20 - 1),
      ),
    );
    int kept() => pictures.where((image) => !image.debugDisposed).length;
    await t.pumpWidget(page(0));
    final motion = shapeOf(t).motion;
    final shown = {motion.now};
    var peak = 0;
    for (var i = 1; i <= 40; i++) {
      await t.pumpWidget(page(i), duration: _frame);
      shown.add(motion.now);
      final held = kept();
      if (held > peak) peak = held;
    }
    await t.pumpWidget(const SizedBox(), duration: _frame);
    final remaining = kept();
    read.complete(null);
    for (var i = 0; i < 6; i++) {
      await see(t, _frame);
    }
    expect(pictures, isNotEmpty);
    expect(remaining, 0);
    expect(peak, lessThan(10));
    expect(shown.length, greaterThan(2));
  });

  testWidgets('when many drawings change at once the rest fade', (t) async {
    await readyForShapes(t);
    _web();
    Widget grid(bool end) => stage(
      GlassSettings(
        glass: false,
        child: Wrap(
          children: [
            for (var i = 0; i < 72; i++)
              _drawing(end ? 1 : 0, const Size.square(16), 8, end ? 1 : -1),
          ],
        ),
      ),
    );
    await t.pumpWidget(grid(false));
    await t.pumpWidget(grid(true), duration: _frame);
    final queued = PictureReader.pending;
    await t.pump(_frame);
    final fading = t.allRenderObjects
        .whereType<GlassShapeBox>()
        .where((box) => box.motion.veils.isNotEmpty)
        .length;
    await t.pumpWidget(const SizedBox(), duration: _frame);
    final left = PictureReader.pending;
    for (var i = 0; i < 6; i++) {
      await see(t, _frame);
    }
    expect(queued, lessThanOrEqualTo(128));
    expect(fading, greaterThan(0));
    expect(left, 0);
  });

  testWidgets('a long number fades as a whole even when asked to flow', (
    t,
  ) async {
    await readyForShapes(t);
    for (final (length, change) in [
      (601, null),
      (10000, null),
      (10000, GlassShapeChange.flow),
    ]) {
      Widget number(String value) => stage(
        GlassSettings(
          glass: false,
          child: GlassText(
            value,
            style: const TextStyle(fontFamily: plex, fontSize: 2),
            change: change,
          ),
        ),
      );
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(number('1' * length));
      final motion = shapeOf(t).motion;
      final before = motion.now!;
      await t.pumpWidget(number('2' * length), duration: _frame);
      expect(motion.veils, hasLength(2));
      // Each row and column of the matching table stands for one part.
      expect((before.parts.length + 1) * (motion.now!.parts.length + 1), 4);
      for (final veil in motion.veils) {
        expect(veil.places, hasLength(1));
      }
      await t.pumpAndSettle(_frame);
      expect(motion.now!.parts.join(), '2' * length);
      expect(motion.isAtRest, isTrue);
    }
  });

  testWidgets(
    'a paragraph flows where it is asked to, and most of it stands still',
    (t) async {
      await readyForShapes(t);
      final rest = ' and a word more' * 20;
      Widget page(String word) => stage(
        SizedBox(
          width: 700,
          child: GlassText(
            'It is $word today$rest',
            style: const TextStyle(fontFamily: plex, fontSize: 24),
            change: GlassShapeChange.flow,
          ),
        ),
      );
      await t.pumpWidget(page('warm'));
      final motion = shapeOf(t).motion;
      await t.pumpWidget(page('cool'), duration: _frame);
      await _flow(t);
      expect(motion.veils, isEmpty);
      expect(motion.flow, isNotNull);
      await t.pumpAndSettle(_frame);
      expect(motion.now!.parts.join(), 'It is cool today$rest');
      expect(motion.isAtRest, isTrue);
    },
  );

  testWidgets('a muted clock keeps only the fade and its latest time', (
    t,
  ) async {
    await readyForShapes(t);
    Widget clock(int second, {bool running = false}) => stage(
      TickerMode(
        enabled: running,
        child: GlassText(
          '12:${second.toString().padLeft(2, '0')}',
          style: const TextStyle(fontFamily: plex, fontSize: 48),
          change: GlassShapeChange.fade,
        ),
      ),
    );
    await t.pumpWidget(clock(0));
    final motion = shapeOf(t).motion;
    for (var i = 1; i < 60; i++) {
      await t.pumpWidget(clock(i), duration: _frame);
    }
    expect(motion.kept, 3);
    await t.pumpWidget(clock(59, running: true), duration: _frame);
    await t.pumpAndSettle(_frame);
    expect(motion.now!.parts.join(), '12:59');
    expect(motion.kept, 1);
  });

  for (final step in ['making', 'reading']) {
    testWidgets('a drawing still changes when $step its image fails', (
      t,
    ) async {
      await readyForShapes(t);
      Widget page(bool end) => stage(
        GlassSettings(
          glass: false,
          child: _drawing(end ? 1 : 0, const Size(300, 24), 22, end ? 1 : -1),
        ),
      );
      await t.pumpWidget(page(false));
      final before = await see(t, _frame);
      final pictures = <ui.Picture>[], images = <ui.Image>[];
      final picture = ui.Picture.onCreate, create = ui.Image.onCreate;
      addTearDown(() {
        ui.Image.onCreate = create;
        ui.Picture.onCreate = picture;
        PictureReader.debugRead = null;
      });
      ui.Picture? last;
      ui.Picture.onCreate = (one) {
        picture?.call(one);
        last = one;
      };
      ui.Image.onCreate = (image) {
        create?.call(image);
        // What it is traced from. The drawing itself is 2048 wide.
        if (image.width != 2040) return;
        pictures.add(last!);
        images.add(image);
        if (step == 'making' && images.length == 1) {
          image.dispose();
          throw StateError('Image too wide');
        }
      };
      // The first read fails while the second is still on its way.
      final second = Completer<ByteData?>();
      PictureReader.debugRead = (image) => image == images.first
          ? Future.error(StateError('Image too wide'))
          : second.future;
      await t.pumpWidget(page(true), duration: _frame);
      final motion = shapeOf(t).motion;
      expect(images, hasLength(2));
      expect(pictures.first.debugDisposed, isTrue);
      expect(images.first.debugDisposed, isTrue);
      second.completeError(StateError('Image too wide'));
      expect(motion.veils, isNotEmpty);
      await t.pumpAndSettle(_frame);
      expect(images.last.debugDisposed, isTrue);
      expect(motion.isAtRest, isTrue);
      final after = await see(t, _frame);
      expect(
        after.colour(const Offset(299, 64)),
        before.colour(const Offset(21, 64)),
      );
      expect(
        after.colour(const Offset(21, 64)),
        isNot(before.colour(const Offset(21, 64))),
      );
    });
  }

  testWidgets('a foreground and a background leave just the letters of glass', (
    t,
  ) async {
    await readyForShapes(t);
    TextFigures.clear();
    final style = _style.copyWith(
      foreground: Paint()..color = const Color(0x4000FFFF),
      background: Paint()..color = const Color(0xFFFF0000),
    );
    Widget time(String value, TextStyle face) =>
        stripes(GlassText(value, style: face));
    await t.pumpWidget(time('1:03', style));
    await t.pumpWidget(time('1:04', style), duration: _frame);
    await _flow(t);
    await t.pumpAndSettle(_frame);
    final painted = await see(t, _frame);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(time('1:04', _style));
    expect(painted.rgba, (await see(t, _frame)).rgba);
  });

  testWidgets('matching letters below the last line stay out of the flow', (
    t,
  ) async {
    await readyForShapes(t);
    TextFigures.clear();
    Widget label(String text) => stage(
      GlassSettings(
        glass: false,
        child: GlassText(text, maxLines: 1, style: _style),
      ),
    );
    await t.pumpWidget(label('A\nB'));
    await t.pumpWidget(label('C\nB'), duration: _frame);
    await _flow(t);
    await see(t, _frame);
    expect(t.takeException(), isNull);
    expect(shapeOf(t).motion.now!.parts, ['C']);
    expect(TextFigures.count, 2);
    await t.pumpAndSettle(_frame);
    final last = await see(t, _frame);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(label('C\nB'));
    final fresh = await see(t, _frame);
    expect(last.rgba, fresh.rgba);
  });

  testWidgets('the last number is painted when a short flow ends under it', (
    t,
  ) async {
    await readyForShapes(t);
    Widget number(String value) => stage(
      GlassSettings(
        glass: false,
        child: GlassText(
          value,
          style: _style,
          duration: const Duration(milliseconds: 80),
        ),
      ),
    );
    await t.pumpWidget(number('1'));
    await t.pumpWidget(number('2'), duration: _frame);
    await _flow(t);
    final motion = shapeOf(t).motion;
    await t.pump(_frame);
    await t.pump(_frame);
    await t.pumpWidget(
      number('111'),
      duration: const Duration(milliseconds: 8),
    );
    expect(motion.flow, isNotNull);
    await t.pumpAndSettle(_frame);
    expect(find.semantics.byLabel('111'), findsOneWidget);
    expect(motion.now!.parts.join(), '111');
    expect(motion.isAtRest, isTrue);
    final last = await see(t, _frame);
    final size = t.getSize(find.byType(GlassText));
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(number('111'));
    expect(size, t.getSize(find.byType(GlassText)));
    expect(last.rgba, (await see(t, _frame)).rgba);
  });

  for (final change in [GlassShapeChange.flow, GlassShapeChange.fade]) {
    testWidgets(
      'a clipped label keeps off its neighbour during a ${change.name}',
      (t) async {
        await readyForShapes(t);
        Widget label(
          String value, [
          TextOverflow overflow = TextOverflow.clip,
        ]) => stage(
          GlassSettings(
            glass: false,
            child: SizedBox(
              width: 80,
              child: GlassText(
                value,
                style: _style,
                softWrap: false,
                overflow: overflow,
                change: change,
              ),
            ),
          ),
        );
        const neighbour = Rect.fromLTWH(200, 0, 120, 128);
        await t.pumpWidget(label('12345'));
        final before = await see(t, _frame);
        for (final next in ['67890', '1', '12345']) {
          await t.pumpWidget(label(next), duration: _frame);
          if (change == GlassShapeChange.flow) await _flow(t);
          final motion = shapeOf(t).motion;
          for (var i = 0; i < 90 && !motion.isAtRest; i++) {
            final now = await see(t, _frame);
            expect(
              difference(before, now, neighbour).pixels,
              0,
              reason: 'to $next, frame $i',
            );
          }
          expect(motion.isAtRest, isTrue);
        }
        await t.pumpWidget(
          label('12345', TextOverflow.visible),
          duration: _frame,
        );
        expect(
          difference(before, await see(t, _frame), neighbour).pixels,
          greaterThan(0),
        );
      },
    );
  }

  testWidgets(
    'a font that arrives during a change leaves no fallback letters',
    (t) async {
      await readyForShapes(t);
      TextFigures.clear();
      const family = 'Late Plex';
      Widget number(String text) => stage(
        GlassText(
          text,
          style: const TextStyle(fontFamily: family, fontSize: 64),
        ),
      );
      final reads = <(ui.Image, Completer<ByteData?>)>[];
      PictureReader.debugRead = (image) {
        final read = Completer<ByteData?>();
        reads.add((image, read));
        return read.future;
      };
      addTearDown(() => PictureReader.debugRead = null);
      await t.pumpWidget(number('8'));
      final width = shapeOf(t).size.width;
      await t.pumpWidget(number('9'), duration: _frame);
      expect(reads, isNotEmpty);
      final bytes = File('example/assets/IBMPlexSans-600.ttf')
          .readAsBytesSync();
      await t.runAsync(() => ui.loadFontFromList(bytes, fontFamily: family));
      await t.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.system.name,
        SystemChannels.system.codec.encodeMessage({'type': 'fontsChange'}),
        (_) {},
      );
      await t.pump(_frame);
      expect(shapeOf(t).size.width, isNot(width));
      PictureReader.debugRead = null;
      for (final (image, read) in reads) {
        read.complete(await t.runAsync<ByteData?>(() => image.toByteData()));
      }
      await t.pump(_frame);
      await t.pump(_frame);
      expect(TextFigures.count, 0);
      await t.pumpWidget(number('8'), duration: _frame);
      await _flow(t);
      expect(TextFigures.count, 2);
    },
  );
}
