// Round B3 parts in Ledger: the ruler picker, the date-time
// picker and the stat's value parts. Keyboard, semantics, right to left,
// 200% text, day and night.
import 'dart:ui' show SemanticsAction;

import 'package:flutter/rendering.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: ledgerPages,
  home: LedgerTheme(
    data: brightness == Brightness.dark
        ? LedgerThemeData.dark()
        : LedgerThemeData.light(),
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: width, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

SemanticsData _data(WidgetTester tester, Pattern label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// Opens the date-time picker's calendar by its button.
Future<void> _open(WidgetTester tester) async {
  await tester.tap(
    find
        .descendant(
          of: find.byType(LedgerDateTimePicker),
          matching: find.bySemanticsLabel(RegExp('Select date')),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ruler picker', () {
    Widget ruler(double value, ValueChanged<double>? on) => LedgerRulerPicker(
      value: value,
      onChanged: on,
      min: 40,
      max: 120,
      label: 'Weight',
    );

    testWidgets('keys step it, mirrored right to left', (tester) async {
      for (final direction in TextDirection.values) {
        var value = 72.0;
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, set) =>
                  ruler(value, (next) => set(() => value = next)),
            ),
            direction: direction,
          ),
        );
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(value, direction == TextDirection.ltr ? 73 : 71);
        await _key(tester, LogicalKeyboardKey.end);
        expect(value, 120);
        await _key(tester, LogicalKeyboardKey.home);
        expect(value, 40);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a screen reader hears a slider; off, it takes no step', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(ruler(72, (_) {})));
      var data = _data(tester, 'Weight');
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.value, contains('72'));
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      await tester.pumpWidget(host(ruler(72, null)));
      data = _data(tester, 'Weight');
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      handle.dispose();
    });

    testWidgets('200% text, day and night, right to left', (tester) async {
      for (final brightness in Brightness.values) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            host(
              ruler(72, (_) {}),
              brightness: brightness,
              direction: direction,
              scale: 2,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('dial picker', () {
    Widget dial(double value, ValueChanged<double>? on) => LedgerDialPicker(
      value: value,
      onChanged: on,
      min: 10,
      max: 30,
      step: 0.5,
      label: 'Thermostat',
    );

    testWidgets('keys turn it, the same way in both directions', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        var value = 21.0;
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, set) =>
                  dial(value, (next) => set(() => value = next)),
            ),
            direction: direction,
          ),
        );
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.arrowUp);
        expect(value, 21.5);
        await _key(tester, LogicalKeyboardKey.arrowDown);
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(value, 20.5);
        await _key(tester, LogicalKeyboardKey.end);
        expect(value, 30);
        await _key(tester, LogicalKeyboardKey.home);
        expect(value, 10);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a press at the top of the scale points at its middle', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        var value = 12.0;
        await tester.pumpWidget(
          host(
            Center(
              child: StatefulBuilder(
                builder: (context, set) =>
                    dial(value, (next) => set(() => value = next)),
              ),
            ),
            direction: direction,
          ),
        );
        final box = tester.getRect(find.byType(LedgerDialPicker));
        await tester.tapAt(Offset(box.center.dx, box.top + 12));
        await tester.pumpAndSettle();
        expect(value, 20);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a screen reader hears a slider; off, it takes no step', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(dial(21, (_) {})));
      var data = _data(tester, 'Thermostat');
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.value, contains('21'));
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      await tester.pumpWidget(host(dial(21, null)));
      data = _data(tester, 'Thermostat');
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      handle.dispose();
    });

    testWidgets('it grows with the text and fits a narrow box', (tester) async {
      await tester.pumpWidget(host(Center(child: dial(21, (_) {}))));
      expect(
        tester.getSize(find.byType(LedgerDialPicker)),
        const Size(180, 180),
      );
      await tester.pumpWidget(host(Center(child: dial(21, (_) {})), scale: 2));
      expect(
        tester.getSize(find.byType(LedgerDialPicker)),
        const Size(360, 360),
      );
      await tester.pumpWidget(
        host(Center(child: dial(21, (_) {})), scale: 2, width: 300),
      );
      expect(
        tester.getSize(find.byType(LedgerDialPicker)),
        const Size(300, 300),
      );
    });

    testWidgets('200% text, day and night, right to left', (tester) async {
      for (final brightness in Brightness.values) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            host(
              dial(21, (_) {}),
              brightness: brightness,
              direction: direction,
              scale: 2,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('date-time picker', () {
    testWidgets('a key on a figure sends one moment', (tester) async {
      final sent = <DateTime?>[];
      await tester.pumpWidget(
        host(
          LedgerDateTimePicker(
            labelText: 'Call at',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 12, 10),
            onChanged: sent.add,
          ),
        ),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(sent, [DateTime(2026, 11, 14, 9, 30)]);
    });

    testWidgets('the calendar sets the day; OK sends it once', (tester) async {
      final handle = tester.ensureSemantics();
      final sent = <DateTime?>[];
      await tester.pumpWidget(
        host(
          LedgerDateTimePicker(
            labelText: 'Call at',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 12, 10),
            onChanged: sent.add,
          ),
        ),
      );
      await _open(tester);
      final day = find.text('20');
      if (day.evaluate().isNotEmpty) {
        await tester.tap(day.last);
      } else {
        for (var i = 0; i < 6; i++) {
          await _key(tester, LogicalKeyboardKey.arrowRight);
        }
        await _key(tester, LogicalKeyboardKey.enter);
      }
      await tester.pumpAndSettle();
      expect(sent, isEmpty);
      await tester.ensureVisible(find.text('Done').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done').last);
      await tester.pumpAndSettle();
      expect(sent, [DateTime(2026, 12, 20, 9, 30)]);
      expect(find.text('Done'), findsNothing);
      handle.dispose();
    });

    testWidgets('Escape leaves the value as it was', (tester) async {
      final handle = tester.ensureSemantics();
      final sent = <DateTime?>[];
      await tester.pumpWidget(
        host(
          LedgerDateTimePicker(
            labelText: 'Call at',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 12, 10),
            onChanged: sent.add,
          ),
        ),
      );
      await _open(tester);
      expect(find.text('Done'), findsWidgets);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Done'), findsNothing);
      expect(sent, isEmpty);
      handle.dispose();
    });

    testWidgets('a screen reader hears its name; off, no calendar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          LedgerDateTimePicker(
            labelText: 'Call at',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 12, 10),
            onChanged: null,
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Call at')), findsWidgets);
      await tester.tap(find.byType(LedgerDateTimePicker), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);
      handle.dispose();
    });

    testWidgets('right to left, day and night, open', (tester) async {
      final handle = tester.ensureSemantics();
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          host(
            LedgerDateTimePicker(
              labelText: 'Call at',
              value: DateTime(2026, 12, 14, 9, 30),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              currentDate: DateTime(2026, 12, 10),
              onChanged: (_) {},
            ),
            brightness: brightness,
            direction: TextDirection.rtl,
          ),
        );
        await _open(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('Done'), findsWidgets);
        await _key(tester, LogicalKeyboardKey.escape);
      }
      handle.dispose();
    });

    testWidgets(
      '200% text',
      (tester) async {
        await tester.pumpWidget(
          host(
            LedgerDateTimePicker(
              labelText: 'Call at',
              value: DateTime(2026, 12, 14, 9, 30),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              currentDate: DateTime(2026, 12, 10),
              onChanged: (_) {},
              errorText: 'Choose a weekday',
            ),
            scale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
      },
      // RawDateTimeField lays its date and time in a Row; ui_core dev.9
      // wraps them (finding msg_af63f94b1c36).
      skip: true,
    );
  });

  testWidgets('a stat draws its units and is heard whole', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const LedgerStat(
          label: 'Sleep',
          value: '7h 30m',
          valueParts: [
            RawStatValuePart('7'),
            RawStatValuePart.unit('h'),
            RawStatValuePart(' 30'),
            RawStatValuePart.unit('m'),
          ],
        ),
      ),
    );
    expect(find.text('7h 30m', findRichText: true), findsOneWidget);
    final node = _data(tester, RegExp('Sleep'));
    expect('${node.label} ${node.value}', contains('7h 30m'));
    handle.dispose();
  });
}
