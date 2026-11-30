import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

Rect _plate(WidgetTester tester, String name) {
  Rect? rect;
  tester.element(find.text(name)).visitAncestorElements((e) {
    final w = e.widget;
    if (w is CustomPaint && w.painter is LacquerPlatePainter) {
      final box = e.renderObject! as RenderBox;
      rect = box.localToGlobal(Offset.zero) & box.size;
      return false;
    }
    return true;
  });
  return rect!;
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('a leaf row is a branch row at every depth (text x$scale)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final controller = LacquerTreeController<String>(
        roots: const ['src', 'docs'],
        childrenOf: (x) =>
            const {
              'src': ['lib', 'test'],
              'lib': ['main.dart'],
            }[x] ??
            const [],
        expanded: const ['src', 'lib'],
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        LacquerApp(
          home: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: 320 * scale,
              child: LacquerTree<String>(
                controller: controller,
                labelOf: (x) => x,
                semanticLabel: 'files',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rows = {
        for (final n in ['src', 'lib', 'main.dart', 'test', 'docs'])
          n: _plate(tester, n),
      };
      for (final r in rows.values) {
        expect(r.height, rows['src']!.height);
      }
      expect(rows['lib']!.left, greaterThan(rows['src']!.left));
      expect(rows['main.dart']!.left, greaterThan(rows['lib']!.left));
      expect(rows['docs']!.left, rows['src']!.left);
      for (final n in rows.keys) {
        final words = tester.getRect(find.text(n));
        expect(words.top, greaterThanOrEqualTo(rows[n]!.top));
        expect(words.bottom, lessThanOrEqualTo(rows[n]!.bottom));
      }
    });
  }
}
