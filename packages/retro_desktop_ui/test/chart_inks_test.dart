// The data inks: a palette's own are drawn as given (Retro Desktop's six keep the inks 1.0 drew them in); colours
// that give none derive five hues at one tone, so each reads as well as the next.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

const _one = <String, List<int>>{
  'classic dark': [0xFF8781E4, 0xFFE481CA, 0xFFE4AF81, 0xFFA2E481, 0xFF81E4D6],
  'classic light': [0xFF1E148F, 0xFF8F146D, 0xFF8F4F14, 0xFF2F8201, 0xFF007F72],
  'lagoon dark': [0xFF81DAE4, 0xFF9F81E4, 0xFFE481B2, 0xFFE4C681, 0xFF8BE481],
  'lagoon light': [0xFF0C7D8C, 0xFF3B148F, 0xFF8F1450, 0xFF8F6C14, 0xFF0D8405],
  'berry dark': [0xFFE481A9, 0xFFE4D081, 0xFF81E481, 0xFF81D1E4, 0xFFA881E4],
  'berry light': [0xFF8F1448, 0xFF876C0A, 0xFF008205, 0xFF14798F, 0xFF43148F],
  'marmalade dark': [
    0xFFE4B181,
    0xFFA0E481,
    0xFF81E4D9,
    0xFF8981E4,
    0xFFE481C8,
  ],
  'marmalade light': [
    0xFF8F3F14,
    0xFF3D7D00,
    0xFF007E61,
    0xFF141B8F,
    0xFF8F147D,
  ],
  'slate dark': [0xFF81AEE4, 0xFFCB81E4, 0xFFE48186, 0xFFD5E481, 0xFF81E4A4],
  'slate light': [0xFF144C8F, 0xFF6F148F, 0xFF8F141B, 0xFF687800, 0xFF008336],
  'lime dark': [0xFFBAE481, 0xFF81E4BF, 0xFF8192E4, 0xFFE481E2, 0xFFE49781],
  'lime light': [0xFF487E00, 0xFF00815B, 0xFF14258F, 0xFF8F1486, 0xFF8F3514],
};

void main() {
  test("the six palettes keep 1.0's data inks", () {
    for (final id in paletteIds) {
      for (final b in Brightness.values) {
        expect(
          [for (final c in paletteTheme(id, b).colors.chartTones) c.toARGB32()],
          _one['$id ${b.name}'],
          reason: '$id by ${b.name}',
        );
      }
    }
  });

  test('inks given are drawn as given', () {
    const inks = [Color(0xFF112233), Color(0xFF445566)];
    final c = RetroDesktopThemeData.classic().colors.copyWith(chartTones: inks);
    expect(c.chartTones, inks);
  });

  test("an app's own colours derive five hues at one tone", () {
    for (final b in Brightness.values) {
      final c = RetroDesktopColors.from(
        primary: const Color(0xFF00796B),
        brightness: b,
      );
      final tones = [
        for (final ink in c.chartTones) RawHct.fromColor(ink).tone,
      ];
      expect(tones, hasLength(5));
      for (final t in tones) {
        expect(t, closeTo(tones.first, 1));
      }
      expect(
        c.chartTones,
        isNot(RetroDesktopThemeData.classic(b).colors.chartTones),
      );
    }
  });
}
