import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'common.dart';
import 'date_parts.dart';
import 'field.dart';
import 'pane.dart';
import 'time_field.dart';

/// A field for a date, and for a time where it is needed, with a button that
/// opens a calendar. With another [unit] it is for a whole week, month, quarter or
/// year.
///
/// ```dart
/// MacOs9DatePicker(
///   labelText: 'Call starts:',
///   value: starts,
///   firstDate: DateTime(2027),
///   lastDate: DateTime(2027, 12, 31),
///   showTime: true,
///   onChanged: (next) => setState(() => starts = next ?? starts),
/// )
/// ```
///
/// For a date that the user knows by heart, such as a birthday, a
/// [MacOs9DateField] is enough.
///
/// {@category Forms}
class MacOs9DatePicker extends StatelessWidget {
  /// A date picker with [value].
  const MacOs9DatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.unit = RawCalendarUnit.day,
    required this.firstDate,
    required this.lastDate,
    this.showTime = false,
    this.alwaysUse24HourFormat,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  }) : assert(
         !showTime || unit == RawCalendarUnit.day,
         'Only a day has a time.',
       );

  /// The date, with its time where [showTime] is true; null for none.
  final DateTime? value;

  /// Called with the new date, with another [unit] its first day, or with null when
  /// a part of it is cleared; null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// As [MacOs9Calendar.unit]. Only a day and a month can be typed.
  final RawCalendarUnit unit;

  /// The first date that can be chosen.
  final DateTime firstDate;

  /// The last date that can be chosen.
  final DateTime lastDate;

  /// Whether the time is chosen too.
  final bool showTime;

  /// Whether the hours go from 0 to 23; null for what the device and the
  /// language use.
  final bool? alwaysUse24HourFormat;

  /// The day that is marked as today; null for the device's date.
  final DateTime? currentDate;

  /// As [MacOs9Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [MacOs9Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen in the calendar; null for every day. With another
  /// [unit] it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The label before it.
  final String? labelText;

  /// What helps to fill it in, in small letters under the field.
  final String? helperText;

  /// What is wrong with the date, in red under the field.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  final MacOs9Style? style;

  /// The calendar's style, over [MacOs9ThemeData.calendarStyle].
  final MacOs9Style? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final grid = MacOs9Grid.of(context);
    final change = onChanged, when = value;
    final parts = MacOs9DateParts([
      style,
      MacOs9Theme.of(context).textFieldStyle,
    ], enabled: change != null);
    DateTime at(DateTime day, MacOs9TimeOfDay time) =>
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    void takeDay(DateTime? day) => change?.call(
      day == null || !showTime || when == null
          ? day
          : at(day, MacOs9TimeOfDay.fromDateTime(when)),
    );
    final time = when == null ? null : MacOs9TimeOfDay.fromDateTime(when);
    final takeTime = change == null
        ? null
        : (MacOs9TimeOfDay? next) {
            if (next == null) return;
            change(at(when ?? currentDate ?? DateTime.now(), next));
          };
    final days = RawDateField(
      showDay: unit == RawCalendarUnit.day,
      value: when,
      onChanged: change == null ? null : takeDay,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      semanticLabel: semanticLabel ?? labelText,
      frameBuilder: MacOs9DateParts.bare,
      literalBuilder: parts.literal,
      segmentBuilder: parts.segment,
    );
    return MacOs9Field(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      child: _field(
        context,
        unit,
        parts: parts,
        isError: errorText != null,
        words: when == null
            ? null
            : RawPeriodWords.of(context)
                  .dateLabel(when, unit: unit, firstWeekday: firstWeekday),
        semanticLabel: semanticLabel ?? labelText,
        style: style,
        calendar: (context, close) {
          final calendar = MacOs9Calendar(
            selectedDate: when,
            unit: unit,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
            autofocus: true,
            style: calendarStyle,
            onDateChanged: (day) {
              if (!showTime) close();
              takeDay(day);
            },
          );
          if (!showTime) return calendar;
          return MacOs9Pane(
            layers: const [],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: grid.size(10),
              children: [
                calendar,
                SizedBox(
                  width: grid.size(
                    // With a finger the arrows take 80 of it.
                    (MacOs9Theme.isTouched(context) ? 80 : 0) +
                        130 *
                            macOs9TimesOf(
                              context,
                              MacOs9Theme.of(context).textTheme.body,
                            ),
                  ),
                  child: MacOs9TimeField(
                    semanticLabel: words.timePickerInputHelpText,
                    value: time,
                    alwaysUse24HourFormat: alwaysUse24HourFormat,
                    onChanged: takeTime,
                  ),
                ),
              ],
            ),
          );
        },
        child: !showTime
            ? days
            : RawWrap(
                spacing: grid.size(10),
                children: [
                  days,
                  RawTimeField(
                    value: time,
                    onChanged: takeTime,
                    alwaysUse24HourFormat:
                        alwaysUse24HourFormat ??
                        MediaQuery.alwaysUse24HourFormatOf(context),
                    semanticLabel: words.timePickerInputHelpText,
                    frameBuilder: MacOs9DateParts.bare,
                    literalBuilder: parts.literal,
                    segmentBuilder: parts.segment,
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(FlagProperty('showTime', value: showTime, ifTrue: 'with a time'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A field for the first and the last date of a range, with a button that opens
/// a calendar. With another [unit] it is for whole weeks, months, quarters or
/// years.
///
/// ```dart
/// MacOs9DateRangePicker(
///   labelText: 'Stay:',
///   value: stay,
///   firstDate: DateTime(2027),
///   lastDate: DateTime(2027, 12, 31),
///   onChanged: (range) => setState(() => stay = range),
/// )
/// ```
///
/// {@category Forms}
class MacOs9DateRangePicker extends StatefulWidget {
  /// A date range picker with [value].
  const MacOs9DateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.unit = RawCalendarUnit.day,
    required this.firstDate,
    required this.lastDate,
    this.namedRanges = const [],
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The range; null for none.
  final MacOs9DateRange? value;

  /// Called with the new range once it has both dates; null disables the field.
  final ValueChanged<MacOs9DateRange>? onChanged;

  /// As [MacOs9Calendar.unit]. Only a day and a month can be typed.
  final RawCalendarUnit unit;

  /// The first date that can be chosen.
  final DateTime firstDate;

  /// The last date that can be chosen.
  final DateTime lastDate;

  /// Ranges that the user chooses by their name, such as the last 7 days.
  final List<RawNamedDateRange> namedRanges;

  /// The day that is marked as today; null for the device's date.
  final DateTime? currentDate;

  /// As [MacOs9Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [MacOs9Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen in the calendar; null for every day. With another
  /// [unit] it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The label before it.
  final String? labelText;

  /// What helps to fill it in, in small letters under the field.
  final String? helperText;

  /// What is wrong with the range, in red under the field.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  final MacOs9Style? style;

  /// The calendar's style, over [MacOs9ThemeData.calendarStyle].
  final MacOs9Style? calendarStyle;

  @override
  State<MacOs9DateRangePicker> createState() => _MacOs9DateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MacOs9DateRange>('value', value))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _MacOs9DateRangePickerState extends State<MacOs9DateRangePicker> {
  late DateTime? _start = widget.value?.start, _end = widget.value?.end;

  @override
  void didUpdateWidget(MacOs9DateRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    _start = widget.value?.start;
    _end = widget.value?.end;
  }

  void _typed(DateTime? start, DateTime? end) {
    setState(() {
      _start = start;
      _end = end;
    });
    if (start == null || end == null || end.isBefore(start)) return;
    widget.onChanged?.call(MacOs9DateRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final grid = MacOs9Grid.of(context);
    final change = widget.onChanged;
    final range = widget.value;
    final isMonths = widget.unit == RawCalendarUnit.month;
    final parts = MacOs9DateParts([
      widget.style,
      MacOs9Theme.of(context).textFieldStyle,
    ], enabled: change != null);
    Widget days({required bool isStart}) => RawDateField(
      showDay: !isMonths,
      value: isStart ? _start : _end,
      onChanged: change == null
          ? null
          : (day) => isStart
                ? _typed(day, _end)
                : _typed(
                    _start,
                    // A month goes to its last day.
                    isMonths && day != null
                        ? DateTime(day.year, day.month + 1, 0)
                        : day,
                  ),
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      semanticLabel: isStart
          ? words.dateRangeStartLabel
          : words.dateRangeEndLabel,
      frameBuilder: MacOs9DateParts.bare,
      literalBuilder: parts.literal,
      segmentBuilder: parts.segment,
    );
    return MacOs9Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: change != null,
      child: _field(
        context,
        widget.unit,
        parts: parts,
        isError: widget.errorText != null,
        words: range == null
            ? null
            : RawPeriodWords.of(context).rangeLabel(
                RawDateRange(range.start, range.end),
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
              ),
        semanticLabel: widget.semanticLabel ?? widget.labelText,
        style: widget.style,
        calendar: (context, close) => MacOs9Calendar.range(
          selectedRange: widget.value,
          unit: widget.unit,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          selectableDayPredicate: widget.selectableDayPredicate,
          namedRanges: widget.namedRanges,
          autofocus: true,
          style: widget.calendarStyle,
          onRangeChanged: (range) {
            close();
            change?.call(range);
          },
        ),
        child: Semantics(
          container: widget.semanticLabel != null,
          explicitChildNodes: widget.semanticLabel != null,
          label: widget.semanticLabel,
          child: RawWrap(
            spacing: grid.size(5),
            children: [
              days(isStart: true),
              parts.literal(context, '–'),
              days(isStart: false),
            ],
          ),
        ),
      ),
    );
  }
}

// The field: [child] where its parts can be typed, and else a button.
Widget _field(
  BuildContext context,
  RawCalendarUnit unit, {
  required MacOs9DateParts parts,
  required bool isError,
  required String? words,
  required String? semanticLabel,
  required MacOs9Style? style,
  required Widget Function(BuildContext context, VoidCallback close) calendar,
  required Widget child,
}) => unit == RawCalendarUnit.day || unit == RawCalendarUnit.month
    ? MacOs9CalendarField(
        parts: parts,
        isError: isError,
        calendar: calendar,
        child: child,
      )
    : MacOs9CalendarField.button(
        parts: parts,
        isError: isError,
        words: words,
        semanticLabel: semanticLabel,
        styles: [style, MacOs9Theme.of(context).selectStyle],
        calendar: calendar,
      );
