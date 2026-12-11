import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';

void main() {
  group('PixelGrid', () {
    test(
      'an art pixel is a whole number of device pixels at every density',
      () {
        final want = [
          (1.0, 2),
          (1.5, 3),
          (2.0, 4),
          (2.625, 5),
          (3.0, 6),
          (3.5, 7),
          (1.1, 2),
          (1.25, 3),
        ];
        for (final (dpr, px) in want) {
          final grid = PixelGrid(devicePixelRatio: dpr);
          expect(grid.devicePixels, px, reason: 'dpr $dpr');
          expect(grid.unit * dpr, closeTo(px, 1e-9), reason: 'dpr $dpr');
          // Ten art pixels land on whole device pixels.
          final device = grid.art(10) * dpr;
          expect(device, closeTo(device.roundToDouble(), 1e-9));
        }
      },
    );

    test('snap moves a box onto the grid', () {
      final grid = const PixelGrid(devicePixelRatio: 2.625);
      for (final x in [0.0, 0.3, 1.7, 13.37, 101.9]) {
        final at = Offset(x, x * 2);
        final moved = at + grid.snap(at);
        final dx = moved.dx * 2.625 / grid.devicePixels;
        final dy = moved.dy * 2.625 / grid.devicePixels;
        expect(dx, closeTo(dx.roundToDouble(), 1e-6), reason: 'x $x');
        expect(dy, closeTo(dy.roundToDouble(), 1e-6), reason: 'y $x');
        expect(grid.snap(at).distance, lessThan(grid.unit));
      }
    });

    test('floor, round and ceil count art pixels', () {
      final grid = const PixelGrid(devicePixelRatio: 2);
      expect(grid.floor(9.9), 4);
      expect(grid.round(9.9), 5);
      expect(grid.ceil(8.1), 5);
      expect(grid.ceil(8), 4);
    });
  });

  group('PixelShape', () {
    test('corners are stepped alike on all four', () {
      final s = PixelShape.box(10, 8, PixelCorners.medium);
      // Row 0 is cut by 2 at both ends, row 1 by 1, the rest full.
      expect(s.starts.take(3), [2, 1, 0]);
      expect(s.ends.take(3), [8, 9, 10]);
      expect(s.starts.skip(5), [0, 1, 2]);
      expect(s.ends.skip(5), [10, 9, 8]);
    });

    test('an outline is one pixel wide and closed', () {
      final s = PixelShape.box(6, 6, PixelCorners.small);
      final edge = s.outline().rects().fold<int>(0, (n, r) => n + r.$3 * r.$4);
      final inner = s.erode();
      final filled = s.fill().rects().fold<int>(0, (n, r) => n + r.$3 * r.$4);
      final innerFilled = inner.fill().rects().fold<int>(
        0,
        (n, r) => n + r.$3 * r.$4,
      );
      expect(edge, filled - innerFilled);
    });

    test('the bevel mirrors in right to left', () {
      final s = PixelShape.box(8, 8, PixelCorners.small).erode();
      final (ltrLight, _) = s.bevel(rtl: false);
      final (rtlLight, _) = s.bevel(rtl: true);
      final l = ltrLight.rects().toList();
      final r = rtlLight.rects().toList();
      // Light on the top start: left column in LTR, right column in RTL.
      bool hasColumn(List<(int, int, int, int)> rects, int x) =>
          rects.any((q) => q.$1 == x && q.$4 > 1);
      expect(hasColumn(l, s.starts[3]), isTrue);
      expect(hasColumn(r, s.ends[3] - 1), isTrue);
    });
  });

  test('large pixel type is set smaller and shown in whole blocks', () {
    const display = TextStyle(
      fontFamily: 'packages/pixel_art_ui/Pixel Art 12',
      fontSize: 48,
    );
    const body = TextStyle(
      fontFamily: 'packages/pixel_art_ui/Pixel Art 10',
      fontSize: 20,
    );
    expect(PixelDeviceBox.blockScale(body, 3.5), 1);
    expect(PixelDeviceBox.blockScale(display, 2), 1);
    // 14 device pixels a font pixel at 3.5: set at 7, shown twice as large.
    expect(PixelDeviceBox.blockScale(display, 3.5), 2);
    // 200% display at 3: 24 device pixels a font pixel, set at 8, shown 3x.
    expect(PixelDeviceBox.blockScale(display.copyWith(fontSize: 96), 3), 3);
    // A smooth face is never blocked.
    expect(
      PixelDeviceBox.blockScale(
        const TextStyle(fontFamily: 'Roboto', fontSize: 96),
        3,
      ),
      1,
    );
  });

  test('PixelSteps lands on whole steps', () {
    const steps = PixelSteps(4);
    final seen = {for (var i = 0; i <= 100; i++) steps.transform(i / 100)};
    expect(seen, {0.0, 0.25, 0.5, 0.75, 1.0});
  });
}
