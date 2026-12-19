// While files are over ExpressiveFileUpload its "Add files" key keeps a
// container that stands out from the drag's fill (3:1 or more), in light and
// dark: the tonal key's own container all but vanished into it.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

double _luminance(int r, int g, int b) {
  double lin(int c) {
    final s = c / 255;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the key stands out from the drag (${brightness.name})', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 400);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: expressivePages,
          home: ExpressiveHost(
            theme: ExpressiveThemeData.baseline(Brightness.light),
            darkTheme: ExpressiveThemeData.baseline(Brightness.dark),
            brightness: brightness,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 360,
                child: RepaintBoundary(
                  key: key,
                  child: ExpressiveFileUpload(
                    labelText: 'Attachments',
                    onBrowse: () {},
                    browseLabel: const Text('Add files'),
                    dragging: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final origin = tester.getTopLeft(find.byKey(key));
      final button = tester.getRect(find.byType(ExpressiveFilledButton));
      final bytes = await tester.runAsync(() async {
        final image = await box.toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!;
      });
      (int, int, int) at(Offset p) {
        final x = (p.dx - origin.dx).round();
        final y = (p.dy - origin.dy).round();
        final i = (y * box.size.width.round() + x) * 4;
        return (
          bytes!.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      // The key's container just inside its start, clear of its glyph, and
      // the well's fill just outside it.
      final (kr, kg, kb) = at(button.centerLeft + const Offset(6, 0));
      final (wr, wg, wb) = at(button.centerLeft - const Offset(12, 0));
      final a = _luminance(kr, kg, kb), b = _luminance(wr, wg, wb);
      final ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
      expect(
        ratio,
        greaterThanOrEqualTo(3),
        reason: 'key ${(kr, kg, kb)} on well ${(wr, wg, wb)}',
      );
    });
  }
}
