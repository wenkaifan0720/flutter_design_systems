// What a part stands on (5.2.0): inside a frame the ornament steps down (a
// card takes the quiet frame, a button keeps its filet and leaves the corner
// hardware to the frame), and in dark mode the brass main key is inlaid
// flush.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.dark}) =>
    LacquerApp(
      brightness: brightness,
      debugShowCheckedModeBanner: false,
      home: Center(child: child),
    );

LacquerPlate _plate(WidgetTester tester, Finder button) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: button, matching: find.byType(CustomPaint)),
    )
    .map((p) => p.painter)
    .whereType<LacquerPlatePainter>()
    .first
    .plate;

void main() {
  setUpAll(lacquerLoadFonts);

  testWidgets('with no scope a part is on the page; a card says its parts '
      'are in a frame', (tester) async {
    final seen = <String, LacquerGround>{};
    Widget probe(String name) => Builder(
      builder: (context) {
        seen[name] = LacquerGroundScope.of(context);
        return const SizedBox.square(dimension: 8);
      },
    );
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            probe('page'),
            LacquerCard(child: probe('card')),
          ],
        ),
      ),
    );
    expect(seen['page'], LacquerGround.page);
    expect(seen['card'], LacquerGround.framed);
  });

  testWidgets('a button in a card keeps its filet and leaves the corner '
      'hardware to the frame; on the page it wears the whole trim', (
    tester,
  ) async {
    Widget key() =>
        LacquerButton(onPressed: () {}, child: const Text('Switch'));
    await tester.pumpWidget(_app(key()));
    await tester.pumpAndSettle();
    final theme = LacquerTheme.of(tester.element(find.byType(LacquerButton)));
    expect(_plate(tester, find.byType(LacquerButton)).trim, theme.trim);
    await tester.pumpWidget(_app(LacquerCard(child: key())));
    await tester.pumpAndSettle();
    final inside = _plate(tester, find.byType(LacquerButton)).trim!;
    expect(inside.filet, theme.trim.filet);
    expect(inside.equerres, isFalse);
    expect(inside.pins, isFalse);
    expect(inside.ticks, isFalse);
  });

  testWidgets('in dark mode the brass main key is inlaid flush inside the '
      "frames' hairline", (tester) async {
    await tester.pumpWidget(
      _app(LacquerButton.primary(onPressed: () {}, child: const Text('Stop'))),
    );
    await tester.pumpAndSettle();
    final c = LacquerTheme.of(tester.element(find.byType(LacquerButton)))
        .colors;
    final plate = _plate(tester, find.byType(LacquerButton));
    expect(plate.brass, 1);
    expect(plate.flush, isTrue);
    expect(plate.edge, c.metal);
  });
}
