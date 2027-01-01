/// Fluent's date controls: the date picker (empty, chosen, filled,
/// underline, in a field, disabled) opening its calendar, and the month
/// calendar on its own (today, a chosen day, marked days, a bounded
/// range, a report-only month), each live.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

final _today = DateTime(2026, 11, 4);

final _meetings = {
  DateTime(2026, 11, 2),
  DateTime(2026, 11, 4),
  DateTime(2026, 11, 12),
  DateTime(2026, 11, 19),
  DateTime(2026, 11, 26),
};

Widget kitDateDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Date',
  sections: [
    kitSection('Date picker', children: [kitSpecimenDatePicker()]),
    kitSection(
      'Date picker, in a field',
      children: [
        _Live<DateTime?>(
          null,
          (v, set) => Fluent2FormField(
            labelText: 'Launch date',
            required: true,
            helperText: 'The launch deck goes out the day before.',
            validationMessage: v == null ? 'Choose a launch date.' : null,
            child: Fluent2DatePicker(
              value: v,
              today: _today,
              firstDate: _today,
              onChanged: set,
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'A month, a quarter and a week',
      children: [
        for (final (label, unit) in [
          ('Invoice month', RawCalendarUnit.month),
          ('Report for', RawCalendarUnit.quarter),
          ('Timesheet week', RawCalendarUnit.week),
        ])
          _Live<DateTime?>(
            _today,
            (v, set) => Fluent2DatePicker(
              semanticLabel: label,
              value: v,
              unit: unit,
              today: _today,
              firstDayOfWeek: DateTime.monday,
              onChanged: set,
            ),
          ),
      ],
    ),
    kitSection('Date and time picker', children: [kitSpecimenDateTime()]),
    kitSection('Calendar', children: [kitSpecimenCalendar()]),
    kitSection(
      'Calendar for a month, a week and several days',
      children: [
        Wrap(
          spacing: Fluent2Spacing.xxl,
          runSpacing: Fluent2Spacing.xxl,
          children: [
            for (final unit in [RawCalendarUnit.month, RawCalendarUnit.week])
              _Live<DateTime?>(
                DateTime(2026, 9, 14),
                (v, set) => Fluent2Calendar(
                  value: v,
                  unit: unit,
                  today: _today,
                  firstDayOfWeek: DateTime.monday,
                  onChanged: set,
                ),
              ),
            _Live<Set<DateTime>>(
              _meetings,
              (v, set) => Fluent2Calendar.multiple(
                days: v,
                today: _today,
                onDaysChanged: set,
              ),
            ),
          ],
        ),
      ],
    ),
    kitSection(
      'Calendar, from today to the month\'s end, report-only',
      children: [
        Wrap(
          spacing: Fluent2Spacing.xxl,
          runSpacing: Fluent2Spacing.xxl,
          children: [
            _Live<DateTime?>(
              null,
              (v, set) => Fluent2Calendar(
                value: v,
                today: _today,
                firstDate: _today,
                lastDate: DateTime(2026, 11, 30),
                onChanged: set,
              ),
            ),
            Fluent2Calendar(
              value: null,
              today: _today,
              marks: _meetings,
              showAdjacent: false,
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget kitSpecimenDatePicker() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.m,
  children: [
    _Live<DateTime?>(
      null,
      (v, set) => Fluent2DatePicker(
        semanticLabel: 'Due date',
        value: v,
        today: _today,
        onChanged: set,
      ),
    ),
    _Live<DateTime?>(
      DateTime(2026, 11, 12),
      (v, set) => Fluent2DatePicker(
        semanticLabel: 'Review date',
        value: v,
        today: _today,
        appearance: Fluent2InputAppearance.filledDarker,
        onChanged: set,
      ),
    ),
    Fluent2DatePicker(
      semanticLabel: 'Archived on',
      value: DateTime(2026, 10, 30),
      onChanged: null,
    ),
  ],
);

Widget kitSpecimenDateTime() => _Live<DateTime?>(
  DateTime(2026, 11, 26, 9, 30),
  (v, set) => Fluent2FormField(
    labelText: 'Call starts',
    required: true,
    helperText: 'Calls last 30 minutes.',
    validationMessage: v == null ? 'Choose when the call starts.' : null,
    child: Fluent2DateTimePicker(
      value: v,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      today: _today,
      onChanged: set,
    ),
  ),
);

Widget kitSpecimenCalendar() => _Live<DateTime?>(
  DateTime(2026, 11, 12),
  (v, set) => Fluent2Calendar(
    value: v,
    today: _today,
    marks: _meetings,
    onChanged: set,
  ),
);
