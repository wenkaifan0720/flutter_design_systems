import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() {
  test("Cyberdeck's palette and an app's own read, night and day", () {
    const neon = RawNamedPalette(
      id: 'neon',
      label: 'Neon',
      swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
      darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)],
    );
    for (final p in [CyberdeckThemeData.defaultPalette, neon]) {
      for (final b in Brightness.values) {
        final c = CyberdeckThemeData.fromPalette(p, b).colors;
        expect(c.brightness, b);
        expect(
          RawPalette.contrastRatio(c.ink, c.ground),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          RawPalette.contrastRatio(c.ink, c.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          RawPalette.contrastRatio(c.onFill, c.fill),
          greaterThanOrEqualTo(4.5),
        );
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
