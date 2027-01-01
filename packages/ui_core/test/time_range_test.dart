// A range of times: its length, a start that passes the end, and the field in which
// the two times are typed as one.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/period_texts.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawTimeOfDay _at(String time) {
  final [hour, minute] = time.split(':');
  return RawTimeOfDay(hour: int.parse(hour), minute: int.parse(minute));
}

RawTimeRange _range(String text) {
  final [start, end] = text.split(' ');
  return RawTimeRange(_at(start), _at(end));
}

String _text(RawTimeRange? range) {
  String two(int n) => '$n'.padLeft(2, '0');
  String time(RawTimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';
  return range == null ? '' : '${time(range.start)} ${time(range.end)}';
}

class _Host extends StatefulWidget {
  const _Host({super.key, this.value, this.enabled = true, this.h24 = true});

  final String? value;
  final bool enabled;
  final bool h24;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late RawTimeRange? value = switch (widget.value) {
    final text? => _range(text),
    null => null,
  };
  final List<String> sent = [];
  Set<WidgetState> frame = {};
  final Map<String, Set<WidgetState>> times = {};

  void set(String text) => setState(() => value = _range(text));

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: RawTimeRangeField(
      value: value,
      semanticLabel: 'Working hours',
      alwaysUse24HourFormat: widget.h24,
      onChanged: widget.enabled
          ? (next) => setState(() {
              sent.add(_text(next));
              value = next;
            })
          : null,
      segmentBuilder: (context, segment) => Text(segment.text),
      timeBuilder: (context, isEnd, states, time) {
        times[isEnd ? 'end' : 'start'] = states;
        return time;
      },
      frameBuilder: (context, states, segments) {
        frame = states;
        return segments;
      },
    ),
  );
}

void main() {
  _HostState host(WidgetTester t) => t.state(find.byType(_Host));
  String drawn(WidgetTester t) =>
      [for (final text in t.widgetList<Text>(find.byType(Text))) text.data!]
          .join();
  Future<void> type(WidgetTester t, String text) async {
    for (final c in text.split('')) {
      await t.sendKeyEvent(LogicalKeyboardKey(c.codeUnitAt(0)), character: c);
      await t.pump();
    }
  }

  // A phone's keyboard adds the text behind the two signs that the field keeps.
  Future<void> paste(WidgetTester t, String text) async {
    final whole = String.fromCharCodes([0x200b, 0x200b]) + text;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: whole,
        selection: TextSelection.collapsed(offset: whole.length),
      ),
    );
    await t.pump();
  }

  Future<void> leave(WidgetTester t) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
    await t.pump();
  }

  group('RawTimeRange', () {
    test('its length, also over midnight', () {
      expect(_range('9:00 17:30').duration, const Duration(minutes: 510));
      expect(_range('9:00 17:30').endsNextDay, isFalse);
      expect(_range('22:00 6:00').duration, const Duration(hours: 8));
      expect(_range('22:00 6:00').endsNextDay, isTrue);
      expect(_range('9:00 0:00').duration, const Duration(hours: 15));
      expect(_range('9:00 9:00').duration, Duration.zero);
      expect(_range('9:00 9:00').isEmpty, isTrue);
      expect(
        const RawTimeRange(
          RawTimeOfDay(hour: 23, minute: 59, second: 30),
          RawTimeOfDay(hour: 0, minute: 0, second: 15),
        ).duration,
        const Duration(seconds: 45),
      );
    });

    test('the times in it', () {
      bool holds(String range, String time) =>
          _range(range).contains(_at(time));
      expect(holds('9:00 17:30', '9:00'), isTrue);
      expect(holds('9:00 17:30', '17:30'), isFalse);
      expect(holds('9:00 17:30', '8:59'), isFalse);
      expect(holds('22:00 6:00', '23:00'), isTrue);
      expect(holds('22:00 6:00', '5:59'), isTrue);
      expect(holds('22:00 6:00', '6:00'), isFalse);
      expect(holds('22:00 6:00', '12:00'), isFalse);
      expect(holds('9:00 9:00', '9:00'), isFalse);
    });

    test('a start that passes the end takes it along', () {
      String moved(String range, String start) =>
          _text(_range(range).withStart(_at(start)));
      expect(moved('9:00 10:00', '11:00'), '11:00 12:00');
      expect(moved('9:00 10:00', '10:00'), '10:00 11:00');
      expect(moved('9:00 10:00', '9:45'), '09:45 10:00');
      expect(moved('9:00 10:00', '8:00'), '08:00 10:00');
      expect(moved('9:00 17:30', '22:00'), '22:00 06:30');
      // A night's end is on the next day, whenever it begins.
      expect(moved('22:00 6:00', '20:00'), '20:00 06:00');
      expect(moved('22:00 6:00', '6:00'), '06:00 14:00');
      expect(moved('22:00 6:00', '5:00'), '05:00 06:00');
      expect(moved('9:00 9:00', '10:00'), '10:00 09:00');
    });

    test('is equal by its times', () {
      expect(_range('9:00 17:30'), _range('9:00 17:30'));
      expect(_range('9:00 17:30').hashCode, _range('9:00 17:30').hashCode);
      expect(_range('9:00 17:30'), isNot(_range('9:00 17:00')));
    });
  });

  group('RawTimeRangeField', () {
    testWidgets('typing goes on from the start to the end', (t) async {
      await t.pumpWidget(harness(const _Host()));
      expect(drawn(t), '––:–– – ––:––');
      await t.tap(find.byType(RawTimeField).first);
      await t.pump();
      await type(t, '0900');
      expect(host(t).sent, isEmpty);
      await type(t, '-1730');
      expect(host(t).sent.last, '09:00 17:30');
      expect(host(t).sent, isNot(contains('')));
      // A cleared segment leaves no range.
      await t.sendKeyEvent(LogicalKeyboardKey.backspace);
      await t.pump();
      expect(host(t).sent.last, '');
      expect(drawn(t), '09:00 – 17:––');
    });

    testWidgets('what is round a time has its states', (t) async {
      await t.pumpWidget(harness(const _Host()));
      bool isTyped(String time) =>
          host(t).times[time]!.contains(WidgetState.focused);
      await t.tap(find.byType(RawTimeField).first);
      await t.pump();
      expect((isTyped('start'), isTyped('end')), (true, false));
      await type(t, '0900');
      expect((isTyped('start'), isTyped('end')), (false, true));
      await leave(t);
      expect((isTyped('start'), isTyped('end')), (false, false));
    });

    testWidgets('a range is pasted as people write it', (t) async {
      for (final text in [
        '9:00-17:30',
        '09:00 – 17:30',
        '9:00 — 17:30',
        '9:00～17:30',
      ]) {
        await t.pumpWidget(harness(_Host(key: ValueKey(text))));
        await t.tap(find.byType(RawTimeField).first);
        await t.pump();
        await paste(t, text);
        expect(host(t).sent.lastOrNull, '09:00 17:30', reason: text);
      }
      await t.pumpWidget(harness(const _Host(key: ValueKey(12), h24: false)));
      await t.tap(find.byType(RawTimeField).first);
      await t.pump();
      await paste(t, '9:00 AM – 5:30 PM');
      expect(host(t).sent.lastOrNull, '09:00 17:30');
    });

    testWidgets('a night pasted over a day stays as it was pasted', (t) async {
      await t.pumpWidget(harness(const _Host(value: '9:00 17:30')));
      await t.tap(find.text('09'));
      await t.pump();
      await paste(t, '22:00–06:00');
      await leave(t);
      expect(_text(host(t).value), '22:00 06:00');
    });

    testWidgets('a start past the end takes the end along once it is left', (
      t,
    ) async {
      await t.pumpWidget(harness(const _Host(value: '9:00 10:00')));
      await t.tap(find.text('09'));
      await t.pump();
      await type(t, '11');
      // The minutes may still come.
      expect(_text(host(t).value), '11:00 10:00');
      await leave(t);
      expect(_text(host(t).value), '11:00 12:00');
      expect(drawn(t), '11:00 – 12:00');
      // An end that is typed stays as it is.
      await t.tap(find.text('12'));
      await t.pump();
      await type(t, '06');
      await leave(t);
      expect(_text(host(t).value), '11:00 06:00');
    });

    testWidgets('a value of the app while it is typed in wins', (t) async {
      await t.pumpWidget(harness(const _Host(value: '9:00 10:00')));
      await t.tap(find.text('09'));
      await t.pump();
      await type(t, '11');
      host(t).set('8:00 9:00');
      await t.pump();
      await leave(t);
      expect(_text(host(t).value), '08:00 09:00');
      expect(drawn(t), '08:00 – 09:00');
    });

    testWidgets('a screen reader hears the length, and what is wrong', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(harness(const _Host(value: '9:00 17:30')));
      String hint() =>
          t.getSemantics(find.bySemanticsLabel('Working hours')).hint;
      expect(hint(), '8 hr 30 min');
      expect(find.bySemanticsLabel('Start'), findsOneWidget);
      expect(find.bySemanticsLabel('End'), findsOneWidget);
      host(t).set('22:00 6:00');
      await t.pump();
      expect(hint(), '8 hr\nnext day');
      expect(host(t).frame, isNot(contains(WidgetState.error)));
      t.takeAnnouncements();
      await t.tap(find.text('06'));
      await t.pump();
      await type(t, '22');
      expect(hint(), 'The start and the end are the same');
      expect(host(t).sent.last, '22:00 22:00');
      expect(host(t).frame, contains(WidgetState.error));
      expect(
        [for (final a in t.takeAnnouncements()) a.message],
        ['The start and the end are the same'],
      );
      handle.dispose();
    });

    testWidgets('turned off it takes nothing', (t) async {
      await t.pumpWidget(
        harness(const _Host(value: '9:00 17:30', enabled: false)),
      );
      await t.tap(find.text('09'));
      await t.pump();
      await type(t, '11');
      expect(drawn(t), '09:00 – 17:30');
      expect(host(t).frame, contains(WidgetState.disabled));
    });

    testWidgets('the end goes below the start where both have no room', (
      t,
    ) async {
      for (final direction in TextDirection.values) {
        await t.pumpWidget(
          harness(
            const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 280,
                child: _Host(value: '9:00 17:30', h24: false),
              ),
            ),
            textDirection: direction,
            textScale: 2,
          ),
        );
        expect(t.takeException(), isNull);
        expect(
          t.getTopLeft(find.text('5')).dy,
          greaterThan(t.getBottomLeft(find.text('9')).dy - 1),
          reason: '$direction',
        );
      }
    });
  });

  group('its words:', () {
    test('a length of time leaves out what is zero', () {
      final words = RawPeriodWords.forLocale(const Locale('en'));
      expect(words.durationLabel(const Duration(minutes: 510)), '8 hr 30 min');
      expect(words.durationLabel(const Duration(hours: 8)), '8 hr');
      expect(words.durationLabel(const Duration(minutes: 45)), '45 min');
      expect(words.durationLabel(Duration.zero), '0 min');
    });
    for (final language in rawPeriodTexts.keys) {
      test(language, () {
        final parts = language.split('_');
        final words = RawPeriodWords.forLocale(
          Locale(parts.first, parts.length > 1 ? parts[1] : null),
        );
        final all = {
          words.startTimeLabel,
          words.endTimeLabel,
          words.nextDayLabel,
          words.sameTimesLabel,
          words.previousYearLabel,
          words.nextYearLabel,
          for (final minutes in [1, 2, 5, 11, 45, 60, 120, 300, 660, 90, 510])
            words.durationLabel(Duration(minutes: minutes)),
        };
        expect(all, hasLength(17));
        expect(all, everyElement(allOf(isNotEmpty, isNot(contains('{')))));
      });
    }
  });

  testWidgets('a draft shows the same time twice, and gives the app null', (
    t,
  ) async {
    final sent = <String>[];
    Future<void> show(String? value) => t.pumpWidget(
      harness(
        RawTimeRangeDraft(
          value: value == null ? null : _range(value),
          onChanged: (range) => sent.add(_text(range)),
          builder: (context, range, onChanged) => GestureDetector(
            onTap: () => onChanged!(_range('9:00 9:00')),
            onLongPress: () => onChanged!(_range('9:00 10:00')),
            child: Text('now ${_text(range)}'),
          ),
        ),
      ),
    );
    await show('9:00 17:30');
    await t.tap(find.text('now 09:00 17:30'));
    await t.pump();
    expect(find.text('now 09:00 09:00'), findsOneWidget);
    expect(sent, ['']);
    // The app keeps what it was given, and both times stay to be seen.
    await show(null);
    expect(find.text('now 09:00 09:00'), findsOneWidget);
    await t.longPress(find.text('now 09:00 09:00'));
    await t.pump();
    expect(sent, ['', '09:00 10:00']);
    // Another range from the app is shown.
    await show('22:00 6:00');
    expect(find.text('now 22:00 06:00'), findsOneWidget);
  });

  testWidgets('diagnostics name what the field was given', (t) async {
    await t.pumpWidget(harness(const _Host(value: '9:00 17:30')));
    final properties = DiagnosticPropertiesBuilder();
    t
        .widget<RawTimeRangeField>(find.byType(RawTimeRangeField))
        .debugFillProperties(properties);
    expect([
      for (final p in properties.properties)
        if (!p.isFiltered(DiagnosticLevel.info)) p.name,
    ], containsAll(['value', 'semanticLabel', 'alwaysUse24HourFormat']));
  });
}
