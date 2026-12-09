// A press reads where the state audit found it faint: a row on a page
// darkens clearly under the finger, and a calendar's day sinks a small well
// under its figure, by day and by night. A radio's key goes down as far as a
// checkbox's does (the same small key, round).
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Widget _app(Brightness brightness, Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: keycapPages,
  debugShowCheckedModeBanner: false,
  builder: (context, app) => KeycapHost(brightness: brightness, child: app!),
  home: KeycapScreen(
    body: Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        key: _frame,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// What holding [at] changes in the frame.
Future<({double strong, int most})> _held(
  WidgetTester tester,
  Offset at,
) async {
  final rest = await paintedPixels(tester, find.byKey(_frame));
  final finger = await tester.startGesture(at);
  await _settle(tester);
  final down = await paintedPixels(tester, find.byKey(_frame));
  // Slid off before letting go: a press that leaves does not act.
  await finger.moveTo(const Offset(1, 1));
  await finger.up();
  await _settle(tester);
  return paintedChange(rest, down);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a row on a page darkens clearly while held, '
        'in ${brightness.name}', (tester) async {
      await tester.pumpWidget(
        _app(
          brightness,
          SizedBox(
            width: 440,
            child: KeycapListGroup(
              children: [
                KeycapListTile(title: const Text('Email'), onTap: () {}),
                KeycapListTile(title: const Text('Post'), onTap: () {}),
              ],
            ),
          ),
        ),
      );
      await _settle(tester);
      final change = await _held(tester, tester.getCenter(find.text('Email')));
      // Half the frame is the held row: its whole background moves, by 25
      // levels or more by day; by night, where a step of 16 on a near-black
      // page reads as far, short of a chosen row's plate.
      if (brightness == Brightness.light) {
        expect(change.strong, greaterThan(25), reason: '$change');
      } else {
        expect(change.most, greaterThanOrEqualTo(16), reason: '$change');
      }
    });

    testWidgets('a day sinks a well under its figure while held, '
        'in ${brightness.name}', (tester) async {
      final controller = RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        initialMonth: DateTime(2026, 11),
        currentDate: DateTime(2026, 11, 3),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          brightness,
          SizedBox(width: 320, child: KeycapCalendar(controller: controller)),
        ),
      );
      await _settle(tester);
      final day = find.text('15');
      final box = tester.getRect(day);
      final rest = await paintedPixels(tester, find.byKey(_frame));
      final finger = await tester.startGesture(box.center);
      await _settle(tester);
      final down = await paintedPixels(tester, find.byKey(_frame));
      await finger.moveTo(const Offset(1, 1));
      await finger.up();
      await _settle(tester);
      // A point in the day's cell beside its figure: the well's floor.
      final frame = tester.getRect(find.byKey(_frame));
      final width = frame.width.round();
      final at = box.centerLeft - const Offset(6, 0) - frame.topLeft;
      final i = (at.dy.round() * width + at.dx.round()) * 4;
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - down[i + k]).abs();
        if (d > move) move = d;
      }
      expect(move, greaterThan(20), reason: 'no well under the held day');
      expect(
        controller.selectedDate,
        isNull,
        reason: 'a press that left chose',
      );
    });
  }

  testWidgets('a radio goes down as far as a checkbox does', (tester) async {
    Future<({double strong, int most})> press(Widget key) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(Brightness.light, key));
      await _settle(tester);
      return _held(tester, tester.getCenter(find.byType(KeycapToggleKey)));
    }

    final radio = await press(
      KeycapRadio<String>(
        value: 'a',
        groupValue: 'b',
        semanticLabel: 'Courier',
        onChanged: (_) {},
      ),
    );
    final checkbox = await press(
      KeycapCheckbox(
        value: false,
        semanticLabel: 'Email receipt',
        onChanged: (_) {},
      ),
    );
    expect(radio, readsAtAGlance);
    expect(checkbox, readsAtAGlance);
    // The same key: the round one moves no fewer of its pixels by much (its
    // corners are case, which never moves).
    expect(radio.strong, greaterThan(checkbox.strong * 0.6));
  });
}
