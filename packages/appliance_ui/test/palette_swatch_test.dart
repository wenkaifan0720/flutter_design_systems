// A palette's swatch: its plastic as a chip, its signal as the lamp lit in
// it, by day or by night; the size of an icon where it stands; edged in the
// theme's parting line on any ground; silent unless given a label.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) =>
          ApplianceHost(brightness: brightness, child: app!),
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final mint = paletteNamed('mint').named;

  for (final brightness in Brightness.values) {
    testWidgets('its plastic is the chip and its signal the lamp, '
        'edged in the parting line, ${brightness.name}', (tester) async {
      await _show(tester, AppliancePaletteSwatch(mint), brightness: brightness);
      final colours = mint.swatchesFor(brightness);
      final c =
          (brightness == Brightness.dark
                  ? ApplianceThemeData.dark()
                  : ApplianceThemeData.light())
              .colors;
      expect(
        find
            .descendant(
              of: find.byType(AppliancePaletteSwatch),
              matching: find.byType(CustomPaint),
            )
            .first,
        paints
          // The shade it casts, its plastic, its highlight, its parting line.
          ..rrect()
          ..rrect(color: colours.last)
          ..line(color: c.highlight)
          ..rrect(color: c.seamShade, style: PaintingStyle.stroke),
      );
      expect(
        tester.widget<ApplianceLamp>(find.byType(ApplianceLamp)),
        isA<ApplianceLamp>()
            .having((l) => l.lit, 'lit', isTrue)
            .having((l) => l.color, 'color', colours.first),
      );
    });
  }

  testWidgets('a palette by night shows its night colours by day too', (
    tester,
  ) async {
    await _show(
      tester,
      AppliancePaletteSwatch(mint, brightness: Brightness.dark),
    );
    expect(
      find
          .descendant(
            of: find.byType(AppliancePaletteSwatch),
            matching: find.byType(CustomPaint),
          )
          .first,
      paints
        ..rrect()
        ..rrect(color: mint.darkSwatches.last),
    );
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    await _show(tester, AppliancePaletteSwatch(mint));
    // Appliance's glyph size, which its host sets.
    final glyph = IconTheme.of(
      tester.element(find.byType(AppliancePaletteSwatch)),
    ).size!;
    expect(
      tester.getSize(find.byType(AppliancePaletteSwatch)),
      Size.square(glyph),
    );
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(size: 18),
        child: AppliancePaletteSwatch(mint),
      ),
    );
    expect(
      tester.getSize(find.byType(AppliancePaletteSwatch)),
      const Size(18, 18),
    );
    await _show(tester, AppliancePaletteSwatch(mint, size: 32));
    expect(
      tester.getSize(find.byType(AppliancePaletteSwatch)),
      const Size(32, 32),
    );
  });

  testWidgets('it is silent unless given a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppliancePaletteSwatch(mint),
          AppliancePaletteSwatch(mint, semanticLabel: 'Mint finish'),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Mint finish'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mint finish')),
      isSemantics(label: 'Mint finish', isImage: true),
    );
    expect(
      tester.getSemantics(find.byType(AppliancePaletteSwatch).first).label,
      isNot(contains('Mint')),
    );
    semantics.dispose();
  });
}
