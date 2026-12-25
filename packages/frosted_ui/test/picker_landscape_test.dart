// The date, range, date and time and time pickers' cards on a phone on its side: the title, the month and the acts stand
// at the start with the days beside them, every day and act in sight and pressed. The card stood upright there, its last
// weeks, Cancel and OK out of sight with nothing to scroll: at 360, 412 and 480 high no date could be chosen, and at 360
// no time. In a window both narrow and short the picker scrolls between its title and its acts.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

final Finder _card = find.byWidgetPredicate(
  (w) => w is FrostedGlass && w.material == FrostedMaterial.slab,
);

final _first = DateTime(2026), _last = DateTime(2027, 12, 31);

Future<BuildContext> _page(
  WidgetTester t,
  Size window, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
  Widget? child,
}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = window
    ..padding = FakeViewPadding(
      left: padding.left,
      top: padding.top,
      right: padding.right,
      bottom: padding.bottom,
    )
    ..viewPadding = FakeViewPadding(
      left: padding.left,
      top: padding.top,
      right: padding.right,
      bottom: padding.bottom,
    );
  addTearDown(t.view.reset);
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  late BuildContext page;
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: Builder(
        builder: (context) {
          page = context;
          return Align(alignment: Alignment.topCenter, child: child);
        },
      ),
    ),
  );
  return page;
}

/// [text] stands whole in the card and in the window, and a press there
/// reaches it.
void _inSight(WidgetTester t, String text) {
  final found = find.descendant(of: _card, matching: find.text(text));
  final at = t.getRect(found.last);
  final card = t.getRect(_card);
  expect(
    card.contains(at.topLeft) && card.contains(at.bottomRight),
    isTrue,
    reason: '$text at $at outside $card',
  );
  expect(found.last.hitTestable(), findsOneWidget, reason: '$text covered');
}

void _whole(WidgetTester t, {required String title, int days = 31}) {
  expect(t.takeException(), isNull);
  final window = Offset.zero & t.view.physicalSize;
  final card = t.getRect(_card);
  expect(window.contains(card.topLeft), isTrue, reason: '$card in $window');
  expect(window.contains(card.bottomRight), isTrue, reason: '$card in $window');
  _inSight(t, title);
  _inSight(t, 'Cancel');
  _inSight(t, 'OK');
  for (var day = 1; day <= days; day++) {
    _inSight(t, '$day');
  }
}

void main() {
  for (final window in const [
    Size(740, 360),
    Size(800, 360),
    Size(915, 412),
    Size(932, 430),
    Size(800, 480),
  ]) {
    for (final scale in const [1.0, 1.3]) {
      for (final direction in TextDirection.values) {
        final at =
            '${window.width.toInt()} x ${window.height.toInt()}, '
            '${scale}x, ${direction.name}';

        testWidgets('a date is chosen: $at', (t) async {
          final page = await _page(
            t,
            window,
            scale: scale,
            direction: direction,
          );
          // August 2026 spans six weeks.
          final picked = showFrostedDatePicker(
            page,
            initialDate: DateTime(2026, 8, 20),
            first: _first,
            last: _last,
          );
          await t.pumpAndSettle();
          _whole(t, title: 'Select a date');
          // The days stand beside the title, not under it.
          final title = t.getRect(find.text('Select a date'));
          final day = t.getRect(find.text('2'));
          expect(
            direction == TextDirection.ltr
                ? title.right < day.left
                : day.right < title.left,
            isTrue,
          );
          await t.tap(find.text('31'));
          await t.pumpAndSettle();
          await t.tap(find.text('OK'));
          await t.pumpAndSettle();
          expect(await picked, DateTime(2026, 8, 31));
        });

        testWidgets('a range is chosen: $at', (t) async {
          RawDateRange? picked;
          await _page(
            t,
            window,
            scale: scale,
            direction: direction,
            child: FrostedDateRangeField(
              labelText: 'Trip',
              value: RawDateRange(DateTime(2026, 8, 12), DateTime(2026, 8, 18)),
              firstDate: _first,
              lastDate: _last,
              onChanged: (range) => picked = range,
            ),
          );
          await t.tap(find.byType(FrostedDateRangeField));
          await t.pumpAndSettle();
          _whole(t, title: 'Trip');
          await t.tap(find.text('24'));
          await t.pumpAndSettle();
          await t.tap(find.text('31'));
          await t.pumpAndSettle();
          await t.tap(find.text('OK'));
          await t.pumpAndSettle();
          expect(
            picked,
            RawDateRange(DateTime(2026, 8, 24), DateTime(2026, 8, 31)),
          );
        });

        testWidgets('a date and a time are chosen: $at', (t) async {
          DateTime? picked;
          await _page(
            t,
            window,
            scale: scale,
            direction: direction,
            child: FrostedDateTimePicker(
              labelText: 'Call starts',
              value: DateTime(2026, 8, 20, 9, 45),
              firstDate: _first,
              lastDate: _last,
              onChanged: (when) => picked = when,
            ),
          );
          await t.tap(find.byType(FrostedIconButton));
          await t.pumpAndSettle();
          _whole(t, title: 'Call starts');
          // Large text can leave the time under the fold, over the acts.
          await t.ensureVisible(find.text('45').last);
          await t.pumpAndSettle();
          _inSight(t, '45');
          await t.tap(
            find.descendant(of: _card, matching: find.text('31')).last,
          );
          await t.pumpAndSettle();
          await t.tap(find.text('OK'));
          await t.pumpAndSettle();
          expect(picked, DateTime(2026, 8, 31, 9, 45));
        });

        testWidgets('a time is chosen: $at', (t) async {
          final page = await _page(
            t,
            window,
            scale: scale,
            direction: direction,
          );
          final picked = showFrostedTimePicker(
            page,
            initialTime: const FrostedTime(hour: 9, minute: 30),
          );
          await t.pumpAndSettle();
          _whole(t, title: 'Select a time', days: 0);
          for (final figure in const ['8', '9', '10', '29', '30', '31', 'PM']) {
            _inSight(t, figure);
          }
          await t.drag(find.text('9'), const Offset(0, -80));
          await t.pumpAndSettle();
          await t.tap(find.text('OK'));
          await t.pumpAndSettle();
          final time = (await picked)!;
          expect(time.hour, greaterThan(9));
          expect(time.minute, 30);
        });
      }
    }
  }

  testWidgets('six weeks fit under a status bar at 360', (t) async {
    final page = await _page(
      t,
      const Size(800, 360),
      padding: const EdgeInsets.only(top: 24, left: 40),
    );
    unawaited(showFrostedDatePicker(page, initialDate: DateTime(2026, 8, 20)));
    await t.pumpAndSettle();
    _whole(t, title: 'Select a date');
    expect(t.getRect(_card).top, greaterThanOrEqualTo(24 + 16));
  });

  testWidgets('turning the phone keeps the month and the day chosen', (
    t,
  ) async {
    final page = await _page(t, const Size(390, 844));
    final picked = showFrostedDatePicker(
      page,
      initialDate: DateTime(2026, 8, 20),
      first: _first,
      last: _last,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('25'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Next month'));
    await t.pumpAndSettle();
    expect(find.text('September 2026'), findsOneWidget);
    t.view.physicalSize = const Size(844, 390);
    await t.pumpAndSettle();
    expect(find.text('September 2026'), findsOneWidget);
    _whole(t, title: 'Select a date', days: 30);
    t.view.physicalSize = const Size(390, 844);
    await t.pumpAndSettle();
    expect(find.text('September 2026'), findsOneWidget);
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(await picked, DateTime(2026, 8, 25));
  });

  testWidgets('the keys walk the month, the days, then the acts', (t) async {
    final page = await _page(t, const Size(800, 360));
    unawaited(showFrostedDatePicker(page, initialDate: DateTime(2026, 8, 20)));
    await t.pumpAndSettle();
    double x() => t
        .getCenter(
          find.byElementPredicate(
            (e) => e == FocusManager.instance.primaryFocus!.context,
          ),
        )
        .dx;
    final days = t.getRect(find.text('2')).left - 24;
    Future<void> tab() async {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }

    await tab();
    expect(x(), lessThan(days));
    await tab();
    expect(x(), lessThan(days));
    for (var day = 1; day <= 31; day++) {
      await tab();
      expect(x(), greaterThan(days), reason: 'day $day');
    }
    await tab();
    expect(x(), lessThan(days));
    await tab();
    expect(x(), lessThan(days));
  });

  for (final scale in const [1.0, 1.6]) {
    testWidgets('in a small window the days scroll between the title and the '
        'acts, text at ${scale}x', (t) async {
      final page = await _page(t, const Size(320, 420), scale: scale);
      final picked = showFrostedDatePicker(
        page,
        initialDate: DateTime(2026, 8, 20),
      );
      await t.pumpAndSettle();
      _whole(t, title: 'Select a date', days: 0);
      await t.ensureVisible(find.text('31'));
      await t.pumpAndSettle();
      await t.tap(find.text('31'));
      await t.pumpAndSettle();
      _inSight(t, 'OK');
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(await picked, DateTime(2026, 8, 31));
    });
  }

  for (final (window, keyboard) in const [
    (Size(844, 390), 200.0),
    (Size(390, 844), 336.0),
  ]) {
    testWidgets('the time typed stands over the keyboard: '
        '${window.width.toInt()} x ${window.height.toInt()}', (t) async {
      DateTime? picked;
      await _page(
        t,
        window,
        child: FrostedDateTimePicker(
          labelText: 'Call starts',
          value: DateTime(2026, 8, 20, 9, 45),
          firstDate: _first,
          lastDate: _last,
          onChanged: (when) => picked = when,
        ),
      );
      await t.tap(find.byType(FrostedIconButton));
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: _card, matching: find.text('45')));
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      _inSight(t, '45');
      _inSight(t, 'OK');
      expect(
        t.getRect(_card).bottom,
        lessThanOrEqualTo(window.height - keyboard),
      );
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(picked, DateTime(2026, 8, 20, 9, 45));
    });
  }
}
