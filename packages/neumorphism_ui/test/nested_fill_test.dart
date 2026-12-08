// A fill nested in a part's well keeps the well's curve: each corner the outer one less the inset, never below 0
// (NeumorphicShapes.nested), under the look's corners and under an app's smaller ones.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';
import 'support/plain_page.dart';

NeumorphicThemeData _withCap(double small) {
  final scheme = NeumorphicThemeData.defaultShapeScheme;
  return NeumorphicThemeData.light().copyWith(
    shapeScheme: scheme.copyWith(
      corners: scheme.corners.copyWith(small: small),
    ),
  );
}

void main() {
  setUpAll(loadNeumorphicFonts);

  test('nested: the outer corner less the inset, never below 0', () {
    double radius(OutlinedBorder b) => (b as NeumorphicRoundedBorder).radius;
    expect(
      radius(
        NeumorphicShapes.nested(const NeumorphicRoundedBorder(radius: 12), 4),
      ),
      8,
    );
    expect(
      radius(
        NeumorphicShapes.nested(const NeumorphicRoundedBorder(radius: 2), 3),
      ),
      0,
    );
  });

  for (final small in [10.0, 2.0]) {
    testWidgets('the colour preview nests in its well at a cap of $small', (
      tester,
    ) async {
      const shown = Color(0xFF3F51B5);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: neumorphicPages,
          home: NeumorphicTheme(
            data: _withCap(small),
            child: const SingleChildScrollView(
              child: NeumorphicColorPicker(initialColor: shown),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The preview: the fill of the shown colour set 3 px into its own well.
      final (well, fill) = find
          .byType(DecoratedBox)
          .evaluate()
          .map((e) {
            final d = (e.widget as DecoratedBox).decoration;
            if (d is! ShapeDecoration || d.color != shown) return null;
            NeumorphicSurface? holder;
            e.visitAncestorElements((a) {
              if (a.widget is NeumorphicSurface) {
                holder = a.widget as NeumorphicSurface;
                return false;
              }
              return true;
            });
            return holder?.padding == const EdgeInsets.all(3)
                ? (holder!, d)
                : null;
          })
          .nonNulls
          .single;
      final outer = (well.shape! as NeumorphicRoundedBorder).radius;
      final inner = (fill.shape as NeumorphicRoundedBorder).radius;
      expect(outer, small);
      expect(inner, small - 3 < 0 ? 0 : small - 3);
    });
  }
}
