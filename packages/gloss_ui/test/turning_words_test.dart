// A day can be read in every frame as it is chosen: its figure changes colour at the
// moment both colours read on what is drawn.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a day can be read as it is chosen, ${brightness.name}', (
      tester,
    ) async {
      var chosen = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        GlossApp(
          brightness: brightness,
          home: StatefulBuilder(
            builder: (context, setState) => GlossCalendar(
              firstDate: DateTime(2026),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              selectedDate: chosen,
              onDateChanged: (date) => setState(() => chosen = date),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = GlossTheme.of(tester.element(find.byType(GlossCalendar)))
          .colors
          .page;
      Color figure(String day) => tester
          .renderObject<RenderParagraph>(find.text(day))
          .text
          .style!
          .color!;
      Color drawn(String day) => Color.alphaBlend(
        tester
            .widget<GlossSurface>(
              find
                  .ancestor(
                    of: find.text(day),
                    matching: find.byType(GlossSurface),
                  )
                  .first,
            )
            .decoration
            .middle,
        page,
      );

      const days = ['12', '17'];
      final before = {for (final day in days) day: figure(day)};
      final film = <(String, Color, Color)>[];
      await tester.tap(find.text('17'));
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        for (final day in days) {
          film.add(('$day, frame $frame', figure(day), drawn(day)));
        }
      }
      await tester.pumpAndSettle();
      expect(chosen.day, 17);
      for (final (name, now, ground) in film) {
        double read(Color color) => RawPalette.contrastRatio(color, ground);
        final day = name.substring(0, 2);
        // Halfway, white and the accent of today read equally well: at 2.70.
        expect(read(now), greaterThan(2.7), reason: name);
        if (read(now) >= 4.5) continue;
        expect(
          read(now),
          greaterThan(math.max(read(before[day]!), read(figure(day))) - 0.01),
          reason: '$name: the other colour reads better',
        );
      }
    });
  }
}
