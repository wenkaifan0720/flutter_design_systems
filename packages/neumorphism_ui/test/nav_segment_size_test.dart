// A destination takes the theme's segmented style for its look but not its size: segments an app makes 52 high leave
// the phone's tab bar as it stands, with nothing overflowing; a destination's own style still sizes it.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

Widget _bar(NeumorphicStyle? own) => Align(
  alignment: Alignment.bottomCenter,
  child: NeumorphicNavigationBar(
    style: own,
    items: [
      for (final (word, glyph) in const [
        ('Home', NeumorphicGlyphs.house),
        ('Devices', NeumorphicGlyphs.lamp),
        ('Settings', NeumorphicGlyphs.settings),
      ])
        NeumorphicNavItem(
          label: Text(word),
          icon: Icon(glyph),
          onPressed: () {},
        ),
    ],
    selectedIndex: 0,
  ),
);

Future<double> _barHeight(
  WidgetTester tester,
  NeumorphicStyle? segments,
  NeumorphicStyle? own,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 600);
  addTearDown(tester.view.reset);
  final base = NeumorphicThemeData.porcelain();
  await tester.pumpWidget(
    NeumorphicApp(
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(segmentedButtonStyle: segments),
      home: _bar(own),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return tester.getSize(find.byType(NeumorphicNavigationBar)).height;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  const tall = NeumorphicStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
  );

  testWidgets("a segmented style's size leaves the tab bar as it stands", (
    tester,
  ) async {
    final own = await _barHeight(tester, null, null);
    final styled = await _barHeight(tester, tall, null);
    expect(styled, own);
  });

  testWidgets("a segmented style's size alone puts no face on resting tabs", (
    tester,
  ) async {
    await _barHeight(tester, null, null);
    final plain = tester.widgetList(find.byType(NeumorphicSurface)).length;
    await _barHeight(tester, tall, null);
    expect(tester.widgetList(find.byType(NeumorphicSurface)).length, plain);
  });
}
