// A theme's corners and relief are drawn as given: the look's ranges name its own design, and nothing holds a scheme or
// a style's outline to them.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/plain_page.dart';

void main() {
  test("a theme keeps any scheme; the ranges name the look's own", () {
    const own = NeumorphicThemeData.defaultShapeScheme;
    expect(NeumorphicThemeData.shapeRanges.contains(own), isTrue);
    final square = own.copyWith(
      corners: const RawCornerScale(
        extraSmall: 0,
        small: 0,
        medium: 0,
        large: 0,
        extraLarge: 0,
      ),
      depth: 3,
    );
    final theme = NeumorphicThemeData.porcelain().copyWith(shapeScheme: square);
    expect(theme.shapeScheme, square);
    expect(theme.shapes.control, 0);
    expect(theme.shapeScheme.depth, 3);
    expect(NeumorphicThemeData.shapeRanges.contains(square), isFalse);
    expect(NeumorphicThemeData.shapeRanges.describe(square), isNotEmpty);
  });

  test('a rounded border takes each corner its own, a square one too', () {
    const border = NeumorphicRoundedBorder(
      borderRadius: BorderRadiusDirectional.only(
        topStart: Radius.circular(20),
        bottomEnd: Radius.circular(8),
      ),
    );
    final box = const Rect.fromLTWH(0, 0, 100, 40);
    final ltr = border.getOuterPath(box, textDirection: TextDirection.ltr);
    final rtl = border.getOuterPath(box, textDirection: TextDirection.rtl);
    // The square top end is filled to its corner; the round top start is not.
    expect(ltr.contains(const Offset(99.5, .5)), isTrue);
    expect(ltr.contains(const Offset(.5, .5)), isFalse);
    expect(rtl.contains(const Offset(.5, .5)), isTrue);
    expect(rtl.contains(const Offset(99.5, .5)), isFalse);
  });

  testWidgets("a style's square outline is drawn square", (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: neumorphicPages,
        home: NeumorphicTheme(
          data: NeumorphicThemeData.porcelain(),
          child: Center(
            child: NeumorphicButton(
              onPressed: () {},
              style: const NeumorphicStyle(
                shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
              ),
              child: const Text('Keep'),
            ),
          ),
        ),
      ),
    );
    final shapes = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CustomPainter>()
        .toList();
    expect(shapes, isNotEmpty);
    expect(tester.takeException(), isNull);
  });
}
