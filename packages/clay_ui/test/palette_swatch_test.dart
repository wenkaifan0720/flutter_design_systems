// A palette's swatch: a ball of raised clay in the palette's accent, by day
// or by night; the size of an icon where it stands; silent unless given a
// label.
import 'package:clay_ui/clay_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart' as fixtures;

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => ClayHost(brightness: brightness, child: app!),
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

ClaySurfaceDecoration _face(WidgetTester tester) => tester
    .widget<ClaySurface>(
      find.descendant(
        of: find.byType(ClayPaletteSwatch),
        matching: find.byType(ClaySurface),
      ),
    )
    .decoration;

void main() {
  final peach = fixtures.peach.named;

  for (final brightness in Brightness.values) {
    testWidgets('by $brightness it is raised clay in the accent, round', (
      tester,
    ) async {
      await _show(tester, ClayPaletteSwatch(peach), brightness: brightness);
      final at = tester.element(find.byType(ClayPaletteSwatch));
      final colors = ClayTheme.of(at).colors;
      // The host's icons are 20 across.
      final side = IconTheme.of(at).size!;
      final face = _face(tester);
      final raised = ClaySurfaceDecoration.raised(
        colors,
        color: peach.swatchesFor(brightness).first,
        radius: side / 2,
      );
      expect(face.color, raised.color);
      expect(face.elevation, raised.elevation);
      expect(face.lightOpacity, raised.lightOpacity);
      expect(face.shadeOpacity, raised.shadeOpacity);
      expect(tester.getSize(find.byType(ClayPaletteSwatch)), Size.square(side));
      expect(face.radius, side / 2, reason: 'a ball: half its width');
    });
  }

  testWidgets('a palette by night shows its night accent by day too', (
    tester,
  ) async {
    await _show(tester, ClayPaletteSwatch(peach, brightness: Brightness.dark));
    expect(_face(tester).color, peach.darkSwatches.first);
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(size: 18),
        child: ClayPaletteSwatch(peach),
      ),
    );
    expect(tester.getSize(find.byType(ClayPaletteSwatch)), const Size(18, 18));
    expect(_face(tester).radius, 9);
    await _show(tester, ClayPaletteSwatch(peach, size: 32));
    expect(tester.getSize(find.byType(ClayPaletteSwatch)), const Size(32, 32));
  });

  testWidgets('it is silent unless given a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClayPaletteSwatch(peach),
          ClayPaletteSwatch(peach, semanticLabel: 'Peach colour'),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Peach colour')),
      isSemantics(label: 'Peach colour', isImage: true),
    );
    expect(
      tester.getSemantics(find.byType(ClayPaletteSwatch).first).label,
      isNot(contains('Peach')),
    );
    semantics.dispose();
  });
}
