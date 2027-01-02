import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'calendar.dart';
import 'calendar_field.dart';
import 'common.dart';
import 'date_field.dart';
import 'field.dart';
import 'month.dart';
import 'time_field.dart';

/// A field for a date, or with [showTime] for a date and a time, with a button
/// that opens a calendar. With another [unit] it is for a whole week, month,
/// quarter or year.
///
/// With a mouse and a keyboard a day, a month and a year can be typed or
/// changed with the arrow keys. For a date alone it is a [Win95DateField].
///
/// ```dart
/// Win95DatePicker(
///   labelText: 'Leaves:',
///   showTime: true,
///   value: leaves,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027, 12, 31),
///   onChanged: (when) => setState(() => leaves = when),
/// )
/// ```
///
/// {@category Forms}
class Win95DatePicker extends StatefulWidget {
  /// A field for a day between [firstDate] and [lastDate].
  const Win95DatePicker({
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

  /// The day, with [showTime] also the time of that day; null for none. With
  /// another [unit] a day in it.
  final DateTime? value;

  /// Called with the new value, with another [unit] its first day, or with null
  /// when a part of the date is cleared; null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// As [Win95Calendar.unit].
  final RawCalendarUnit unit;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Whether it has a time, too.
  final bool showTime;

  /// Whether the time has 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// The day with a red ring in the calendar; null for the device's date.
  final DateTime? currentDate;

  /// As [Win95Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [Win95Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen in the calendar; null allows all. With another
  /// [unit] it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The label above it.
  final String? labelText;

  /// A hint below it.
  final String? helperText;

  /// What is wrong, below it in the place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if it has no label.
  final String? semanticLabel;

  /// The style of the field, over [Win95ThemeData.selectStyle].
  final Win95Style? style;

  /// The style of the calendar, over [Win95ThemeData.calendarStyle].
  final Win95Style? calendarStyle;

  @override
  State<Win95DatePicker> createState() => _Win95DatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95DatePickerState extends State<Win95DatePicker> {
  // The value as the calendar opened: Escape brings it back.
  DateTime? _before;

  void _takeDay(DateTime? day) {
    final value = widget.value;
    widget.onChanged?.call(
      day == null || value == null
          ? day
          : DateTime(day.year, day.month, day.day, value.hour, value.minute),
    );
  }

  void _takeTime(RawTimeOfDay? time) {
    if (time == null) return;
    final day = widget.value ?? widget.currentDate ?? DateTime.now();
    widget.onChanged?.call(
      DateTime(day.year, day.month, day.day, time.hour, time.minute),
    );
  }

  // A week, a month, a quarter or a year. Only a month is typed.
  Widget _period(BuildContext context) {
    final Win95DatePicker(:value, :onChanged, :unit) = widget;
    final enabled = onChanged != null;
    final name =
        widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText);
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      child: Win95CalendarField(
        enabled: enabled,
        words: value == null
            ? null
            : RawPeriodWords.of(
                context,
              ).dateLabel(value, unit: unit, firstWeekday: widget.firstWeekday),
        semanticLabel: name,
        layers: [widget.style, Win95Theme.of(context).selectStyle],
        onOpened: () => _before = widget.value,
        onEscape: () {
          if (widget.value != _before) widget.onChanged?.call(_before);
        },
        listBuilder: (context, close) => Win95ChoosingMonth(
          selected: widget.value,
          unit: unit,
          isList: true,
          autofocus: true,
          onMoved: widget.onChanged,
          onPicked: (first) {
            close();
            widget.onChanged?.call(first as DateTime);
          },
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          selectableDayPredicate: widget.selectableDayPredicate,
          style: widget.calendarStyle,
        ),
        builder: unit != RawCalendarUnit.month
            ? null
            : (context, parts) => RawDateField(
                showDay: false,
                value: value,
                onChanged: onChanged,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                currentDate: widget.currentDate,
                semanticLabel: name,
                literalBuilder: parts.literal,
                segmentBuilder: parts.tightSegment,
                frameBuilder: parts.frame,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Win95DatePicker(:value, :onChanged) = widget;
    if (widget.unit != RawCalendarUnit.day) return _period(context);
    if (!widget.showTime) {
      return Win95DateField(
        value: value,
        onChanged: onChanged,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        currentDate: widget.currentDate,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        selectableDayPredicate: widget.selectableDayPredicate,
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        semanticLabel: widget.semanticLabel,
        style: widget.style,
        calendarStyle: widget.calendarStyle,
      );
    }
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final time = value == null ? null : RawTimeOfDay.fromDateTime(value);
    final has24Hours =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      child: Win95CalendarField(
        enabled: enabled,
        words: value == null
            ? null
            : '${words.formatMediumDate(value)}, '
                  '${words.formatTimeOfDay(time!, alwaysUse24HourFormat: has24Hours)}',
        semanticLabel:
            widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText),
        layers: [widget.style, Win95Theme.of(context).selectStyle],
        onOpened: () => _before = widget.value,
        onEscape: () {
          if (widget.value != _before) widget.onChanged?.call(_before);
        },
        listBuilder: (context, close) {
          final parts = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Win95ChoosingMonth(
                selected: widget.value,
                isList: true,
                autofocus: true,
                onMoved: _takeDay,
                onPicked: (day) => _takeDay(day as DateTime),
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                currentDate: widget.currentDate,
                firstWeekday: widget.firstWeekday,
                showWeekNumbers: widget.showWeekNumbers,
                selectableDayPredicate: widget.selectableDayPredicate,
                style: widget.calendarStyle,
              ),
              _TimeBelow(
                child: Win95TimeField(
                  semanticLabel: words.timePickerInputHelpText,
                  value: widget.value == null
                      ? null
                      : RawTimeOfDay.fromDateTime(widget.value!),
                  alwaysUse24HourFormat: has24Hours,
                  onChanged: _takeTime,
                ),
              ),
            ],
          );
          // For a finger the month is as wide as it can be.
          return Win95Theme.isTouched(context)
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Win95Grid.of(context).size(win95MonthMaxWidth),
                  ),
                  child: parts,
                )
              : IntrinsicWidth(child: parts);
        },
        builder: (context, parts) => parts.frame(
          context,
          const {},
          RawWrap(
            spacing: Win95Grid.of(context).size(8),
            children: [
              RawDateField(
                value: value,
                onChanged: enabled ? _takeDay : null,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                currentDate: widget.currentDate,
                semanticLabel:
                    widget.semanticLabel ??
                    Win95AccessWords.plain(widget.labelText),
                frameBuilder: Win95DateParts.bare,
                literalBuilder: parts.literal,
                segmentBuilder: parts.segment,
              ),
              RawTimeField(
                value: time,
                onChanged: enabled ? _takeTime : null,
                alwaysUse24HourFormat: has24Hours,
                semanticLabel: words.timePickerInputHelpText,
                frameBuilder: Win95DateParts.bare,
                literalBuilder: parts.literal,
                segmentBuilder: parts.segment,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The time under the days, on the grey of a window.
class _TimeBelow extends StatelessWidget {
  const _TimeBelow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.face)
        ..rect(0, 0, canvas.width, 1, c.listFrame),
      child: win95Padding(context, child, start: 4, top: 5, end: 4, bottom: 4),
    );
  }
}

/// A field for a first and a last day, with a button that opens a calendar. With
/// another [unit] it is for whole weeks, months, quarters or years.
///
/// With a mouse and a keyboard days and months can be typed, too.
///
/// ```dart
/// Win95DateRangePicker(
///   labelText: 'Away:',
///   value: away,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027, 12, 31),
///   namedRanges: const [RawNamedDateRange.thisWeek()],
///   onChanged: (range) => setState(() => away = range),
/// )
/// ```
///
/// {@category Forms}
class Win95DateRangePicker extends StatefulWidget {
  /// A field for days between [firstDate] and [lastDate].
  const Win95DateRangePicker({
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

  /// The days; null for none.
  final Win95DateRange? value;

  /// Called with the new days; null disables the field.
  final ValueChanged<Win95DateRange>? onChanged;

  /// As [Win95Calendar.unit].
  final RawCalendarUnit unit;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// As [Win95Calendar.namedRanges].
  final List<RawNamedDateRange> namedRanges;

  /// The day with a red ring in the calendar; null for the device's date.
  final DateTime? currentDate;

  /// As [Win95Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [Win95Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen in the calendar; null allows all. With another
  /// [unit] it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The label above it.
  final String? labelText;

  /// A hint below it.
  final String? helperText;

  /// What is wrong, below it in the place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if it has no label.
  final String? semanticLabel;

  /// The style of the field, over [Win95ThemeData.selectStyle].
  final Win95Style? style;

  /// The style of the calendar, over [Win95ThemeData.calendarStyle].
  final Win95Style? calendarStyle;

  @override
  State<Win95DateRangePicker> createState() => _Win95DateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Win95DateRange>('value', value))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Win95DateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95DateRangePickerState extends State<Win95DateRangePicker> {
  // What the two dates show: one of them may be missing, or the last one before
  // the first, while the user types.
  late DateTime? _start = widget.value?.start, _end = widget.value?.end;

  @override
  void didUpdateWidget(Win95DateRangePicker old) {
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
    widget.onChanged?.call(Win95DateRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final Win95DateRangePicker(value: range, :onChanged, :unit) = widget;
    final words = RawWidgetsLocalizations.of(context);
    final isMonths = unit == RawCalendarUnit.month;
    final enabled = onChanged != null;
    final name =
        widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText);
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      child: Win95CalendarField(
        enabled: enabled,
        words: range == null
            ? null
            : unit == RawCalendarUnit.day
            ? '${words.formatMediumDate(range.start)} – '
                  '${words.formatMediumDate(range.end)}'
            : RawPeriodWords.of(context).rangeLabel(
                RawDateRange(range.start, range.end),
                unit: unit,
                firstWeekday: widget.firstWeekday,
              ),
        semanticLabel: name,
        layers: [widget.style, Win95Theme.of(context).selectStyle],
        listBuilder: (context, close) => Win95ChoosingMonth(
          selected: widget.value,
          unit: unit,
          isRange: true,
          isList: true,
          autofocus: true,
          onMoved: null,
          onPicked: (days) {
            close();
            widget.onChanged?.call(days as Win95DateRange);
          },
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          selectableDayPredicate: widget.selectableDayPredicate,
          namedRanges: widget.namedRanges,
          style: widget.calendarStyle,
        ),
        builder: unit != RawCalendarUnit.day && !isMonths
            ? null
            : (context, parts) {
                Widget days({required bool isStart}) => RawDateField(
                  showDay: !isMonths,
                  value: isStart ? _start : _end,
                  onChanged: !enabled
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
                  frameBuilder: Win95DateParts.bare,
                  literalBuilder: parts.literal,
                  segmentBuilder: isMonths ? parts.tightSegment : parts.segment,
                );
                return Semantics(
                  container: name != null,
                  explicitChildNodes: name != null,
                  label: name,
                  child: parts.frame(
                    context,
                    const {},
                    RawWrap(
                      spacing: Win95Grid.of(context).size(5),
                      children: [
                        days(isStart: true),
                        parts.literal(context, '–'),
                        days(isStart: false),
                      ],
                    ),
                  ),
                );
              },
      ),
    );
  }
}
