import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() {
  test('all six palettes build night and day with valid contrast', () {
    expect(CyberdeckThemeData.palettes.length, 6);
    for (final p in CyberdeckThemeData.palettes) {
      for (final b in Brightness.values) {
        final theme = CyberdeckThemeData.preset(p.id, b);
        final c = theme.colors;
        expect(cyberdeckContrast(c.ink, c.ground), greaterThanOrEqualTo(4.5));
        expect(cyberdeckContrast(c.ink, c.surface), greaterThanOrEqualTo(4.5));
        expect(cyberdeckContrast(c.onFill, c.fill), greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('shapeLimits opens perCorner bevel cuts and clamps full', () {
    expect(
      CyberdeckThemeData.shapeLimits.cornerFreedom,
      RawCornerFreedom.perCorner,
    );
    final clamped = CyberdeckThemeData.shapeLimits.clampCorners(
      const RawCorners.all(RawCorner.full),
      base: const RawCorners.all(RawCorner.medium),
    );
    expect(clamped.topStart, RawCorner.extraLarge);
  });

  test('inventory covers 88 present rows and 1 deliberately absent FAB', () {
    expect(() => cyberdeckInventory.verify(), returnsNormally);
    expect(cyberdeckInventory.entries.where((e) => e.isPresent).length, 88);
    expect(cyberdeckInventory.entries.where((e) => !e.isPresent).length, 1);
  });

  testWidgets('CyberdeckHost renders screen, button, and locale date picker', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: (context, child) => CyberdeckHost(child: child!),
        home: CyberdeckScreen(
          topBar: const CyberdeckAppBar(title: 'Deck'),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CyberdeckDatePicker(
                labelText: 'Started',
                value: DateTime(2026, 11, 23),
                firstDate: DateTime(2025),
                lastDate: DateTime(2027),
                onChanged: (_) {},
              ),
              const SizedBox(height: CyberdeckSpacing.medium),
              CyberdeckButton.primary(
                onPressed: () => tapped++,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nov 23, 2026'), findsOneWidget);
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });
}
