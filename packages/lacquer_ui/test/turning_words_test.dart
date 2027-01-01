// The words of a part that turns to lacquer or brass as it is chosen can be read in
// every frame: they change at the moment both colours read on what is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lacquer_ui/src/lacquer/plate.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a day can be read as it is chosen, ${brightness.name}', (
      tester,
    ) async {
      var chosen = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        LacquerApp(
          brightness: brightness,
          home: StatefulBuilder(
            builder: (context, setState) => LacquerCalendar(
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
      final page = LacquerTheme.of(tester.element(find.byType(LacquerCalendar)))
          .colors
          .background;
      final day = find.text('17');
      final before = _ink(tester, day);

      await tester.tap(day);
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final plaque = find
            .byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.painter is LacquerPlatePainter,
            )
            .evaluate()
            .lastWhere((plate) {
              final box = plate.renderObject! as RenderBox;
              final at = box.globalToLocal(tester.getCenter(day));
              return box.size.contains(at);
            });
        final painter =
            (plaque.widget as CustomPaint).painter! as LacquerPlatePainter;
        final drawn = Color.alphaBlend(
          painter.plate.fill ?? const Color(0x00000000),
          page,
        );
        expect(
          RawPalette.contrastRatio(_ink(tester, day), drawn),
          greaterThan(3),
          reason: 'frame $frame',
        );
      }
      expect(_ink(tester, day), isNot(before));
    });
  }
}

Color _ink(WidgetTester tester, Finder words) =>
    tester.renderObject<RenderParagraph>(words).text.style!.color!;
