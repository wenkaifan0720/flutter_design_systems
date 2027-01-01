// A count badge's figure is large enough to read and stands in the middle
// of its disc.
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

Future<void> _fonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final bare = family.startsWith('packages/')
        ? family.split('/').skip(2).join('/')
        : family;
    for (final name in {family, bare, 'packages/sketch_ui/$bare'}) {
      final loader = FontLoader(name);
      for (final font
          in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

/// The box round the pixels [keep] picks, in logical pixels at [scale].
Rect? _ink(
  ByteData bytes,
  int width,
  int height,
  double scale,
  bool Function(int r, int g, int b) keep,
) {
  int? left, top, right, bottom;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      if (!keep(
        bytes.getUint8(i),
        bytes.getUint8(i + 1),
        bytes.getUint8(i + 2),
      )) {
        continue;
      }
      left = left == null || x < left ? x : left;
      right = right == null || x > right ? x : right;
      top = top == null || y < top ? y : top;
      bottom = bottom == null || y > bottom ? y : bottom;
    }
  }
  if (left == null) return null;
  return Rect.fromLTRB(
    left / scale,
    top! / scale,
    (right! + 1) / scale,
    (bottom! + 1) / scale,
  );
}

void main() {
  setUpAll(_fonts);

  testWidgets('the figure reads and stands in the middle of the disc', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      SketchApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: SketchBadge(count: 2),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const scale = 4.0;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final (bytes, w, h) = (await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: scale);
      final data = await image.toByteData();
      final size = (image.width, image.height);
      image.dispose();
      return (data!, size.$1, size.$2);
    }))!;
    // The disc: strongly red; the figure: light on it.
    final disc = _ink(
      bytes,
      w,
      h,
      scale,
      (r, g, b) => r > 150 && g < 90 && b < 90,
    )!;
    final figure = _ink(
      bytes,
      w,
      h,
      scale,
      (r, g, b) => r > 200 && g > 200 && b > 200 && (r + g + b) > 660,
    )!;
    expect(figure.height, greaterThanOrEqualTo(8));
    expect(figure.center.dy, closeTo(disc.center.dy, 1));
    expect(figure.center.dx, closeTo(disc.center.dx, 1));
  });

  testWidgets('one figure stands in a round disc in large text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      await tester.pumpWidget(
        SketchApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: const Center(child: SketchBadge(count: 2)),
          ),
        ),
      );
      final disc = tester.getSize(find.byType(SketchBadge));
      expect(disc.width, closeTo(disc.height, .5), reason: '$scale: $disc');
    }
  });

  testWidgets('a long count keeps its figures in the disc', (tester) async {
    await tester.pumpWidget(
      const SketchApp(home: Center(child: SketchBadge(count: 120))),
    );
    final disc = tester.getRect(find.byType(SketchBadge));
    final words = tester.getRect(find.text('99+'));
    expect(words.left, greaterThan(disc.left));
    expect(words.right, lessThan(disc.right));
  });
}
