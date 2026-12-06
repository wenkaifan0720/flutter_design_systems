// CyberdeckPaletteSwatch: a palette as a settings choice shows it. It is
// 40 by 16, shows the palette's inks in order and says nothing.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

Widget _host(
  Widget child, {
  RawNamedPalette? palette,
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CyberdeckHost(
    theme: palette == null
        ? null
        : cyberdeckPreset(palette.id, Brightness.light),
    darkTheme: palette == null
        ? null
        : cyberdeckPreset(palette.id, Brightness.dark),
    brightness: brightness,
    child: Center(child: SizedBox(width: 420, child: child)),
  ),
);

List<Color> _inks(WidgetTester t, Finder swatch) => [
  for (final box in t.widgetList<ColoredBox>(
    find.descendant(of: swatch, matching: find.byType(ColoredBox)),
  ))
    box.color,
];

void main() {
  testWidgets('40 by 16, silent: the row is heard by its name alone', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final palette = cyberdeckPalettes.first;
    await t.pumpWidget(
      _host(
        CyberdeckRadioGroup<RawNamedPalette>(
          options: [palette],
          groupValue: palette,
          labelOf: (p) => p.label,
          secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p),
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(CyberdeckPaletteSwatch)), const Size(40, 16));
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("brightness picks the palette's face", (t) async {
    final palette = cyberdeckPalettes[1];
    await t.pumpWidget(
      _host(
        CyberdeckPaletteSwatch(palette: palette, brightness: Brightness.light),
      ),
    );
    final swatch = find.byType(CyberdeckPaletteSwatch);
    expect(_inks(t, swatch).first, palette.swatchesFor(Brightness.light).first);
  });
}
