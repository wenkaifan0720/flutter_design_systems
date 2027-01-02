// A scroll bar beside the hours of a schedule.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// As on old desktops: the bar takes its room from what scrolls.
class _BarBeside extends ScrollBehavior {
  const _BarBeside();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => axisDirectionToAxis(details.direction) == Axis.vertical
      ? Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: child,
        )
      : child;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the heads and the days end beside a scroll bar that takes '
        'room, ${direction.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final day = DateTime(2027, 1, 5);
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: ScrollConfiguration(
            behavior: const _BarBeside(),
            child: Overlay.wrap(
              child: RawSchedule<DateTime>(
                events: [day, day.add(const Duration(hours: 9))],
                slotOf: (start) => start == day
                    ? RawScheduleSlot.allDay(day, day)
                    : RawScheduleSlot(start, start),
                labelOf: (start) => '$start',
                now: () => day.add(const Duration(hours: 9)),
                sizes: const RawScheduleSizes(scrollBar: 16),
                dayHeadBuilder: (context, day) =>
                    SizedBox(height: 20, key: ValueKey(day.date.day)),
                backgroundBuilder: (context, background) => SizedBox.expand(
                  key: ValueKey('hours ${background.day.date.day}'),
                ),
                eventBuilder: (context, event) => const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var day = 3; day <= 9; day++) {
        final head = tester.getRect(find.byKey(ValueKey(day)));
        final hours = tester.getRect(find.byKey(ValueKey('hours $day')));
        expect(head.left, moreOrLessEquals(hours.left), reason: '$day');
        expect(head.right, moreOrLessEquals(hours.right), reason: '$day');
      }
      final last = tester.getRect(find.byKey(const ValueKey('hours 9')));
      direction == TextDirection.ltr
          ? expect(last.right, moreOrLessEquals(800 - 16))
          : expect(last.left, moreOrLessEquals(16));
    });
  }
}
