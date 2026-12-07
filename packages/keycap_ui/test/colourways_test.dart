// Keycap's colourways (its own and five moulded with KeycapThemeData.from): each is a ui_core named palette and the
// host takes its themes; a tone's ink stays apart from the
// others, and a note's from the accent's words, in every colourway, day and night.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'palette_fixtures.dart';

void main() {
  test("each colourway is a ui_core named palette with its keys' colours", () {
    expect([for (final p in testPalettes) p.id], testPresets);
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        final c = testTheme(p.id, b).colors;
        expect(p.swatchesFor(b), [
          c.accent.top,
          c.modifier.top,
          c.alpha.top,
        ], reason: '${p.id} $b');
      }
    }
  });

  testWidgets("the host takes a colourway's themes", (tester) async {
    late KeycapThemeData shown;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: KeycapHost(
          theme: testTheme('sage'),
          darkTheme: testTheme('sage', Brightness.dark),
          brightness: Brightness.dark,
          child: Builder(
            builder: (context) {
              shown = KeycapTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(shown.colors, testTheme('sage', Brightness.dark).colors);
  });

  test("a tone's ink stays apart from the others in every colourway, day and night", () {
    const DesignToneCheck(label: 'Keycap').check([
      for (final palette in testPalettes)
        for (final brightness in Brightness.values)
          DesignToneSet(
            palette: palette.label,
            brightness: brightness,
            tones: {
              for (final tone in KeycapTone.values)
                tone.name: tone.colorIn(
                  testTheme(palette.id, brightness).colors,
                ),
            },
          ),
    ]).verify();
  });

  // A note never reads as a link or a choice: its ink stays apart from the
  // accent's words, in the colourways and for a brand's key.
  test("a note's ink stays apart from the accent's words in every colourway and for a brand's key", () {
    const brands = [
      Color(0xFF2F59CF),
      Color(0xFF3B82F6),
      Color(0xFF0E7C86),
      Color(0xFF16807A),
      Color(0xFF6A4FC8),
      Color(0xFFC2477A),
    ];
    final sets = <DesignToneSet>[];
    void add(String name, Brightness brightness, KeycapColors c) {
      sets
        ..add(
          DesignToneSet(
            palette: name,
            brightness: brightness,
            tones: {'info': c.info, 'accent': c.accentText},
          ),
        )
        ..add(
          DesignToneSet(
            palette: name,
            brightness: brightness,
            tones: {
              for (final tone in KeycapTone.values) tone.name: tone.colorIn(c),
            },
          ),
        );
    }

    for (final brightness in Brightness.values) {
      for (final palette in testPalettes) {
        add(
          palette.label,
          brightness,
          testTheme(palette.id, brightness).colors,
        );
      }
      for (final accent in brands) {
        add(
          'from(${accent.toARGB32().toRadixString(16)})',
          brightness,
          KeycapColors.from(brightness: brightness, accent: accent),
        );
      }
    }
    const DesignToneCheck(label: 'Keycap').check(sets).verify();
  });
}
