// RawDateTimePicker and RawDateTimeField: a draft committed once, the
// keyboard through the calendar and the time, Escape, the joined field.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawDateTimePickerDetails? _picker;
Set<WidgetState>? _frame;

RawDateSegmentType? _focusedSegment;

Widget _segment(BuildContext context, RawDateSegmentDetails s) {
  if (s.states.contains(WidgetState.focused)) _focusedSegment = s.type;
  return Text(s.text, key: ValueKey(s.type));
}

Widget _pickerHost({
  Key? key,
  DateTime? initialValue,
  RawTimeOfDay? initialTime,
  required ValueChanged<DateTime> onCommit,
  VoidCallback? onCancel,
}) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: 360,
    child: RawDateTimePicker(
      key: key,
      initialValue: initialValue,
      initialTime: initialTime,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      currentDate: DateTime(2026, 12, 10),
      onCommit: onCommit,
      onCancel: onCancel,
      builder: (context, picker) {
        _picker = picker;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RawCalendarDatePicker(
              controller: picker.calendar,
              autofocus: true,
              dayBuilder: (context, day, states) => SizedBox(
                width: 40,
                height: 40,
                child: Center(child: Text('${day.date.day}')),
              ),
            ),
            RawTimeField(
              value: picker.time,
              onChanged: picker.onTimeChanged,
              onEditingComplete: picker.commit,
              alwaysUse24HourFormat: true,
              segmentBuilder: _segment,
            ),
          ],
        );
      },
    ),
  ),
);

Future<void> _type(WidgetTester tester, String digits) async {
  for (final c in digits.split('')) {
    await tester.sendKeyEvent(
      LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(c)),
      character: c,
    );
    await tester.pump();
  }
}

class _Field extends StatefulWidget {
  const _Field({
    super.key,
    this.value,
    this.firstDate,
    this.enabled = true,
    this.width,
    this.runSpacing = 0,
    this.padding = EdgeInsets.zero,
  });

  final DateTime? value;
  final DateTime? firstDate;
  final bool enabled;
  final double? width;
  final double runSpacing;
  final EdgeInsets padding;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late DateTime? value = widget.value;
  final List<DateTime?> sent = [];

  void set(DateTime? next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: widget.width,
      child: RawDateTimeField(
        value: value,
        semanticLabel: 'Starts',
        runSpacing: widget.runSpacing,
        firstDate: widget.firstDate,
        alwaysUse24HourFormat: true,
        onChanged: widget.enabled
            ? (next) => setState(() {
                sent.add(next);
                value = next;
              })
            : null,
        segmentBuilder: _segment,
        frameBuilder: (context, states, segments) {
          _frame = states;
          return Padding(padding: widget.padding, child: segments);
        },
      ),
    ),
  );
}

_FieldState _field(WidgetTester tester) =>
    tester.state<_FieldState>(find.byType(_Field));

void main() {
  group('RawDateTimePicker', () {
    testWidgets('a day and a time change only the draft; commit sends one '
        'value', (tester) async {
      final committed = <DateTime>[];
      await tester.pumpWidget(
        harness(
          _pickerHost(
            initialValue: DateTime(2026, 12, 10, 9, 30),
            onCommit: committed.add,
          ),
        ),
      );
      expect(_picker!.value, DateTime(2026, 12, 10, 9, 30));
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(_picker!.value, DateTime(2026, 12, 17, 9, 30));
      expect(committed, isEmpty);
      _picker!.commit!();
      expect(committed, [DateTime(2026, 12, 17, 9, 30)]);
    });

    testWidgets('a fresh draft: no commit until a day and a time; the '
        'initial time fills the time', (tester) async {
      final committed = <DateTime>[];
      await tester.pumpWidget(harness(_pickerHost(onCommit: committed.add)));
      expect(_picker!.canCommit, isFalse);
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(_picker!.canCommit, isFalse);
      await tester.pumpWidget(
        harness(
          _pickerHost(
            key: const ValueKey('fresh'),
            initialTime: const RawTimeOfDay(hour: 9, minute: 0),
            onCommit: committed.add,
          ),
        ),
      );
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(_picker!.value, DateTime(2026, 12, 17, 9));
    });

    testWidgets('keyboard: the grid, then Tab into the time; Enter in the '
        'time commits', (tester) async {
      final committed = <DateTime>[];
      await tester.pumpWidget(
        harness(
          _pickerHost(
            initialValue: DateTime(2026, 12, 10, 9, 30),
            onCommit: committed.add,
          ),
        ),
      );
      await tester.pump();
      // The arrows move the day; Enter picks it.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_picker!.value, DateTime(2026, 12, 11, 9, 30));
      // Tab goes on to the time's hour; type 14:45.
      final before = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNot(before));
      await _type(tester, '1445');
      expect(_picker!.value, DateTime(2026, 12, 11, 14, 45));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(committed, [DateTime(2026, 12, 11, 14, 45)]);
    });

    testWidgets('Escape cancels; without onCancel it goes on to the popup', (
      tester,
    ) async {
      var cancelled = 0;
      await tester.pumpWidget(
        harness(
          _pickerHost(
            initialValue: DateTime(2026, 12, 10, 9, 30),
            onCommit: (_) {},
            onCancel: () => cancelled++,
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(cancelled, 1);
      _picker!.cancel();
      expect(cancelled, 2);
      var outer = 0;
      await tester.pumpWidget(
        harness(
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () => outer++,
            },
            child: _pickerHost(
              key: const ValueKey('no cancel'),
              initialValue: DateTime(2026, 12, 10, 9, 30),
              onCommit: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(outer, 1);
    });

    testWidgets('right to left and 200% text: it lays out', (tester) async {
      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            child: _pickerHost(
              initialValue: DateTime(2026, 12, 10, 9, 30),
              onCommit: (_) {},
            ),
          ),
          textDirection: TextDirection.rtl,
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('30'), findsWidgets);
    });
  });

  group('RawDateTimeField', () {
    testWidgets('typing the day then the time sends one value; clearing a '
        'segment sends null and keeps the rest', (tester) async {
      await tester.pumpWidget(harness(const _Field()));
      await tester.tap(find.byType(RawDateField));
      await tester.pump();
      await _type(tester, '12102026');
      expect(_field(tester).sent, isEmpty);
      // Tab from the year goes on to the hour.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await _type(tester, '0930');
      // Each segment's digit sends, as a time field's do.
      expect(_field(tester).sent.last, DateTime(2026, 12, 10, 9, 30));
      expect(_field(tester).sent, isNot(contains(null)));
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(_field(tester).sent.last, isNull);
      // The day is still typed.
      expect(find.text('2026'), findsOneWidget);
      await _type(tester, '5');
      expect(_field(tester).sent.last, DateTime(2026, 12, 10, 9, 5));
    });

    testWidgets('a value from the app fills both parts', (tester) async {
      await tester.pumpWidget(
        harness(_Field(value: DateTime(2026, 3, 4, 17, 5))),
      );
      expect(find.text('17'), findsOneWidget);
      expect(find.text('05'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
      // Also one that comes before anything is typed.
      _field(tester).set(DateTime(2027, 3, 4, 18, 5));
      await tester.pump();
      expect(find.text('18'), findsOneWidget);
      expect(find.text('2027'), findsOneWidget);
    });

    testWidgets('one frame: focused while either part has the focus; error '
        'out of range and in a field in error; disabled', (tester) async {
      await tester.pumpWidget(
        harness(
          _Field(value: DateTime(2025, 3, 4, 17, 5), firstDate: DateTime(2026)),
        ),
      );
      expect(_frame, contains(WidgetState.error));
      expect(_frame, isNot(contains(WidgetState.focused)));
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(_frame, contains(WidgetState.focused));
      await tester.pumpWidget(
        harness(
          RawInputDecorator(
            errorText: 'Pick a later time',
            builder: (context, parts) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [parts.control, ?parts.error],
            ),
            child: _Field(value: DateTime(2026, 3, 4, 17, 5)),
          ),
        ),
      );
      expect(_frame, contains(WidgetState.error));
      await tester.pumpWidget(harness(const _Field(enabled: false)));
      expect(_frame, contains(WidgetState.disabled));
    });

    testWidgets('a press on the frame beside the day and the time goes to the '
        'nearest, or to the first empty one', (tester) async {
      Future<RawDateSegmentType> press(Offset Function(Rect field) from) async {
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
        await tester.tapAt(from(tester.getRect(find.byType(RawDateTimeField))));
        await tester.pump();
        return RawDateSegmentType.values.firstWhere(
          (type) => find
              .byKey(ValueKey(type))
              .evaluate()
              .any((part) => Focus.of(part).hasPrimaryFocus),
        );
      }

      for (final dir in TextDirection.values) {
        Widget field(DateTime? value) => harness(
          _Field(
            key: ValueKey(value),
            value: value,
            padding: const EdgeInsets.all(20),
          ),
          textDirection: dir,
        );
        await tester.pumpWidget(field(DateTime(2026, 3, 4, 17, 5)));
        final day = tester.getRect(find.byType(RawDateField));
        final time = tester.getRect(find.byType(RawTimeField));
        expect(
          await press((field) => Offset(day.left + 2, field.bottom - 4)),
          RawDateSegmentType.month,
          reason: '$dir: under the month',
        );
        expect(
          await press((field) => Offset(time.right - 2, field.bottom - 4)),
          RawDateSegmentType.minute,
          reason: '$dir: under the minutes',
        );
        expect(
          await press((field) => Offset(time.left + 2, field.top + 4)),
          RawDateSegmentType.hour,
          reason: '$dir: over the hour',
        );
        expect(
          await press((field) => Offset(day.right - 2, field.top + 4)),
          RawDateSegmentType.year,
          reason: '$dir: over the year',
        );
        await tester.pumpWidget(field(null));
        expect(
          await press((field) => Offset(time.right - 2, field.bottom - 4)),
          RawDateSegmentType.month,
          reason: '$dir: nothing typed yet',
        );
      }
    });

    testWidgets('a screen reader hears one node named for the field', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(_Field(value: DateTime(2026, 3, 4, 17, 5))),
      );
      expect(find.bySemanticsLabel('Starts'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('right to left and 200% text: it lays out', (tester) async {
      await tester.pumpWidget(
        harness(
          _Field(value: DateTime(2026, 3, 4, 17, 5)),
          textDirection: TextDirection.rtl,
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('too narrow for both parts, at 200% text: the time moves '
        'under the day instead of overflowing', (tester) async {
      Rect at(RawDateSegmentType type) =>
          tester.getRect(find.byKey(ValueKey(type)));
      for (final dir in TextDirection.values) {
        await tester.pumpWidget(
          harness(
            _Field(
              value: DateTime(2026, 3, 4, 17, 5),
              width: 280,
              runSpacing: 4,
            ),
            textDirection: dir,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull, reason: '$dir');
        final day = at(RawDateSegmentType.year);
        final hour = at(RawDateSegmentType.hour);
        expect(hour.top, greaterThanOrEqualTo(day.bottom + 4), reason: '$dir');
        final field = tester.getRect(find.byType(RawDateTimeField));
        expect(hour.right, lessThanOrEqualTo(field.right), reason: '$dir');
        expect(hour.left, greaterThanOrEqualTo(field.left), reason: '$dir');
      }
    });

    testWidgets('too narrow for the day itself, at 200% text: the day breaks '
        'after a separator, in reading and focus order', (tester) async {
      Rect at(RawDateSegmentType type) =>
          tester.getRect(find.byKey(ValueKey(type)));
      for (final dir in TextDirection.values) {
        await tester.pumpWidget(
          harness(
            _Field(value: DateTime(2026, 3, 4, 17, 5), width: 160),
            textDirection: dir,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull, reason: '$dir');
        final field = tester.getRect(find.byType(RawDateTimeField));
        for (final type in [
          RawDateSegmentType.month,
          RawDateSegmentType.day,
          RawDateSegmentType.year,
          RawDateSegmentType.hour,
          RawDateSegmentType.minute,
        ]) {
          expect(
            at(type).left,
            greaterThanOrEqualTo(field.left),
            reason: '$dir $type',
          );
          expect(
            at(type).right,
            lessThanOrEqualTo(field.right),
            reason: '$dir $type',
          );
        }
        final month = at(RawDateSegmentType.month);
        final year = at(RawDateSegmentType.year);
        expect(year.top, greaterThanOrEqualTo(month.bottom), reason: '$dir');
        expect(
          at(RawDateSegmentType.hour).top,
          greaterThanOrEqualTo(year.bottom),
          reason: '$dir',
        );
        // Tab still walks month, day, year, then the time.
        await tester.tap(find.byKey(const ValueKey(RawDateSegmentType.month)));
        await tester.pump();
        final walked = [_focusedSegment];
        for (var i = 0; i < 4; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          walked.add(_focusedSegment);
        }
        expect(walked, [
          RawDateSegmentType.month,
          RawDateSegmentType.day,
          RawDateSegmentType.year,
          RawDateSegmentType.hour,
          RawDateSegmentType.minute,
        ], reason: '$dir');
      }
    });

    testWidgets('with no width limit (in a Row), the field keeps one line', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Row(children: [_Field(value: DateTime(2026, 3, 4, 17, 5))]),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      final month = tester.getRect(
        find.byKey(const ValueKey(RawDateSegmentType.month)),
      );
      final hour = tester.getRect(
        find.byKey(const ValueKey(RawDateSegmentType.hour)),
      );
      expect(hour.center.dy, closeTo(month.center.dy, 0.01));
    });

    testWidgets('with room for both, the time stays on the day\'s line', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(_Field(value: DateTime(2026, 3, 4, 17, 5), width: 400)),
      );
      final day = tester.getRect(
        find.byKey(const ValueKey(RawDateSegmentType.year)),
      );
      final hour = tester.getRect(
        find.byKey(const ValueKey(RawDateSegmentType.hour)),
      );
      expect(hour.center.dy, closeTo(day.center.dy, 0.01));
      expect(hour.left, greaterThan(day.right));
    });
  });
}
