// A time field in Retro Desktop: a box sunk as a text field's, the time on the device's clock with the clock glyph at
// its end, one target that a press or Enter opens the clock dialog from, named by its label and read with its time; it
// stands as tall as the date field beside it and checks itself in a form.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawForm, RawFormState;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';

Widget _clock(bool twentyFour, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: twentyFour),
    child: child,
  ),
);

void main() {
  setUpAll(loadRetroDesktopFonts);

  testWidgets('the time on the device\'s clock, read as a button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    // "9:30 AM" on the locale's clock (its space a narrow one), "09:30" on 24 hours.
    for (final (twentyFour, shown) in [
      (false, '9:30\u202FAM'),
      (true, '09:30'),
    ]) {
      await tester.pumpWidget(
        retroDesktopApp(
          _clock(
            twentyFour,
            RetroDesktopTimeField(
              labelText: 'Reminder',
              value: const RetroDesktopTime(9, 30),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(shown), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Reminder')),
        matchesSemantics(
          label: 'Reminder',
          value: shown,
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
    }
    semantics.dispose();
  });

  testWidgets('a press or Enter opens the clock on the time shown', (
    tester,
  ) async {
    RetroDesktopTime? time = const RetroDesktopTime(9, 30);
    var changes = 0;
    await tester.pumpWidget(
      retroDesktopApp(
        StatefulBuilder(
          builder: (context, set) => RetroDesktopTimeField(
            labelText: 'Reminder',
            value: time,
            use24Hour: true,
            onChanged: (next) => set(() {
              time = next;
              changes++;
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('09:30'));
    await tester.pumpAndSettle();
    expect(find.byType(RetroDesktopDialog), findsOneWidget);
    expect(find.byType(RetroDesktopTimePicker), findsOneWidget);
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect(changes, 1);
    expect(time, isNotNull);
    expect((time!.hour, time!.minute), (9, 30));

    Focus.of(tester.element(find.text('09:30'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(RetroDesktopDialog), findsOneWidget);
  });

  testWidgets('it stands as the date field beside it, its glyph at the end', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      retroDesktopApp(
        Column(
          children: [
            RetroDesktopDateField(
              labelText: 'Due',
              value: DateTime(2026, 11, 20),
              onChanged: (_) {},
            ),
            RetroDesktopTimeField(
              labelText: 'Reminder',
              value: const RetroDesktopTime(9, 30),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final day = tester.getRect(find.byType(RetroDesktopDateField));
    final time = tester.getRect(find.byType(RetroDesktopTimeField));
    expect(time.height, day.height);
    expect(time.width, day.width);
    final glyph = tester.getRect(
      find.descendant(
        of: find.byType(RetroDesktopTimeField),
        matching: find.byType(RetroDesktopGlyph),
      ),
    );
    final box = tester.getRect(find.bySemanticsLabel('Reminder'));
    expect(glyph.right, greaterThan(box.right - 24));
    semantics.dispose();
  });

  testWidgets('a time field with no time shows its hint and checks itself', (
    tester,
  ) async {
    final form = GlobalKey<RawFormState>();
    await tester.pumpWidget(
      retroDesktopApp(
        RawForm(
          key: form,
          onSubmitted: () {},
          child: RetroDesktopTimeField(
            labelText: 'Reminder',
            value: null,
            onChanged: (_) {},
            validator: (time) => time == null ? 'Choose the time' : null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose a time'), findsOneWidget);
    form.currentState!.submit();
    await tester.pumpAndSettle();
    expect(find.text('Choose the time'), findsOneWidget);
  });

  testWidgets('with no onChanged it takes no press', (tester) async {
    await tester.pumpWidget(
      retroDesktopApp(
        const RetroDesktopTimeField(
          labelText: 'Reminder',
          value: RetroDesktopTime(9, 30),
        ),
      ),
    );
    await tester.tap(find.byType(RetroDesktopTimeField), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(RetroDesktopDialog), findsNothing);
  });
}
