/// The date and time dialogs whole on phones narrower than their 360 and 320
/// dp: the seven days share the width, as Material's day picker lays a week
/// out, and the hour, the minute and the dial give way so AM and PM stay in
/// view. They panned sideways: at 375 wide the Saturdays were out of view, at
/// 360 the Fridays and half of AM and PM too.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart';
import 'support/plain_page.dart';
import 'support/pressable.dart';

typedef _Open = Future<Object?> Function(BuildContext context);

/// Opens [dialog] from a page in a window of [size]; the result lands in the
/// returned list once the dialog closes.
Future<List<Object?>> _open(
  WidgetTester tester,
  _Open dialog, {
  required Size size,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final results = <Object?>[];
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: expressivePages,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: ExpressiveHost(
            theme: ExpressiveThemeData.baseline(Brightness.light),
            brightness: Brightness.light,
            child: app!,
          ),
        ),
      ),
      home: plainPage(
        Builder(
          builder: (context) => GestureDetector(
            onTap: () async => results.add(await dialog(context)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

/// Expects [found] whole between the sides of [dialog]: nothing is cut there,
/// and nothing in the dialog pans sideways.
void _whole(WidgetTester tester, Type dialog, Iterable<Finder> found) {
  final box = tester.getRect(find.byType(dialog));
  for (final finder in found) {
    final rect = tester.getRect(finder);
    expect(
      box.left <= rect.left && rect.right <= box.right,
      isTrue,
      reason: '$finder at $rect in $box',
    );
  }
  expect(
    find.descendant(
      of: find.byType(dialog),
      matching: find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      ),
    ),
    findsNothing,
  );
  expect(tester.takeException(), isNull);
}

Finder _day(int day) => pressableOf(find.text('$day'));

// November 2026 starts on a Sunday: the 1st and the 7th stand in the week's
// outer columns.
Future<Object?> _date(BuildContext context) => showExpressiveDatePicker(
  context: context,
  initialDate: DateTime(2026, 11, 20),
);

Future<Object?> _range(BuildContext context) => showExpressiveDateRangePicker(
  context: context,
  initialStart: DateTime(2026, 11, 12),
  initialEnd: DateTime(2026, 11, 18),
  firstDate: DateTime(2026, 11),
  lastDate: DateTime(2026, 12, 31),
);

_Open _time(ExpressiveTimePickerMode mode, {bool vibrant = false}) =>
    (context) => showExpressiveTimePicker(
      context: context,
      initialHour: 9,
      initialMinute: 30,
      is24Hour: false,
      initialMode: mode,
      vibrant: vibrant,
    );

final Map<String, _Open> _times = {
  'dial': _time(ExpressiveTimePickerMode.dial),
  'vibrant dial': _time(ExpressiveTimePickerMode.dial, vibrant: true),
  'typed': _time(ExpressiveTimePickerMode.input),
  'scrolled': _time(ExpressiveTimePickerMode.scroll),
};

void main() {
  setUpAll(loadExpressiveFonts);

  const phones = [Size(320, 568), Size(360, 640), Size(375, 667)];
  for (final size in [...phones, for (final phone in phones) phone.flipped]) {
    for (final scale in [1.0, 1.3]) {
      for (final direction in TextDirection.values) {
        final on =
            'on a ${size.width.toInt()} x ${size.height.toInt()} phone, '
            'text at ${(scale * 100).toInt()} %, ${direction.name}';

        testWidgets('the date dialog shows its seven days $on', (tester) async {
          await _open(
            tester,
            _date,
            size: size,
            scale: scale,
            direction: direction,
          );
          _whole(tester, ExpressiveDatePickerDialog, [
            for (var day = 1; day <= 7; day++) _day(day),
            for (final arrow in ['Previous month', 'Next month'])
              find.bySemanticsLabel(arrow),
          ]);
        });

        testWidgets('the range dialog shows its seven days $on', (
          tester,
        ) async {
          await _open(
            tester,
            _range,
            size: size,
            scale: scale,
            direction: direction,
          );
          _whole(tester, ExpressiveDatePickerDialog, [
            for (var day = 1; day <= 7; day++)
              pressableOf(find.text('$day').first),
          ]);
        });

        for (final MapEntry(key: name, value: dialog) in _times.entries) {
          testWidgets('the $name time dialog shows AM and PM $on', (
            tester,
          ) async {
            final results = await _open(
              tester,
              dialog,
              size: size,
              scale: scale,
              direction: direction,
            );
            _whole(tester, ExpressiveTimePickerDialog, [
              pressableOf(find.text('AM')),
              pressableOf(find.text('PM')),
              if (name.contains('dial'))
                for (var hour = 1; hour <= 12; hour++) find.text('$hour').first,
            ]);
            await tester.tap(pressableOf(find.text('PM')));
            await tester.pumpAndSettle();
            await tester.tap(find.text('OK'));
            await tester.pumpAndSettle();
            expect(results.single, (hour: 21, minute: 30));
          });
        }
      }
    }
  }

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    for (final scale in [1.0, 1.3]) {
      for (final MapEntry(key: name, value: dialog) in {
        'dates on two lines': (BuildContext context) =>
            showExpressiveDateRangePicker(
              context: context,
              initialStart: DateTime(2026, 11, 26),
              initialEnd: DateTime(2026, 12, 16),
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
            ),
        'no dates yet': (BuildContext context) => showExpressiveDateRangePicker(
          context: context,
          firstDate: DateTime(2026, 11),
          lastDate: DateTime(2026, 12, 31),
        ),
      }.entries) {
        testWidgets("the range dialog's title stands as far under its edge as "
            "the date dialog's, $name, at ${width.toInt()} wide, text at "
            '${(scale * 100).toInt()} %', (tester) async {
          await _open(tester, dialog, size: Size(width, 700), scale: scale);
          final surface = find.descendant(
            of: find.byType(ExpressiveDatePickerDialog),
            matching: find.byType(ExpressiveSurface),
          );
          expect(
            tester.getRect(find.text('Select dates')).top -
                tester.getRect(surface.first).top,
            16,
          );
        });
      }
    }
  }

  for (final width in [320.0, 360.0, 375.0]) {
    testWidgets('at ${width.toInt()} wide a tap anywhere on a day picks that '
        'day, not its neighbour', (tester) async {
      await _open(tester, _date, size: Size(width, 700));
      for (var day = 8; day <= 14; day++) {
        final circle = tester.getRect(
          find
              .ancestor(of: find.text('$day'), matching: find.byType(SizedBox))
              .first,
        );
        expect(circle.width, moreOrLessEquals(circle.height));
        for (final at in [
          circle.centerLeft + const Offset(1, 0),
          circle.centerRight - const Offset(1, 0),
        ]) {
          await tester.tapAt(at);
          await tester.pumpAndSettle();
          expect(find.text('$day Nov 2026'), findsOneWidget, reason: '$at');
        }
      }
    });
  }

  testWidgets(
    'a tap on the smaller dial still sets the hour under the finger',
    (tester) async {
      final results = await _open(
        tester,
        _times['dial']!,
        size: const Size(320, 700),
      );
      await tester.tapAt(tester.getCenter(find.text('4').first));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.text('45').first));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(results.single, (hour: 4, minute: 45));
    },
  );
}
