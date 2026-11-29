// An icon tile with no tint of its own is moulded in its palette's own
// pastel: lilac in Clay's own and in Lavender, and mint, sky, butter and
// peach in theirs, so a list's tiles and the sidebar's brand mark follow the
// palette the reader chose. They had stayed lilac in every palette, beside a
// blue or a green key. A tint given is kept in every palette.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _own = {
  'clay': ClayTint.lilac,
  'mint': ClayTint.mint,
  'sky': ClayTint.sky,
  'butter': ClayTint.butter,
  'peach': ClayTint.peach,
  'lavender': ClayTint.lilac,
};

Future<Color> _fill(
  WidgetTester tester,
  ClayThemeData theme,
  Widget tile,
) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ClayTheme(
        data: theme,
        child: Center(child: tile),
      ),
    ),
  );
  return tester
      .widget<ClaySurface>(
        find
            .descendant(
              of: find.byType(ClayIconTile),
              matching: find.byType(ClaySurface),
            )
            .first,
      )
      .face
      .color;
}

void main() {
  test('a tile given no tint reads lilac, as in 0.6.4', () {
    expect(const ClayIconTile(child: SizedBox()).tint, ClayTint.lilac);
    expect(
      const ClayIconTile(tint: ClayTint.rose, child: SizedBox()).tint,
      ClayTint.rose,
    );
  });

  for (final palette in ClayThemeData.palettes) {
    for (final brightness in Brightness.values) {
      testWidgets("${palette.label} ${brightness.name}: a tile takes the "
          "palette's own pastel", (tester) async {
        final theme = ClayThemeData.fromPalette(palette, brightness);
        expect(
          await _fill(tester, theme, const ClayIconTile(child: SizedBox())),
          theme.colors.tint(_own[palette.id]!),
        );
        expect(
          await _fill(
            tester,
            theme,
            const ClayIconTile(tint: ClayTint.rose, child: SizedBox()),
          ),
          theme.colors.tint(ClayTint.rose),
        );
      });
    }
  }

  testWidgets("a brand's own key gives its tiles the nearest pastel", (
    tester,
  ) async {
    for (final (accent, tint) in const [
      (Color(0xFF4F7BF7), ClayTint.sky),
      (Color(0xFF2EAD6B), ClayTint.mint),
      (Color(0xFF8E5CF7), ClayTint.lilac),
      (Color(0xFFE8B21E), ClayTint.butter),
    ]) {
      for (final brightness in Brightness.values) {
        final theme = ClayThemeData.from(
          accent: accent,
          brightness: brightness,
        );
        expect(
          await _fill(tester, theme, const ClayIconTile(child: SizedBox())),
          theme.colors.tint(tint),
          reason: '$accent ${brightness.name}',
        );
      }
    }
  });
}
