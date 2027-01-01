import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'link.dart';
import 'named_ranges.dart';
import 'opening.dart';
import 'picker.dart';
import 'popup.dart';

/// A time of day, with hour, minute and second.
///
/// {@category Inputs}
typedef AntTimeOfDay = RawTimeOfDay;

/// A field for a date, to type or to choose from a calendar; with [showTime]
/// for a date and a time, and with [unit] for a week, a month, a quarter or a
/// year.
///
/// On a phone, wheels open at the bottom of the screen instead. A week is chosen
/// in a calendar there too.
///
/// ```dart
/// AntDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class AntDatePicker extends StatelessWidget {
  /// A field for a date between [firstDate] and [lastDate].
  const AntDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.showTime = false,
    this.alwaysUse24HourFormat,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.variant,
    this.semanticLabel,
    this.style,
    this.popupStyle,
  }) : assert(unit == RawCalendarUnit.day || !showTime);

  /// The date, or any day of the chosen [unit]; null while it isn't complete.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when a part of it
  /// is deleted; null disables it. Of a week, a month, a quarter or a year it is
  /// the first day.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// Whether a time is chosen too.
  final bool showTime;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a chosen
  /// week by its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The label.
  final String? labelText;

  /// Shown while it is empty where nothing is typed, as on a phone; "Select date"
  /// in the app's language when null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The style of the calendar that opens, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  static DateTime _at(DateTime day, AntTimeOfDay time) => DateTime(
    day.year,
    day.month,
    day.day,
    time.hour,
    time.minute,
    time.second,
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final when = value;
    final today = currentDate ?? DateTime.now();
    final time = when == null ? null : AntTimeOfDay.fromDateTime(when);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final entry = _Entry(
      layers: antFieldLayers(
        style,
        AntTheme.of(context).inputStyle,
        AntFormScope.variantOf(context, variant),
      ),
      size: AntFormScope.sizeOf(context, size),
      variant: AntFormScope.variantOf(context, variant),
      enabled: change != null,
      isError: errorText != null,
    );
    final name = semanticLabel ?? labelText;
    void take(DateTime? day) => change?.call(
      day == null || !showTime || time == null ? day : _at(day, time),
    );
    void setTime(AntTimeOfDay next) => change?.call(_at(when ?? today, next));
    final isDay = unit == RawCalendarUnit.day;
    final text = when == null
        ? null
        : RawPeriodWords.of(context).dateLabel(
            when,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    final hint =
        hintText ??
        (unit == RawCalendarUnit.year
            ? words.dateFieldYearLabel
            : words.datePickerHelpText);
    AntCalendar calendar({
      required bool autofocus,
      required ValueChanged<DateTime> onChanged,
      DateTime? value,
    }) => AntCalendar(
      firstDate: firstDate,
      lastDate: lastDate,
      unit: unit,
      selectedDate: value,
      currentDate: currentDate,
      selectableDayPredicate: selectableDayPredicate,
      firstWeekday: firstWeekday,
      showWeekNumbers: showWeekNumbers,
      autofocus: autofocus,
      onDateChanged: onChanged,
    );

    if (AntTheme.of(context).isMobile) {
      return entry.phone(
        context,
        labelText: labelText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        name: name,
        value: when == null
            ? null
            : [
                text!,
                if (showTime)
                  words.formatTimeOfDay(time!, alwaysUse24HourFormat: long),
              ].join(' '),
        hintText: hint,
        open: unit == RawCalendarUnit.week
            ? () => showAntPopup<void>(
                context: context,
                semanticLabel: words.datePickerHelpText,
                showCloseButton: false,
                builder: (context) => _CalendarSheet<DateTime>(
                  title: labelText ?? words.datePickerHelpText,
                  value: when,
                  onConfirm: change!,
                  calendar: (value, onChanged) => calendar(
                    autofocus: false,
                    value: value,
                    onChanged: onChanged,
                  ),
                ),
              )
            : () => _wheels(context, words, when ?? today, long),
      );
    }
    return antField(
      size: entry.size,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: _Opens(
        entry: entry,
        icon: AntIcons.calendarOutlined,
        label: words.datePickerHelpText,
        isTyped: _isTyped(unit),
        popupStyle: popupStyle,
        panel: (context, close, {required byKeyboard}) => _DayPanel(
          calendar: calendar(
            autofocus: byKeyboard,
            value: when,
            onChanged: (day) {
              if (!showTime) close();
              take(day);
            },
          ),
          hasFoot: isDay,
          time: !showTime
              ? null
              : AntTimeColumns(
                  value: time,
                  onChanged: setTime,
                  use24Hours: long,
                ),
          onToday: _canBeToday(today)
              ? () {
                  if (!showTime) close();
                  take(DateTime(today.year, today.month, today.day));
                }
              : null,
          onDone: showTime ? close : null,
        ),
        // On one line, or under one another where that is too long.
        child: Wrap(
          spacing: 8,
          children: [
            if (!_isTyped(unit))
              entry.chosen(context, text, hintText: hint)
            else
              entry.days(
                value: when,
                onChanged: change == null ? null : take,
                firstDate: firstDate,
                lastDate: lastDate,
                showDay: isDay,
                semanticLabel: name,
              ),
            if (showTime)
              entry.time(
                value: time,
                onChanged: change == null
                    ? null
                    : (next) {
                        if (next != null) setTime(next);
                      },
                use24Hours: long,
                semanticLabel: words.timePickerInputHelpText,
              ),
          ],
        ),
      ),
    );
  }

  bool _canBeToday(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return !day.isBefore(firstDate) &&
        !day.isAfter(lastDate) &&
        (selectableDayPredicate?.call(day) ?? true);
  }

  // The year, the month or the quarter, the day, and the time after them.
  void _wheels(
    BuildContext context,
    RawWidgetsLocalizations words,
    DateTime from,
    bool long,
  ) {
    final start = from.isBefore(firstDate)
        ? firstDate
        : from.isAfter(lastDate)
        ? lastDate
        : from;
    // How many months a row of the second wheel has.
    final months = unit == RawCalendarUnit.quarter ? 3 : 1;
    DateTime day(List<int> rows) => DateTime(
      firstDate.year + rows[0],
      rows.length > 1 ? rows[1] * months + 1 : 1,
      rows.length > 2 ? rows[2] + 1 : 1,
    );
    bool canBe(DateTime first, [DateTime? last]) =>
        !(last ?? first).isBefore(
          DateTime(firstDate.year, firstDate.month, firstDate.day),
        ) &&
        !first.isAfter(lastDate) &&
        (selectableDayPredicate?.call(first) ?? true);
    bool canBePeriod(int year, int row) => canBe(
      DateTime(year, row * months + 1),
      DateTime(year, (row + 1) * months + 1, 0),
    );
    final clock = _Clock(words, use24Hours: long);
    final navigator = Navigator.of(context, rootNavigator: true);
    navigator.push(
      antPickerRoute(
        context,
        title: labelText == null ? null : Text(labelText!),
        semanticLabel: words.datePickerHelpText,
        columnsAt: (rows) {
          final year = firstDate.year + rows[0];
          return [
            AntPickerColumn(
              semanticLabel: words.dateFieldYearLabel,
              itemCount: lastDate.year - firstDate.year + 1,
              itemLabel: (i) => words.formatYear(DateTime(firstDate.year + i)),
              isItemEnabled: unit != RawCalendarUnit.year
                  ? null
                  : (i) => canBe(
                      DateTime(firstDate.year + i),
                      DateTime(firstDate.year + i, 12, 31),
                    ),
            ),
            if (unit == RawCalendarUnit.quarter)
              AntPickerColumn(
                semanticLabel: words.datePickerHelpText,
                itemCount: 4,
                itemLabel: (i) =>
                    RawPeriodWords.of(context)
                        .quarterLabel(DateTime(year, i * 3 + 1)),
                isItemEnabled: (i) => canBePeriod(year, i),
              )
            else if (unit != RawCalendarUnit.year)
              AntPickerColumn(
                semanticLabel: words.dateFieldMonthLabel,
                itemCount: 12,
                itemLabel: (i) => words.formatShortMonth(DateTime(year, i + 1)),
                isItemEnabled: unit == RawCalendarUnit.day
                    ? null
                    : (i) => canBePeriod(year, i),
              ),
            if (unit == RawCalendarUnit.day)
              AntPickerColumn(
                semanticLabel: words.dateFieldDayLabel,
                itemCount: DateTime(year, rows[1] + 2, 0).day,
                itemLabel: (i) => words.formatDecimal(i + 1),
                isItemEnabled: (i) => canBe(DateTime(year, rows[1] + 1, i + 1)),
              ),
            if (showTime) ...clock.columns(),
          ];
        },
        selection: [
          start.year - firstDate.year,
          if (unit != RawCalendarUnit.year) (start.month - 1) ~/ months,
          if (unit == RawCalendarUnit.day) start.day - 1,
          if (showTime) ...clock.rowsOf(AntTimeOfDay.fromDateTime(start)),
        ],
        onConfirm: (rows) {
          navigator.pop();
          onChanged?.call(
            showTime
                ? _at(day(rows), clock.timeOf(rows.sublist(3)))
                : day(rows),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(FlagProperty('showTime', value: showTime, ifTrue: 'with a time'))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A field for a range of two dates, to type or to choose from a calendar. With
/// [unit] it is for whole weeks, months, quarters or years.
///
/// ```dart
/// AntDateRangePicker(
///   labelText: 'Leave',
///   value: leave,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => leave = next),
/// )
/// ```
///
/// {@category Inputs}
class AntDateRangePicker extends StatefulWidget {
  /// A field for two dates between [firstDate] and [lastDate].
  const AntDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.variant,
    this.semanticLabel,
    this.style,
    this.popupStyle,
  });

  /// The selected dates; null for none.
  final AntDateRange? value;

  /// Called when both dates are complete; null disables it.
  final ValueChanged<AntDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows chosen
  /// weeks by their numbers. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// The label.
  final String? labelText;

  /// Shown on a phone while it is empty; "Select range" in the app's language
  /// when null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The style of the calendar that opens, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  @override
  State<AntDateRangePicker> createState() => _AntDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntDateRange>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<AntDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntDateRangePickerState extends State<AntDateRangePicker> {
  // What is typed: a span counts once both its ends are there, in order.
  late DateTime? _start = widget.value?.start, _end = widget.value?.end;

  @override
  void didUpdateWidget(AntDateRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _start = widget.value?.start;
      _end = widget.value?.end;
    }
  }

  void _typed({DateTime? start, DateTime? end}) {
    setState(() {
      _start = start;
      _end = end;
    });
    if (start == null || end == null || end.isBefore(start)) return;
    widget.onChanged?.call(
      AntDateRange(
        start: start,
        // A typed month is its first day.
        end: widget.unit == RawCalendarUnit.month
            ? DateTime(end.year, end.month + 1, 0)
            : end,
      ),
    );
  }

  // One end of a range that is only chosen.
  String _textOf(DateTime day) {
    final numbers = widget.showWeekNumbers ?? true;
    return RawPeriodWords.of(context).dateLabel(
      day,
      unit: widget.unit == RawCalendarUnit.week && !numbers
          ? RawCalendarUnit.day
          : widget.unit,
      firstWeekday: widget.firstWeekday,
      numbersWeeks: true,
    );
  }

  String _rangeText(AntDateRange span) {
    final (:start, :end) = (start: span.start, end: span.end);
    return switch (widget.unit) {
      RawCalendarUnit.day ||
      RawCalendarUnit.week => '${_textOf(start)} – ${_textOf(end)}',
      _ => RawPeriodWords.of(
        context,
      ).rangeLabel(RawDateRange(start, end), unit: widget.unit),
    };
  }

  Widget _calendar({
    required int months,
    required bool autofocus,
    required ValueChanged<AntDateRange> onChanged,
    AntDateRange? value,
  }) => AntCalendar.range(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectedRange: value ?? widget.value,
    unit: widget.unit,
    currentDate: widget.currentDate,
    selectableDayPredicate: widget.selectableDayPredicate,
    firstWeekday: widget.firstWeekday,
    showWeekNumbers: widget.showWeekNumbers,
    months: months,
    namedRanges: widget.namedRanges,
    autofocus: autofocus,
    onRangeChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final change = widget.onChanged;
    final words = RawWidgetsLocalizations.of(context);
    final span = widget.value;
    final entry = _Entry(
      layers: antFieldLayers(
        widget.style,
        AntTheme.of(context).inputStyle,
        AntFormScope.variantOf(context, widget.variant),
      ),
      size: AntFormScope.sizeOf(context, widget.size),
      variant: AntFormScope.variantOf(context, widget.variant),
      enabled: change != null,
      isError: widget.errorText != null,
    );
    if (AntTheme.of(context).isMobile) {
      return entry.phone(
        context,
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        required: widget.required,
        name: widget.semanticLabel ?? widget.labelText,
        value: span == null ? null : _rangeText(span),
        hintText: widget.hintText ?? words.dateRangePickerHelpText,
        open: () => showAntPopup<void>(
          context: context,
          semanticLabel: words.dateRangePickerHelpText,
          showCloseButton: false,
          builder: (context) => _CalendarSheet<AntDateRange>(
            title: widget.labelText ?? words.dateRangePickerHelpText,
            value: span,
            onConfirm: change!,
            calendar: (value, onChanged) => _calendar(
              months: 1,
              autofocus: false,
              value: value,
              onChanged: onChanged,
            ),
          ),
        ),
      );
    }
    final list = widget.namedRanges.isEmpty ? 0 : AntNamedRanges.room;
    final months = MediaQuery.sizeOf(context).width < 640 + list ? 1 : 2;
    final isTyped = _isTyped(widget.unit);
    Widget end({required bool isStart}) {
      final name = isStart
          ? words.dateRangeStartLabel
          : words.dateRangeEndLabel;
      if (!isTyped) {
        final day = isStart ? span?.start : span?.end;
        return entry.chosen(
          context,
          day == null ? null : _textOf(day),
          hintText: name,
        );
      }
      return entry.underlined(
        entry.days(
          value: isStart ? _start : _end,
          onChanged: change == null
              ? null
              : (day) => _typed(
                  start: isStart ? day : _start,
                  end: isStart ? _end : day,
                ),
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          showDay: widget.unit == RawCalendarUnit.day,
          semanticLabel: name,
        ),
      );
    }

    return antField(
      size: entry.size,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      mergeSemantics: !isTyped,
      child: _Opens(
        entry: entry,
        icon: AntIcons.calendarOutlined,
        label: words.dateRangePickerHelpText,
        isTyped: isTyped,
        pointer: true,
        popupStyle: widget.popupStyle,
        panel: (context, close, {required byKeyboard}) => _calendar(
          months: months,
          autofocus: byKeyboard,
          onChanged: (next) {
            close();
            change!(next);
          },
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [end(isStart: true), const _Between(), end(isStart: false)],
        ),
      ),
    );
  }
}

/// A field for a time, to type or to choose from columns with hours and
/// minutes.
///
/// On a phone, wheels open at the bottom of the screen instead.
///
/// ```dart
/// AntTimePicker(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class AntTimePicker extends StatelessWidget {
  /// A field for a time.
  const AntTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.minuteStep = 1,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.variant,
    this.semanticLabel,
    this.style,
    this.popupStyle,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The time; null while it isn't complete.
  final AntTimeOfDay? value;

  /// Called with the time when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<AntTimeOfDay?>? onChanged;

  /// Whether it has seconds too.
  final bool showSeconds;

  /// How many minutes are between two rows of the list, such as 5. It must
  /// divide 60.
  final int minuteStep;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// Shown on a phone while it is empty; "Select time" in the app's language
  /// when null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The style of the columns that open, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final entry = _Entry(
      layers: antFieldLayers(
        style,
        AntTheme.of(context).inputStyle,
        AntFormScope.variantOf(context, variant),
      ),
      size: AntFormScope.sizeOf(context, size),
      variant: AntFormScope.variantOf(context, variant),
      enabled: change != null,
      isError: errorText != null,
    );
    final name = semanticLabel ?? labelText;
    final now = DateTime.now();
    if (AntTheme.of(context).isMobile) {
      final clock = _Clock(
        words,
        use24Hours: long,
        seconds: showSeconds,
        minuteStep: minuteStep,
      );
      return entry.phone(
        context,
        labelText: labelText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        name: name,
        value: value == null
            ? null
            : words.formatTimeOfDay(value!, alwaysUse24HourFormat: long),
        hintText: hintText ?? words.timePickerDialHelpText,
        open: () {
          final navigator = Navigator.of(context, rootNavigator: true);
          navigator.push(
            antPickerRoute(
              context,
              title: labelText == null ? null : Text(labelText!),
              semanticLabel: words.timePickerDialHelpText,
              columnsAt: (_) => clock.columns(),
              selection: clock.rowsOf(value ?? AntTimeOfDay.fromDateTime(now)),
              onConfirm: (rows) {
                navigator.pop();
                change?.call(clock.timeOf(rows));
              },
            ),
          );
        },
      );
    }
    return antField(
      size: entry.size,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: _Opens(
        entry: entry,
        icon: AntIcons.clockCircleOutlined,
        label: words.timePickerDialHelpText,
        popupStyle: popupStyle,
        panel: (context, close, {required byKeyboard}) => IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AntTimeColumns(
                value: value,
                onChanged: change!,
                use24Hours: long,
                seconds: showSeconds,
                minuteStep: minuteStep,
                autofocus: byKeyboard,
              ),
              _Foot(
                lead: AntLink(
                  onPressed: () => change(AntTimeOfDay.fromDateTime(now)),
                  child: Text(
                    words.formatTimeOfDay(
                      AntTimeOfDay.fromDateTime(now),
                      alwaysUse24HourFormat: long,
                    ),
                  ),
                ),
                onDone: close,
              ),
            ],
          ),
        ),
        child: entry.time(
          value: value,
          onChanged: change,
          use24Hours: long,
          seconds: showSeconds,
          semanticLabel: name,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<AntTimeOfDay?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A field for a range of times in a day, such as working hours, to type or to
/// choose from columns with hours and minutes.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so. A start that passes the end takes it along.
///
/// On a phone, wheels for both times open at the bottom of the screen instead.
///
/// ```dart
/// AntTimeRangePicker(
///   labelText: 'Working hours',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class AntTimeRangePicker extends StatefulWidget {
  /// A field for a range of times.
  const AntTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteStep = 1,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.variant,
    this.semanticLabel,
    this.style,
    this.popupStyle,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// How many minutes are between two rows of the list, such as 5. It must
  /// divide 60.
  final int minuteStep;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// Shown on a phone while it is empty; "Select time" in the app's language
  /// when null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The style of the columns that open, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  @override
  State<AntTimeRangePicker> createState() => _AntTimeRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntTimeRangePickerState extends State<AntTimeRangePicker> {
  // What it shows, and what the app was given: of the same time twice, null.
  late RawTimeRange? _shown = widget.value, _given = widget.value;
  // Whether the columns are for the end.
  bool _isEnd = false;
  bool _isOpen = false;
  final FocusNode _start = FocusNode(debugLabel: 'Start');
  final FocusNode _end = FocusNode(debugLabel: 'End');
  final FocusNode _columns = FocusNode(debugLabel: 'Columns');

  // Where the columns begin while there is no range.
  static const RawTimeRange _usual = RawTimeRange(
    AntTimeOfDay(hour: 9, minute: 0),
    AntTimeOfDay(hour: 17, minute: 0),
  );

  @override
  void didUpdateWidget(AntTimeRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _given) _shown = _given = widget.value;
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    _columns.dispose();
    super.dispose();
  }

  void _give(RawTimeRange? range) {
    setState(() => _shown = range);
    final next = range == null || range.isEmpty ? null : range;
    if (next == _given) return;
    _given = next;
    widget.onChanged?.call(next);
  }

  void _choose(AntTimeOfDay time) {
    final range = _shown ?? _usual;
    _give(_isEnd ? RawTimeRange(range.start, time) : range.withStart(time));
  }

  // After the start comes the end, where the focus is: in the field or in the
  // columns.
  void _goToEnd() {
    final inField = _start.hasFocus;
    setState(() => _isEnd = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final place = inField ? _end : _columns;
      place.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final change = widget.onChanged;
    final range = _shown;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        widget.errorText ?? (isWrong ? periods.sameTimesLabel : null);
    final long =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    final entry = _Entry(
      layers: antFieldLayers(
        widget.style,
        AntTheme.of(context).inputStyle,
        AntFormScope.variantOf(context, widget.variant),
      ),
      size: AntFormScope.sizeOf(context, widget.size),
      variant: AntFormScope.variantOf(context, widget.variant),
      enabled: change != null,
      isError: errorText != null,
    );
    final name = widget.semanticLabel ?? widget.labelText;
    if (AntTheme.of(context).isMobile) {
      return entry.phone(
        context,
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: errorText,
        required: widget.required,
        name: name,
        value: range == null
            ? null
            : [
                    for (final time in [range.start, range.end])
                      words.formatTimeOfDay(time, alwaysUse24HourFormat: long),
                  ].join(' – ') +
                  (range.endsNextDay ? ' · ${periods.nextDayLabel}' : ''),
        hintText: widget.hintText ?? words.timePickerDialHelpText,
        open: () => _wheels(words, periods, long),
      );
    }
    final quiet = AntTheme.of(context).textTheme.base
        .copyWith(color: AntTheme.of(context).colors.textTertiary);
    return antField(
      size: entry.size,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: change != null,
      mergeSemantics: false,
      child: _Opens(
        entry: entry,
        icon: AntIcons.clockCircleOutlined,
        label: words.timePickerDialHelpText,
        pointer: true,
        popupStyle: widget.popupStyle,
        onOpenChanged: (isOpen) => setState(() {
          _isOpen = isOpen;
          if (!isOpen && !_end.hasFocus) _isEnd = false;
        }),
        panel: (context, close, {required byKeyboard}) => IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Focus(
                focusNode: _columns,
                canRequestFocus: false,
                skipTraversal: true,
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  label: _isEnd ? periods.endTimeLabel : periods.startTimeLabel,
                  child: AntTimeColumns(
                    key: ValueKey(_isEnd),
                    value: _isEnd ? range?.end : range?.start,
                    onChanged: _choose,
                    use24Hours: long,
                    minuteStep: widget.minuteStep,
                    autofocus: byKeyboard,
                    expand: true,
                  ),
                ),
              ),
              _Foot(
                lead: Text(
                  range == null || isWrong
                      ? ''
                      : periods.durationLabel(range.duration),
                  style: quiet,
                ),
                onDone: _isEnd ? close : _goToEnd,
              ),
            ],
          ),
        ),
        // On one line, or under one another where that is too long.
        child: Wrap(
          spacing: 8,
          children: [
            RawTimeRangeField(
              value: range,
              onChanged: change == null ? null : _give,
              alwaysUse24HourFormat: long,
              // The label is read on its own.
              semanticLabel: widget.semanticLabel,
              literalBuilder: (context, words) =>
                  entry._literal(context, words, isEmpty: range == null),
              segmentBuilder: entry._segment,
              separatorBuilder: (context) => const _Between(),
              timeBuilder: (context, isEnd, states, time) => entry.underlined(
                time,
                isOn: _isOpen && _isEnd == isEnd,
                focusNode: isEnd ? _end : _start,
                onFocused: () => setState(() => _isEnd = isEnd),
              ),
            ),
            if (range != null && range.endsNextDay)
              ExcludeSemantics(child: Text(periods.nextDayLabel, style: quiet)),
          ],
        ),
      ),
    );
  }

  // The hours and the minutes of both times.
  void _wheels(
    RawWidgetsLocalizations words,
    RawPeriodWords periods,
    bool long,
  ) {
    final clock = _Clock(
      words,
      use24Hours: long,
      minuteStep: widget.minuteStep,
    );
    final columns = clock.columns();
    final range = _shown ?? _usual;
    final names = [periods.startTimeLabel, periods.endTimeLabel];
    RawTimeRange rangeOf(List<int> rows) => RawTimeRange(
      clock.timeOf(rows.sublist(0, columns.length)),
      clock.timeOf(rows.sublist(columns.length)),
    );
    final navigator = Navigator.of(context, rootNavigator: true);
    navigator.push(
      antPickerRoute(
        context,
        title: widget.labelText == null ? null : Text(widget.labelText!),
        semanticLabel: words.timePickerDialHelpText,
        columnsAt: (_) => [
          for (final name in names)
            for (final column in columns)
              AntPickerColumn(
                semanticLabel: '$name, ${column.semanticLabel}',
                itemCount: column.itemCount,
                itemLabel: column.itemLabel,
              ),
        ],
        selection: [...clock.rowsOf(range.start), ...clock.rowsOf(range.end)],
        frameBuilder: (context, rows, wheels) =>
            _RangeFrame(names: names, range: rangeOf(rows), child: wheels),
        onConfirm: (rows) {
          final next = rangeOf(rows);
          // The line under the wheels says what is wrong.
          if (next.isEmpty) return;
          navigator.pop();
          _give(next);
        },
      ),
    );
  }
}

// The names of the two times over a phone's wheels, and the length under them.
class _RangeFrame extends StatelessWidget {
  const _RangeFrame({
    required this.names,
    required this.range,
    required this.child,
  });

  final List<String> names;
  final RawTimeRange range;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    final words = RawPeriodWords.of(context);
    final style = theme.textTheme.base;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                for (final name in names)
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: style.copyWith(color: c.textTertiary),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Flexible(child: child),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              range.isEmpty
                  ? words.sameTimesLabel
                  : [
                      words.durationLabel(range.duration),
                      if (range.endsNextDay) words.nextDayLabel,
                    ].join(' · '),
              textAlign: TextAlign.center,
              style: style.copyWith(
                color: range.isEmpty ? c.error.base : c.textTertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// The arrow between the two ends of a range.
class _Between extends StatelessWidget {
  const _Between();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: AntIcon(
      AntIcons.swapRightOutlined,
      size: 16,
      color: AntTheme.of(context).colors.textQuaternary,
    ),
  );
}

// Whether a [unit] is typed into the field, and not only chosen.
bool _isTyped(RawCalendarUnit unit) =>
    unit == RawCalendarUnit.day || unit == RawCalendarUnit.month;

// The parts of a date or a time on one line.
Widget _line(BuildContext context, Set<WidgetState> states, Widget segments) =>
    segments;

// How the parts of a date or a time look in a field.
class _Entry {
  const _Entry({
    required this.layers,
    required this.size,
    required this.variant,
    required this.enabled,
    required this.isError,
  });

  final AntLayers layers;
  final AntSize size;
  final AntFieldVariant variant;
  final bool enabled, isError;

  AntPart part(BuildContext context, [Set<WidgetState> states = const {}]) =>
      AntPart(context, layers, {
        ...states,
        if (!enabled) WidgetState.disabled,
        if (isError || RawInputDecorator.isErrorOf(context)) WidgetState.error,
      }, size: size);

  Widget days({
    required DateTime? value,
    required ValueChanged<DateTime?>? onChanged,
    required DateTime? firstDate,
    required DateTime? lastDate,
    required String? semanticLabel,
    bool showDay = true,
  }) => RawDateField(
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    showDay: showDay,
    semanticLabel: semanticLabel,
    frameBuilder: _line,
    literalBuilder: (context, words) =>
        _literal(context, words, isEmpty: value == null),
    segmentBuilder: _segment,
  );

  Widget time({
    required AntTimeOfDay? value,
    required ValueChanged<AntTimeOfDay?>? onChanged,
    required bool use24Hours,
    required String? semanticLabel,
    bool seconds = false,
  }) => RawTimeField(
    value: value,
    onChanged: onChanged,
    showSeconds: seconds,
    alwaysUse24HourFormat: use24Hours,
    semanticLabel: semanticLabel,
    frameBuilder: _line,
    literalBuilder: (context, words) =>
        _literal(context, words, isEmpty: value == null),
    segmentBuilder: _segment,
  );

  // A value that is only chosen, such as a week.
  Widget chosen(
    BuildContext context,
    String? value, {
    required String hintText,
  }) => _literal(context, value ?? hintText, isEmpty: value == null);

  Widget _literal(BuildContext context, String words, {required bool isEmpty}) {
    final own = part(context);
    return Text(
      words,
      style: own.text(
        own.words,
        isEmpty ? own.colors.textQuaternary : own.ink(own.inkOwn),
      ),
    );
  }

  // One part: the day, the hour. The one the keys go to is marked as selected
  // text is.
  Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
    final own = part(context);
    final here = segment.states.contains(WidgetState.focused);
    return ColoredBox(
      color: here
          ? own.colors.primary.base.withValues(alpha: 0.25)
          : own.colors.primary.base.withValues(alpha: 0),
      child: Text(
        segment.text,
        style: own.text(
          own.words,
          segment.isPlaceholder && !here
              ? own.colors.textQuaternary
              : own.ink(own.inkOwn),
        ),
      ),
    );
  }

  // One end of a range, with a blue bar under it while it is typed in, or [isOn].
  Widget underlined(
    Widget child, {
    bool isOn = false,
    FocusNode? focusNode,
    VoidCallback? onFocused,
  }) => _Bar(
    this,
    isOn: isOn,
    focusNode: focusNode,
    onFocused: onFocused,
    child: child,
  );

  // A phone's field: the value, and a press that opens the wheels.
  Widget phone(
    BuildContext context, {
    required String? labelText,
    required String? helperText,
    required String? errorText,
    required bool required,
    required String? name,
    required String? value,
    required String hintText,
    required VoidCallback open,
  }) => antField(
    size: size,
    labelText: name,
    showsLabel: labelText != null,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    arrow: true,
    child: RawButton(
      onPressed: enabled ? open : null,
      semanticValue: value,
      isError: isError || RawInputDecorator.isErrorOf(context),
      mouseCursor: AntPart.cursor(layers, enabled: enabled),
      onStatesChanged: (states) => AntFieldGround.press(
        context,
        held: states.contains(WidgetState.pressed),
      ),
      builder: (context, states, _) {
        final own = part(context, states);
        final c = own.colors;
        return antPale(
          own,
          own.surface(
            AntFace(
              fill: c.container.withValues(alpha: 0),
              radius: own.corners.sm,
              focusGap: 3,
            ),
            child: Padding(
              padding: own.padding(EdgeInsets.zero),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value ?? hintText,
                      style: own.text(
                        own.type.large,
                        value == null ? c.textQuaternary : own.ink(c.text),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _Bar extends StatefulWidget {
  const _Bar(
    this.entry, {
    required this.isOn,
    required this.focusNode,
    required this.onFocused,
    required this.child,
  });

  final _Entry entry;
  final bool isOn;
  final FocusNode? focusNode;
  final VoidCallback? onFocused;
  final Widget child;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  bool _here = false;

  @override
  Widget build(BuildContext context) {
    final part = widget.entry.part(context);
    final line = part.em * part.words.height!;
    final under = (part.height - line) / 2;
    return Focus(
      focusNode: widget.focusNode,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) {
        setState(() => _here = has);
        if (has) widget.onFocused?.call();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          Positioned(
            left: 0,
            right: 0,
            bottom: -under,
            height: 2,
            child: AnimatedOpacity(
              duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
              opacity: _here || widget.isOn ? 1 : 0,
              child: ColoredBox(
                color: part.isError
                    ? part.colors.error.base
                    : part.colors.primary.base,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A field with the entries [child], with [panel] under it once it is pressed.
class _Opens extends StatefulWidget {
  const _Opens({
    required this.entry,
    required this.icon,
    required this.label,
    required this.panel,
    required this.popupStyle,
    this.pointer = false,
    this.isTyped = true,
    this.onOpenChanged,
    required this.child,
  });

  final _Entry entry;

  // Whether people can type in it too. Else the focus goes to the panel.
  final bool isTyped;

  // Whether an arrow points at the start of the field.
  final bool pointer;
  final AntIconData icon;
  final String label;
  final Widget Function(
    BuildContext context,
    VoidCallback close, {
    required bool byKeyboard,
  })
  panel;
  final AntStyle? popupStyle;
  final ValueChanged<bool>? onOpenChanged;
  final Widget child;

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  // A press leaves the focus in the field, where the date can be typed on; the
  // key on the calendar's button takes it into the panel.
  bool _byKeyboard = false;
  bool _over = false, _inside = false;
  // While a pointer presses: its press is the field's, on the button too.
  bool _pointer = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return RawPopover(
      motion: antPopoverMotion,
      semanticLabel: widget.label,
      onOpenChanged: widget.onOpenChanged,
      focusOnOpen: _byKeyboard,
      placement: RawPopoverPlacement(
        gap: widget.pointer ? 15 : 4,
        margin: 8,
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        // Two months at the largest text, and ranges with a name beside them.
        maxWidth: 960,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) {
        final part = entry.part(context, {if (_over) WidgetState.hovered});
        final active = entry.enabled && (_inside || anchor.isOpen);
        void open({required bool byKeyboard}) {
          setState(() => _byKeyboard = byKeyboard);
          anchor.toggle();
        }

        final line = part.em * part.words.height!;
        return MouseRegion(
          cursor: !entry.enabled
              ? SystemMouseCursors.forbidden
              : widget.isTyped
              ? SystemMouseCursors.text
              : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _over = true),
          onExit: (_) => setState(() => _over = false),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _pointer = true,
            onPointerCancel: (_) => _pointer = false,
            onPointerUp: (_) {
              // The button hears of its press after this.
              scheduleMicrotask(() => _pointer = false);
              if (entry.enabled && !anchor.isOpen) {
                open(byKeyboard: !widget.isTyped);
              }
            },
            child: antUnderline(
              part,
              variant: entry.variant,
              active: active,
              child: AntSurface(
                face: AntJoint.faceOf(
                  part,
                  antFieldFace(part, variant: entry.variant, active: active),
                ),
                child: Padding(
                  padding: part.padding(
                    EdgeInsets.symmetric(
                      horizontal: antFieldEdge(part, entry.variant),
                      vertical: (part.height - line).clamp(0, 99) / 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        // The button beside it shows its own focus.
                        child: Focus(
                          canRequestFocus: false,
                          skipTraversal: true,
                          includeSemantics: false,
                          onFocusChange: (has) => setState(() => _inside = has),
                          child: ClipRect(
                            clipBehavior: Clip.none,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              heightFactor: 1,
                              child: widget.child,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _button(part, anchor.isOpen, open),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      overlayBuilder: (context, info) => ConstrainedBox(
        constraints: BoxConstraints.loose(info.maxSize),
        child: AntFloating(
          info: info,
          layers: [widget.popupStyle, AntTheme.of(context).dropdownStyle],
          pointer: widget.pointer ? 36 : null,
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.panel(context, info.close, byKeyboard: _byKeyboard),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    AntPart part,
    bool isOpen,
    void Function({required bool byKeyboard}) open,
  ) => AntReach(
    child: RawButton(
      // The field takes the pointer's press; this is the keyboard's and a
      // screen reader's.
      onPressed: !widget.entry.enabled
          ? null
          : () {
              if (!_pointer) open(byKeyboard: true);
            },
      expanded: isOpen,
      semanticLabel: widget.label,
      mouseCursor: MouseCursor.defer,
      builder: (context, states, _) => IgnorePointer(
        // The box of the style is the field's alone.
        child: AntSurface(
          face: AntFace(
            radius: part.corners.xs,
            focus: states.contains(WidgetState.focused),
          ),
          child: AntIcon(
            widget.icon,
            size: part.look.iconSize ?? part.em,
            color: part.iconInk(part.colors.textQuaternary),
          ),
        ),
      ),
    ),
  );
}

// The calendar with the time beside it and, at its foot, today.
class _DayPanel extends StatelessWidget {
  const _DayPanel({
    required this.calendar,
    required this.hasFoot,
    required this.time,
    required this.onToday,
    required this.onDone,
  });

  final Widget calendar;
  final bool hasFoot;
  final Widget? time;
  final VoidCallback? onToday;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final split = AntTheme.of(context).colors.split;
    final clock = time;
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (clock == null)
            calendar
          else
            IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  calendar,
                  AntHairline(color: split, direction: Axis.vertical),
                  Column(
                    children: [
                      const SizedBox(height: 40),
                      SizedBox(width: 113, child: AntHairline(color: split)),
                      Expanded(child: clock),
                    ],
                  ),
                ],
              ),
            ),
          if (hasFoot)
            _Foot(
              lead: AntLink(
                onPressed: onToday,
                child: Text(
                  RawWidgetsLocalizations.of(context).currentDateLabel,
                ),
              ),
              onDone: onDone,
            ),
        ],
      ),
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.lead, required this.onDone});

  final Widget lead;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 39),
      padding: EdgeInsets.symmetric(horizontal: theme.metrics.sm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colors.split)),
      ),
      child: onDone == null
          ? Center(heightFactor: 1, child: lead)
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 8,
              children: [
                Flexible(child: lead),
                AntButton(
                  type: AntButtonType.primary,
                  size: AntSize.small,
                  onPressed: onDone,
                  child: Text(
                    RawWidgetsLocalizations.of(context).okButtonLabel,
                  ),
                ),
              ],
            ),
    );
  }
}

// The rows of a time: hours, minutes, perhaps seconds, and the half of the day.
class _Clock {
  const _Clock(
    this.words, {
    required this.use24Hours,
    this.seconds = false,
    this.minuteStep = 1,
  });

  final RawWidgetsLocalizations words;
  final bool use24Hours, seconds;
  final int minuteStep;

  List<AntPickerColumn> columns() => [
    AntPickerColumn(
      semanticLabel: words.timePickerHourLabel,
      itemCount: use24Hours ? 24 : 12,
      itemLabel: (i) => words.formatHour(
        AntTimeOfDay(hour: i, minute: 0),
        alwaysUse24HourFormat: use24Hours,
      ),
    ),
    AntPickerColumn(
      semanticLabel: words.timePickerMinuteLabel,
      itemCount: 60 ~/ minuteStep,
      itemLabel: (i) =>
          words.formatMinute(AntTimeOfDay(hour: 0, minute: i * minuteStep)),
    ),
    if (seconds)
      AntPickerColumn(
        semanticLabel: words.timeFieldSecondLabel,
        itemCount: 60,
        itemLabel: (i) => words.formatMinute(AntTimeOfDay(hour: 0, minute: i)),
      ),
    if (!use24Hours)
      AntPickerColumn(
        semanticLabel: words.timeFieldDayPeriodLabel,
        itemCount: 2,
        itemLabel: (i) => i == 0
            ? words.anteMeridiemAbbreviation
            : words.postMeridiemAbbreviation,
      ),
  ];

  List<int> rowsOf(AntTimeOfDay time) => [
    use24Hours ? time.hour : time.hour % 12,
    time.minute ~/ minuteStep,
    if (seconds) time.second,
    if (!use24Hours) time.hour ~/ 12,
  ];

  AntTimeOfDay timeOf(List<int> rows) => AntTimeOfDay(
    hour: rows[0] + (use24Hours ? 0 : rows.last * 12),
    minute: rows[1] * minuteStep,
    second: seconds ? rows[2] : 0,
  );
}

/// The columns to choose a time from.
class AntTimeColumns extends StatelessWidget {
  /// The columns for [value].
  const AntTimeColumns({
    super.key,
    required this.value,
    required this.onChanged,
    required this.use24Hours,
    this.seconds = false,
    this.minuteStep = 1,
    this.autofocus = false,
    this.expand = false,
  });

  /// The selected time; null for none.
  final AntTimeOfDay? value;

  /// Called with the time when a row is pressed.
  final ValueChanged<AntTimeOfDay> onChanged;

  /// Whether it uses 24 hours.
  final bool use24Hours;

  /// Whether it has seconds too.
  final bool seconds;

  /// How many minutes are between two rows.
  final int minuteStep;

  /// Whether the hours take the focus when they first appear.
  final bool autofocus;

  /// Whether the columns share all the width there is.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final clock = _Clock(
      RawWidgetsLocalizations.of(context),
      use24Hours: use24Hours,
      seconds: seconds,
      minuteStep: minuteStep,
    );
    final time = value;
    final rows = time == null ? null : clock.rowsOf(time);
    final columns = clock.columns();
    final split = AntTheme.of(context).colors.split;
    Widget room(Widget column) => expand ? Expanded(child: column) : column;
    return SizedBox(
      height: 232,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, column) in columns.indexed) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: AntHairline(color: split, direction: Axis.vertical),
              ),
            room(
              _TimeColumn(
                column: column,
                row: rows?[i],
                autofocus: autofocus && i == 0,
                onChanged: (row) => onChanged(
                  clock.timeOf([
                    for (final (j, old)
                        in (rows ?? List.filled(columns.length, 0)).indexed)
                      j == i ? row : old,
                  ]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeColumn extends StatefulWidget {
  const _TimeColumn({
    required this.column,
    required this.row,
    required this.autofocus,
    required this.onChanged,
  });

  final AntPickerColumn column;
  final int? row;
  final bool autofocus;
  final ValueChanged<int> onChanged;

  @override
  State<_TimeColumn> createState() => _TimeColumnState();
}

class _TimeColumnState extends State<_TimeColumn> {
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: (widget.row ?? 0) * _row,
  );
  late final List<FocusNode> _nodes = [
    for (var i = 0; i < widget.column.itemCount; i++) FocusNode(),
  ];

  double get _row => 28 * MediaQuery.textScalerOf(context).scale(14) / 14;

  @override
  void didUpdateWidget(_TimeColumn old) {
    super.didUpdateWidget(old);
    final row = widget.row;
    if (row == null || row == old.row) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final to = row * _row;
      if (rawReduceMotionOf(context)) {
        _scroll.jumpTo(to);
      } else {
        _scroll.animateTo(to, duration: antMid, curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final column = widget.column;
    final wide = 56 * MediaQuery.textScalerOf(context).scale(14) / 14;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: column.semanticLabel,
      child: SizedBox(
        width: wide,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: LayoutBuilder(
            builder: (context, room) => RawRovingFocusGroup(
              orientation: Axis.vertical,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  children: [
                    for (var i = 0; i < column.itemCount; i++) _item(i),
                    // The last row can come to the top too.
                    SizedBox(height: room.maxHeight - _row),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i) {
    final chosen = i == widget.row;
    return RawRovingFocusItem(
      focusNode: _nodes[i],
      selected: chosen,
      child: RawButton(
        focusNode: _nodes[i],
        autofocus: widget.autofocus && i == (widget.row ?? 0),
        onPressed: () => widget.onChanged(i),
        semanticSelected: chosen,
        mouseCursor: SystemMouseCursors.click,
        builder: (context, states, _) {
          final part = AntPart(context, const [], states);
          final c = part.colors;
          return SizedBox(
            height: _row,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: part.surface(
                AntFace(
                  fill: chosen
                      ? c.primary.bg
                      : part.isHovered || part.isPressed
                      ? c.fillTertiary
                      : c.fillTertiary.withValues(alpha: 0),
                  radius: part.corners.sm,
                  focusGap: -2,
                ),
                child: Center(
                  child: Text(
                    widget.column.itemLabel(i),
                    maxLines: 1,
                    style: part.type.base.copyWith(height: 1),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// A phone's calendar for a week or a range, with the button that takes it.
class _CalendarSheet<T extends Object> extends StatefulWidget {
  const _CalendarSheet({
    required this.title,
    required this.value,
    required this.onConfirm,
    required this.calendar,
  });

  final String title;
  final T? value;
  final ValueChanged<T> onConfirm;
  final Widget Function(T? value, ValueChanged<T> onChanged) calendar;

  @override
  State<_CalendarSheet<T>> createState() => _CalendarSheetState<T>();
}

class _CalendarSheetState<T extends Object> extends State<_CalendarSheet<T>> {
  late T? _value = widget.value;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final value = _value;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: theme.colors.border)),
            ),
            child: Semantics(
              header: true,
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.large.copyWith(fontSize: 18),
              ),
            ),
          ),
          widget.calendar(value, (next) => setState(() => _value = next)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: AntButton(
              type: AntButtonType.primary,
              block: true,
              onPressed: value == null
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      widget.onConfirm(value);
                    },
              child: Text(
                RawWidgetsLocalizations.of(context).confirmButtonLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
