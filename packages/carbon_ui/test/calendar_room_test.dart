// A calendar keeps to the room its sheet has. Choosing a day closes the
// calendar, and while the sheet fades the field already holds that day, so a
// clearable field's Clear key comes in under the calendar. Low on a phone the
// sheet under the field had 280 of the 289 the two need, and the calendar
// spilled 9 px over its sheet's edge as it closed (carbon_ui 0.1.0, Shelf's
// form on a 390 phone). Short of room on both sides, the sheet scrolls.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 11, 19);

Finder get _clear => find.widgetWithText(CarbonButton, 'Clear');

// A clearable date field [top] down a 390 wide phone [height] tall.
Future<ValueNotifier<DateTime?>> _field(
  WidgetTester tester, {
  required double height,
  required double top,
  DateTime? day,
}) async {
  final value = ValueNotifier<DateTime?>(day);
  addTearDown(value.dispose);
  await pumpCarbon(
    tester,
    Padding(
      padding: EdgeInsets.only(top: top),
      child: ValueListenableBuilder<DateTime?>(
        valueListenable: value,
        builder: (context, day, _) => CarbonDatePicker(
          labelText: 'Started on',
          hintText: 'Not started',
          value: day,
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          clearable: true,
          onChanged: (d) => value.value = d,
        ),
      ),
    ),
    height: height,
  );
  return value;
}

void main() {
  testWidgets('at 390 a calendar closing on a chosen day keeps its Clear key '
      'inside its sheet', (tester) async {
    // The field's foot at 528: the sheet under it has 280 for its calendar.
    final day = await _field(tester, height: 844, top: 440);
    await tester.tap(find.byIcon(CarbonIcons.calendar));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(CarbonCalendar)).top,
      greaterThan(tester.getRect(find.byType(CarbonDatePicker)).bottom),
      reason: 'the calendar opens under the field',
    );
    await tester.tap(find.text('23'));
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull, reason: 'frame $frame');
    }
    await tester.pumpAndSettle();
    expect(day.value, DateTime(2026, 11, 23));
    expect(find.byType(CarbonCalendar), findsNothing);
  });

  testWidgets('short of room above and below, the calendar scrolls to its '
      'Clear key', (tester) async {
    final day = await _field(
      tester,
      height: 560,
      top: 184,
      day: DateTime(2026, 11, 23),
    );
    await tester.tap(find.byIcon(CarbonIcons.calendar));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(_clear);
    await tester.pumpAndSettle();
    await tester.tap(_clear);
    await tester.pumpAndSettle();
    expect(day.value, isNull);
  });
}
