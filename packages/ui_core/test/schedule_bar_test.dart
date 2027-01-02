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

// The same, and only where there is something to scroll.
class _BarWhereItScrolls extends ScrollBehavior {
  const _BarWhereItScrolls();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => axisDirectionToAxis(details.direction) == Axis.vertical
      ? _Beside(child: child)
      : child;
}

class _Beside extends StatefulWidget {
  const _Beside({required this.child});

  final Widget child;

  @override
  State<_Beside> createState() => _BesideState();
}

class _BesideState extends State<_Beside> {
  bool _isThere = false;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (moved) {
          if (moved.depth == 0) {
            setState(() => _isThere = moved.metrics.maxScrollExtent > 0);
          }
          return false;
        },
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: _isThere ? 16 : 0),
          child: widget.child,
        ),
      );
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

    // A window for a phone's month, a low one that scrolls, and a high one
    // without a bar.
    for (final (size, room) in const [
      (Size(390, 600), 16.0),
      (Size(390, 240), 16.0),
      (Size(800, 300), 16.0),
      (Size(800, 700), 0.0),
    ]) {
      testWidgets('a month ends beside the bar too, ${direction.name}, $size', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Directionality(
            textDirection: direction,
            child: ScrollConfiguration(
              behavior: const _BarWhereItScrolls(),
              child: Overlay.wrap(
                child: RawSchedule<DateTime>(
                  view: const RawScheduleView.month(),
                  events: const [],
                  slotOf: (start) => RawScheduleSlot(start, start),
                  labelOf: (start) => '$start',
                  now: () => DateTime(2027, 1, 5, 9),
                  sizes: const RawScheduleSizes(scrollBar: 16),
                  dayHeadBuilder: (context, day) =>
                      SizedBox(height: 20, key: ValueKey(day.date.day)),
                  monthDayBuilder: (context, day) =>
                      SizedBox.expand(key: ValueKey(day.date)),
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
          final cell = tester.getRect(
            find.byKey(ValueKey(DateTime(2027, 1, day))),
          );
          expect(head.left, moreOrLessEquals(cell.left), reason: '$day');
          expect(head.right, moreOrLessEquals(cell.right), reason: '$day');
        }
        final last = tester.getRect(find.byKey(ValueKey(DateTime(2027, 1, 9))));
        direction == TextDirection.ltr
            ? expect(last.right, moreOrLessEquals(size.width - room))
            : expect(last.left, moreOrLessEquals(room));
      });
    }
  }
}
