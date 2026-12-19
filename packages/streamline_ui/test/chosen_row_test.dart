// The chosen row stands apart from the rows round it by day and by night,
// as the sidebar's current place does.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

double _lum(int r, int g, int b) {
  double ch(int v) {
    final c = v / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

void main() {
  for (final night in [false, true]) {
    testWidgets('chosen row apart ${night ? 'night' : 'day'}', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        StreamlineApp(
          theme: night
              ? StreamlineThemeData.night()
              : StreamlineThemeData.day(),
          home: Center(
            child: SizedBox(
              width: 300,
              child: RepaintBoundary(
                key: key,
                // On the page's enamel, as a list stands.
                child: Builder(
                  builder: (context) => ColoredBox(
                    color: StreamlineTheme.of(context).colors.enamel,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StreamlineListTile(
                          title: const Text('A'),
                          onTap: () {},
                        ),
                        StreamlineListTile(
                          title: const Text('B'),
                          selected: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const scale = 2.0;
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final origin = tester.getTopLeft(find.byKey(key));
      final (bytes, width) = (await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: scale);
        final data = await image.toByteData();
        final w = image.width;
        image.dispose();
        return (data!, w);
      }))!;
      double at(Offset p) {
        final x = ((p.dx - origin.dx) * scale).round();
        final y = ((p.dy - origin.dy) * scale).round();
        final i = (y * width + x) * 4;
        return _lum(
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      // Each row's face, clear of its words: near its end, at its middle.
      Offset face(String title) {
        final row = tester.getRect(
          find.ancestor(
            of: find.text(title),
            matching: find.byType(StreamlineListTile),
          ),
        );
        return Offset(row.right - 30, row.center.dy);
      }

      final plain = at(face('A'));
      final chosen = at(face('B'));
      final ratio =
          (math.max(plain, chosen) + 0.05) / (math.min(plain, chosen) + 0.05);
      expect(ratio, greaterThanOrEqualTo(1.3));
    });
  }
}
