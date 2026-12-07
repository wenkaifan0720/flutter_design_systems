// The words Clay's palette sets a tone for, by day and by night: the days of
// the next and last month in a calendar stand in the quiet ink
// (ClayColors.inkQuiet), below the month's own days; a step's figure before
// it is reached in the secondary ink; a tag's word in its tone's ink
// (ClayColors.tagInks); the colon between a time's figures in the risen
// secondary ink (ClayColors.risenInkSecondary).
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

final _stage = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget part,
  Brightness brightness,
) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) =>
          ClayTheme(data: ClayThemeData.clay(brightness), child: app!),
      home: Builder(
        builder: (context) => ColoredBox(
          color: ClayTheme.of(context).colors.background,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(key: _stage, width: 342, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color _ink(WidgetTester tester, String figure) => tester
    .renderObject<RenderParagraph>(find.text(figure).first)
    .text
    .style!
    .color!;

void main() {
  setUpAll(clayLoadFonts);

  for (final brightness in Brightness.values) {
    final night = brightness == Brightness.dark;
    final c = night ? const ClayColors.dark() : const ClayColors.light();

    // February 2027 opens on a Monday: the 31st of January stands before it,
    // the 1st to 6th of March after it.
    testWidgets('${brightness.name}: the days outside the month stand in the '
        'quiet ink', (tester) async {
      await _show(
        tester,
        ClayCalendar(
          firstDate: DateTime(2026),
          lastDate: DateTime(2028),
          selectedDate: DateTime(2027, 2, 10),
          currentDate: DateTime(2027, 2, 17),
          onDateChanged: (_) {},
        ),
        brightness,
      );
      expect(find.text('31'), findsOneWidget);
      expect(_ink(tester, '31'), c.textQuiet);
    });

    testWidgets("${brightness.name}: the month's own days read above the days "
        'outside it', (tester) async {
      await _show(
        tester,
        ClayCalendar.range(
          firstDate: DateTime(2026),
          lastDate: DateTime(2028),
          selectedRange: ClayDateRange(
            start: DateTime(2027, 2, 9),
            end: DateTime(2027, 2, 12),
          ),
          currentDate: DateTime(2027, 2, 17),
          onRangeChanged: (_) {},
        ),
        brightness,
      );
      // The month's own days in plain ink, the days outside it quieter.
      expect(
        RawPalette.contrastRatio(_ink(tester, '15'), c.clay),
        greaterThan(RawPalette.contrastRatio(_ink(tester, '31'), c.clay)),
      );
    });

    testWidgets("${brightness.name}: a step's figure before it is reached "
        'is in the secondary ink', (tester) async {
      await _show(
        tester,
        const ClayStepProgress(
          steps: ['Habit', 'Schedule', 'Reminder'],
          currentStep: 0,
        ),
        brightness,
      );
      expect(_ink(tester, '2'), c.textSecondary);
      expect(_ink(tester, '3'), c.textSecondary);
    });

    testWidgets("${brightness.name}: every tag's word is in its tone's ink", (
      tester,
    ) async {
      await _show(
        tester,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tone in ClayTagTone.values)
              ClayTag(Text('Draft ${tone.name}'), tone: tone),
          ],
        ),
        brightness,
      );
      for (final tone in ClayTagTone.values) {
        expect(_ink(tester, 'Draft ${tone.name}'), c.tagTextColors[tone]);
      }
    });

    testWidgets("${brightness.name}: a time's colon is in the risen "
        'secondary ink', (tester) async {
      await _show(
        tester,
        ClayTimePicker(
          value: const ClayTime(hour: 7, minute: 30),
          onChanged: (_) {},
        ),
        brightness,
      );
      expect(find.text(':'), findsWidgets);
      expect(_ink(tester, ':'), c.risenTextSecondary);
    });
  }
}
