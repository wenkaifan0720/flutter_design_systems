// A tag's tone carries its meaning in every palette, by day and by night:
// the four plates (neutral, accent, danger, success) stand at least 10 apart
// in HCT, and success stands at least 30 degrees of hue from the accent, on
// its plate and in its words, so a green palette's accent never reads as
// done. In jade 0.7.0's accent and success were one green.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

double _hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

Future<Map<GlossTagTone, GlossFace>> _faces(
  WidgetTester tester,
  GlossThemeData data,
) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: GlossTheme(
        data: data,
        child: Column(
          children: [
            for (final tone in GlossTagTone.values)
              GlossTag(tone.name, tone: tone),
          ],
        ),
      ),
    ),
  );
  return {
    for (final tone in GlossTagTone.values)
      tone: tester
          .widget<GlossSurface>(
            find
                .descendant(
                  of: find.widgetWithText(GlossTag, tone.name),
                  matching: find.byType(GlossSurface),
                )
                .first,
          )
          .face,
  };
}

void main() {
  for (final palette in GlossThemeData.palettes) {
    for (final brightness in Brightness.values) {
      final when = brightness == Brightness.light ? 'by day' : 'by night';
      testWidgets("${palette.label} $when: a tag's four tones stand apart", (
        tester,
      ) async {
        final faces = await _faces(
          tester,
          GlossThemeData.preset(palette.id, brightness),
        );
        final tones = GlossTagTone.values;
        final close = <String>[];
        for (var i = 0; i < tones.length; i++) {
          for (var j = i + 1; j < tones.length; j++) {
            final d = DesignToneCheck.distance(
              faces[tones[i]]!.middle,
              faces[tones[j]]!.middle,
            );
            if (d < 10) {
              close.add(
                '${tones[i].name} and ${tones[j].name} ${d.toStringAsFixed(1)}',
              );
            }
          }
        }
        expect(close, isEmpty);
      });

      testWidgets('${palette.label} $when: success is a hue of its own, '
          'apart from the accent', (tester) async {
        final faces = await _faces(
          tester,
          GlossThemeData.preset(palette.id, brightness),
        );
        final accent = faces[GlossTagTone.accent]!;
        final success = faces[GlossTagTone.success]!;
        expect(
          _hueApart(accent.middle, success.middle),
          greaterThanOrEqualTo(30),
          reason: 'plates',
        );
        expect(
          _hueApart(accent.foreground, success.foreground),
          greaterThanOrEqualTo(30),
          reason: 'words',
        );
      });
    }
  }
}
