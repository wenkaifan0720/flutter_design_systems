/// The palette swatch: edged on every ground by day and by night, an icon's
/// size where it stands, quiet to a screen reader beside its name.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Widget _app(
  Widget child,
  Brightness brightness, {
  String palette = 'baseline',
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  home: ExpressiveHost(
    theme: testTheme(palette, brightness),
    brightness: brightness,
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

void main() {
  for (final palette in testPalettes) {
    for (final brightness in Brightness.values) {
      test('${palette.label} by ${brightness.name}: the edge stands 3:1 '
          'from every ground a choice sits on', () {
        final colors = testTheme(palette.id, brightness).colors;
        final grounds = <String, Color>{
          'surface': colors.surface,
          'surfaceContainerLowest': colors.surfaceContainerLowest,
          'surfaceContainerLow': colors.surfaceContainerLow,
          'surfaceContainer': colors.surfaceContainer,
          'surfaceContainerHigh': colors.surfaceContainerHigh,
          'surfaceContainerHighest': colors.surfaceContainerHighest,
        };
        for (final MapEntry(:key, :value) in grounds.entries) {
          expect(
            _contrast(colors.outline, value),
            greaterThanOrEqualTo(3),
            reason: 'outline on $key',
          );
        }
      });
    }
  }

  testWidgets('it paints the palette as the theme shows it, edged in outline', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final palette = testPalettes[2];
      await tester.pumpWidget(
        _app(ExpressivePaletteSwatch(palette), brightness),
      );
      // The host moves across a change of brightness on the theme's motion.
      await tester.pumpAndSettle();
      final outline = ExpressiveThemeData.baseline(brightness).colors.outline;
      final first = palette.swatchesFor(brightness).first;
      expect(
        find.descendant(
          of: find.byType(ExpressivePaletteSwatch),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..arc(color: palette.swatchesFor(brightness)[1])
          ..circle(color: first)
          ..circle(color: outline, style: PaintingStyle.stroke),
      );
    }
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    final palette = testPalettes.first;
    await tester.pumpWidget(
      _app(ExpressivePaletteSwatch(palette), Brightness.light),
    );
    expect(
      tester.getSize(find.byType(ExpressivePaletteSwatch)),
      const Size(24, 24),
    );
    await tester.pumpWidget(
      _app(
        IconTheme(
          data: const IconThemeData(size: 18),
          child: ExpressivePaletteSwatch(palette),
        ),
        Brightness.light,
      ),
    );
    expect(
      tester.getSize(find.byType(ExpressivePaletteSwatch)),
      const Size(18, 18),
    );
    await tester.pumpWidget(
      _app(ExpressivePaletteSwatch(palette, size: 32), Brightness.light),
    );
    expect(
      tester.getSize(find.byType(ExpressivePaletteSwatch)),
      const Size(32, 32),
    );
  });

  testWidgets('a screen reader hears the name beside it, not the swatch', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final palette = testPalettes.first;
    await tester.pumpWidget(
      _app(
        ExpressiveRadioGroup<String>(
          semanticLabel: 'Colour',
          value: palette.id,
          options: [
            for (final p in testPalettes)
              ExpressiveRadioOption(
                value: p.id,
                label: Text(p.label),
                leading: ExpressivePaletteSwatch(p),
              ),
          ],
          onChanged: (_) {},
        ),
        Brightness.dark,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Baseline')),
      isSemantics(
        label: 'Baseline',
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.pumpWidget(
      _app(
        ExpressivePaletteSwatch(palette, semanticLabel: 'Baseline'),
        Brightness.light,
      ),
    );
    expect(find.bySemanticsLabel('Baseline'), findsOneWidget);
    handle.dispose();
  });
}
