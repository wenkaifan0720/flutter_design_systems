// ApplianceColors.from draws a brand's signal as given: the key is the
// colour itself, its legend the print or white, whichever reads better on
// it; its words, its focus and its trace on a display are its hue at
// Appliance's own tones; a lamp in its hue turns apart. A cream finish
// leaves the night plastic a warm graphite at its own tones. A toast's
// action is the signal's words by day and its light by night.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

double _tone(Color c) => RawHct.fromColor(c).tone;

double _hue(Color c) => HSLColor.fromColor(c).hue;

double _apart(double a, double b) => ((a - b + 540) % 360 - 180).abs();

void main() {
  setUpAll(applianceLoadFonts);

  const brands = [
    Color(0xFF1F3A68), // navy
    Color(0xFF2E7D32), // green
    Color(0xFFC9A227), // gold
    Color(0xFF16807A), // teal
    Color(0xFFE91E63), // pink
    Color(0xFF1F7A5C), // the README's green
  ];

  for (final b in Brightness.values) {
    final own = b == Brightness.dark
        ? ApplianceColors.dark
        : ApplianceColors.light;
    for (final brand in brands) {
      final c = ApplianceColors.from(brightness: b, signal: brand);
      final name = '${b.name}, #${brand.toARGB32().toRadixString(16)}';

      test(
        '$name: the key is the colour as given, its legend the better of two',
        () {
          expect(c.signal, brand);
          expect(
            c.onSignal,
            RawPalette.mostReadable(
              [ApplianceColors.light.onSignal, const Color(0xFFFFFFFF)],
              on: [brand],
            ),
          );
        },
      );

      test("$name: its words, focus and trace at Appliance's own tones", () {
        for (final (role, mine, theirs) in [
          ('words', c.signalText, own.signalText),
          ('focus', c.focus, own.focus),
          ('trace', c.displaySignal, own.displaySignal),
        ]) {
          expect(_tone(mine), closeTo(_tone(theirs), 1), reason: role);
        }
      });

      test('$name: the lamps stand apart from the signal', () {
        for (final lamp in [c.danger, c.ready]) {
          expect(_apart(_hue(lamp), _hue(brand)), greaterThanOrEqualTo(25));
        }
      });
    }

    test("${b.name}: a cream finish keeps the plastic's tones", () {
      final c = ApplianceColors.from(
        brightness: b,
        finish: const Color(0xFFF5E6C8),
      );
      for (final (part, mine, theirs) in [
        ('housing', c.housingBottom, own.housingBottom),
        ('faceplate', c.surface, own.surface),
        ('key', c.keyTop, own.keyTop),
      ]) {
        expect(_tone(mine), closeTo(_tone(theirs), 1), reason: part);
        // A dark tone holds little chroma: a warm graphite, not brown.
        final hct = RawHct.fromColor(mine);
        if (hct.tone <= 40) expect(hct.chroma, lessThanOrEqualTo(6.5));
      }
    });
  }

  testWidgets(
    "a toast's action is the signal's words by day, its light by night",
    (tester) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(b),
            builder: (context, app) =>
                ApplianceHost(brightness: b, child: app!),
            home: Builder(
              builder: (context) => Center(
                child: ApplianceButton(
                  onPressed: () => showApplianceToast(
                    context,
                    'Kettle moved',
                    actionLabel: 'Undo',
                    onAction: () {},
                  ),
                  child: const Text('Move'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Move'));
        await tester.pump(const Duration(milliseconds: 600));
        final c = b == Brightness.dark
            ? ApplianceColors.dark
            : ApplianceColors.light;
        final words =
            tester.widget<Text>(find.text('UNDO')).style?.color ??
            DefaultTextStyle.of(tester.element(find.text('UNDO'))).style.color!;
        expect(
          words,
          b == Brightness.dark ? c.signalTop : c.signalText,
          reason: b.name,
        );
        await tester.pumpAndSettle(const Duration(seconds: 10));
      }
    },
  );
}
