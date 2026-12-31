import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/strips.dart';

import 'scene.dart';

// A blur reads as few pixels as it can. What it shows must still be the blur, over fine patterns too: those are where too few would show.
void main() {
  SceneBinding.instance;

  const wide = 640, high = 200;

  // As light at [x] as waves [period] pixels long make it, 0 to 255.
  double page(int x, double period) =>
      127.5 + 127.5 * math.sin(2 * math.pi * x / period + .7);

  Future<ui.Image> waves(double period) async {
    final pixels = Uint8List(wide * high * 4);
    for (var y = 0; y < high; y++) {
      for (var x = 0; x < wide; x++) {
        final i = (y * wide + x) * 4;
        pixels.fillRange(i, i + 3, page(x, period).round());
        pixels[i + 3] = 255;
      }
    }
    final made = await ui.ImageDescriptor.raw(
      await ui.ImmutableBuffer.fromUint8List(pixels),
      width: wide,
      height: high,
      pixelFormat: ui.PixelFormat.rgba8888,
    ).instantiateCodec();
    return (await made.getNextFrame()).image;
  }

  // The same, blurred by [sigma] pixels.
  double blurred(int x, double period, double sigma) {
    final reach = (4 * sigma).ceil();
    var sum = 0.0, all = 0.0;
    for (var i = -reach; i <= reach; i++) {
      final w = math.exp(-i * i / 2 / sigma / sigma);
      sum += w * page(x + i, period);
      all += w;
    }
    return sum / all;
  }

  testWidgets(
    'a blur is no more than 3 % off what it should be, over any waves',
    (t) async {
      await ready(t);
      final off = <String, double>{};
      await t.runAsync(() async {
        for (final period in const [
          2.3,
          3.0,
          4.4,
          5.1,
          6.6,
          8.0,
          9.5,
          12,
          18,
        ]) {
          final image = await waves(period.toDouble());
          for (final sigma in const [2.0, 2.8, 3.3, 4.3, 4.6, 6.2, 8, 24, 60]) {
            final all = Offset.zero & const Size(640, 200),
                strips = Strips(image, [Spot(image, all, all, 1)], 1),
                looks = strips.look([
                  (
                    (
                      part: all,
                      sigma: sigma.toDouble(),
                      within: null,
                      mirrored: false,
                    ),
                    Spot(image, all, all, 1),
                    null,
                  ),
                ]);
            final rec = ui.PictureRecorder();
            looks.at.single.draw(ui.Canvas(rec), ui.Paint());
            final shown = rec.endRecording().toImageSync(wide, high),
                bytes = (await shown.toByteData())!;
            for (var x = 300; x < 340; x++) {
              final light = bytes.getUint8((high ~/ 2 * wide + x) * 4),
                  e = (light - blurred(x, period.toDouble(), sigma.toDouble()))
                      .abs();
              off['$sigma'] = math.max(off['$sigma'] ?? 0, e);
            }
          }
        }
      });
      expect(off.values, everyElement(lessThan(7.7)), reason: '$off');
    },
  );

  testWidgets('a blur of a picture that is clear around a bar keeps it so', (
    t,
  ) async {
    await ready(t);
    final off = <String, double>{};
    await t.runAsync(() async {
      // A red bar from 300 to 340, half see-through.
      final rec = ui.PictureRecorder();
      ui.Canvas(rec).drawRect(
        const Rect.fromLTRB(300, 0, 340, 200),
        ui.Paint()..color = const Color(0x80FF0000),
      );
      final bar = rec.endRecording().toImageSync(wide, high);
      for (final sigma in const [.3, .9, 1.6, 3.0, 6.0, 13.0, 24.0]) {
        final strips = Strips.clear(bar.clone())..hold(),
            looks = strips.blurred(sigma)..hold(),
            rec = ui.PictureRecorder();
        looks.at.single.draw(ui.Canvas(rec), ui.Paint());
        final shown = rec.endRecording().toImageSync(wide, high),
            bytes = (await shown.toByteData())!;
        looks.release();
        strips.release();
        final reach = (4 * sigma).ceil();
        for (var x = 200; x < 440; x++) {
          var sum = 0.0, all = 0.0;
          for (var i = -reach; i <= reach; i++) {
            final w = math.exp(-i * i / 2 / sigma / sigma);
            if (x + i >= 300 && x + i < 340) sum += w;
            all += w;
          }
          final at = (high ~/ 2 * wide + x) * 4,
              red = bytes.getUint8(at),
              alpha = bytes.getUint8(at + 3);
          expect((red - alpha).abs(), lessThan(2), reason: '$sigma at $x');
          final e = (alpha - 128 * sum / all).abs();
          off['$sigma'] = math.max(off['$sigma'] ?? 0, e);
        }
      }
    });
    expect(off.values, everyElement(lessThan(1.5)), reason: '$off');
  });
}
