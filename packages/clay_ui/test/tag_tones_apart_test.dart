// A tag's four tones stand apart in every palette, by day and by night, so
// colour tells a status as well as its word. The law: the fills of any two
// of neutral, accent, success and danger stand at least ΔE00 15 apart
// (CIEDE2000, ciede2000.dart). In Mint by day "Done" (success) and "To read"
// (neutral) were 8.1 apart and an adopter could not tell them apart, with
// "Reading" (accent) 6.5 from "Done"; 15 is nearly twice that, well inside
// the range where two colours read as two colours rather than two shades of
// one, with room for a small pill and the well's inner shade.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ciede2000.dart';

const _threshold = 15.0;

Future<Map<ClayTagTone, Color>> _fills(
  WidgetTester tester,
  ClayThemeData theme,
) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ClayTheme(
        data: theme,
        child: Column(
          children: [
            for (final tone in ClayTagTone.values)
              ClayTag(tone.name, tone: tone),
          ],
        ),
      ),
    ),
  );
  return {
    for (final tone in ClayTagTone.values)
      tone: tester
          .widget<ClaySurface>(
            find
                .descendant(
                  of: find.widgetWithText(ClayTag, tone.name),
                  matching: find.byType(ClaySurface),
                )
                .first,
          )
          .face
          .color,
  };
}

List<String> _close(Map<ClayTagTone, Color> fills) {
  final close = <String>[];
  final tones = fills.keys.toList();
  for (var i = 0; i < tones.length; i++) {
    for (var j = i + 1; j < tones.length; j++) {
      final d = deltaE2000(fills[tones[i]]!, fills[tones[j]]!);
      if (d < _threshold) {
        close.add('${tones[i].name}~${tones[j].name} ${d.toStringAsFixed(1)}');
      }
    }
  }
  return close;
}

void main() {
  for (final palette in ClayThemeData.palettes) {
    for (final brightness in Brightness.values) {
      testWidgets("${palette.label} ${brightness.name}: a tag's tones stand "
          'ΔE00 $_threshold apart', (tester) async {
        final fills = await _fills(
          tester,
          ClayThemeData.fromPalette(palette, brightness),
        );
        expect(_close(fills), isEmpty);
      });
    }
  }

  testWidgets("a tag's words read 4.5:1 on its fill in every palette", (
    tester,
  ) async {
    for (final palette in ClayThemeData.palettes) {
      for (final brightness in Brightness.values) {
        final fills = await _fills(
          tester,
          ClayThemeData.fromPalette(palette, brightness),
        );
        for (final tone in ClayTagTone.values) {
          final words = tester.widget<Text>(find.text(tone.name)).style!.color!;
          expect(
            RawPalette.contrastRatio(words, fills[tone]!),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.id} ${brightness.name} ${tone.name}',
          );
        }
      }
    }
  });
}
