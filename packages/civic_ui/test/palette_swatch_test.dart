// A palette's swatch: a disc of its colour, by day or by night, ringed in
// the field edge's colour on any ground; the size of an icon where it
// stands; silent unless given a label.
import 'package:civic_ui/civic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => CivicHost(brightness: brightness, child: app!),
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _disc() => find
    .descendant(
      of: find.byType(CivicPaletteSwatch),
      matching: find.byType(CustomPaint),
    )
    .first;

void main() {
  final plum = civicPalettes.firstWhere((p) => p.id == 'plum');

  testWidgets('its colour is the disc, ringed in the field edge', (
    tester,
  ) async {
    await _show(tester, CivicPaletteSwatch(plum));
    final t = tester.element(find.byType(CivicPaletteSwatch)).civicTheme;
    expect(
      _disc(),
      paints
        ..arc(color: plum.swatchesFor(t.brightness).first)
        ..circle(color: t.border, style: PaintingStyle.stroke),
    );
  });

  testWidgets('a palette by night shows its night colour by day too', (
    tester,
  ) async {
    await _show(tester, CivicPaletteSwatch(plum, brightness: Brightness.dark));
    expect(_disc(), paints..arc(color: plum.darkSwatches.first));
  });

  testWidgets("an app's palette of several colours shares the disc", (
    tester,
  ) async {
    const two = RawNamedPalette(
      id: 'two',
      label: 'Two',
      swatches: [Color(0xFF112233), Color(0xFF445566)],
      darkSwatches: [Color(0xFF8899AA), Color(0xFFBBCCDD)],
    );
    await _show(tester, const CivicPaletteSwatch(two));
    expect(
      _disc(),
      paints
        ..arc(color: const Color(0xFF112233))
        ..arc(color: const Color(0xFF445566)),
    );
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    await _show(tester, CivicPaletteSwatch(plum));
    final glyph =
        IconTheme.of(tester.element(find.byType(CivicPaletteSwatch))).size ??
        24;
    expect(tester.getSize(find.byType(CivicPaletteSwatch)), Size.square(glyph));
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(size: 18),
        child: CivicPaletteSwatch(plum),
      ),
    );
    expect(tester.getSize(find.byType(CivicPaletteSwatch)), const Size(18, 18));
    await _show(tester, CivicPaletteSwatch(plum, size: 32));
    expect(tester.getSize(find.byType(CivicPaletteSwatch)), const Size(32, 32));
  });

  testWidgets('it is silent unless given a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CivicPaletteSwatch(plum),
          CivicPaletteSwatch(plum, semanticLabel: 'Plum colour'),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Plum colour')),
      isSemantics(label: 'Plum colour', isImage: true),
    );
    expect(
      tester.getSemantics(find.byType(CivicPaletteSwatch).first).label,
      isNot(contains('Plum')),
    );
    semantics.dispose();
  });
}
