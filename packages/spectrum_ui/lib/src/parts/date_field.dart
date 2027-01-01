import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'common.dart';
import 'field.dart';
import 'opening.dart';

/// A time of day, with hour, minute and second.
///
/// {@category Inputs}
typedef SpectrumTimeOfDay = RawTimeOfDay;

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

/// A text field for a date, with the day, month and year in the order of the
/// app's language.
///
/// For one with a calendar, use a [SpectrumDatePicker].
///
/// ```dart
/// SpectrumDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDateField extends StatelessWidget {
  /// A field for [value].
  const SpectrumDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The date; null while it isn't complete.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be entered.
  final DateTime? firstDate;

  /// The last date that can be entered.
  final DateTime? lastDate;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = onChanged != null;
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: SpectrumFieldShell(
        layers: layers,
        size: own,
        enabled: enabled,
        isError: errorText != null,
        child: _days(
          _Look(layers, own, enabled),
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          semanticLabel: semanticLabel ?? labelText,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A text field for a time.
///
/// ```dart
/// SpectrumTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTimeField extends StatelessWidget {
  /// A field for [value].
  const SpectrumTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The time; null while it isn't complete.
  final SpectrumTimeOfDay? value;

  /// Called with the time when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<SpectrumTimeOfDay?>? onChanged;

  /// Whether it has seconds too.
  final bool showSeconds;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = onChanged != null;
    final look = _Look(layers, own, enabled);
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: SpectrumFieldShell(
        layers: layers,
        size: own,
        enabled: enabled,
        isError: errorText != null,
        child: RawTimeField(
          value: value,
          onChanged: onChanged,
          showSeconds: showSeconds,
          alwaysUse24HourFormat:
              alwaysUse24HourFormat ??
              MediaQuery.alwaysUse24HourFormatOf(context),
          semanticLabel: semanticLabel ?? labelText,
          frameBuilder: _line,
          literalBuilder: look.literal,
          segmentBuilder: look.segment,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumTimeOfDay?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        FlagProperty('showSeconds', value: showSeconds, ifTrue: 'showSeconds'),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for a date, which the user types or chooses from a calendar. With
/// [unit] it is for a whole week, month, quarter or year, and [value] its first
/// day.
///
/// With [showTime] it asks for a time too.
///
/// ```dart
/// SpectrumDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDatePicker extends StatelessWidget {
  /// A field for a date between [firstDate] and [lastDate].
  const SpectrumDatePicker({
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
    this.months = 1,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  }) : assert(
         !showTime || unit == RawCalendarUnit.day,
         'Only a day has a time.',
       );

  /// The date; null while it isn't complete.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen.
  final DateTime firstDate;

  /// The last date that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// Whether it asks for a time too.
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

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are side by side in the calendar.
  final int months;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final SpectrumStyle? style;

  /// The style of the calendar, over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final change = onChanged;
    final when = value;
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    DateTime at(DateTime day, SpectrumTimeOfDay time) => DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
      time.second,
    );
    final look = _Look(
      [style, SpectrumTheme.of(context).textFieldStyle],
      own,
      change != null,
    );
    void take(DateTime? day) => change?.call(
      day == null || !showTime || when == null
          ? day
          : at(day, SpectrumTimeOfDay.fromDateTime(when)),
    );
    final name = semanticLabel ?? labelText;
    Widget time() => RawTimeField(
      value: when == null ? null : SpectrumTimeOfDay.fromDateTime(when),
      onChanged: change == null
          ? null
          : (next) {
              if (next != null) {
                change(at(when ?? currentDate ?? DateTime.now(), next));
              }
            },
      alwaysUse24HourFormat: long,
      semanticLabel: RawWidgetsLocalizations.of(context)
          .timePickerInputHelpText,
      frameBuilder: _line,
      literalBuilder: look.literal,
      segmentBuilder: look.segment,
    );
    final days = _isTyped(unit)
        ? _days(
            look,
            value: when,
            onChanged: change == null ? null : take,
            firstDate: firstDate,
            lastDate: lastDate,
            showDay: unit == RawCalendarUnit.day,
            semanticLabel: name,
          )
        : look.chosen(
            context,
            when == null
                ? RawWidgetsLocalizations.of(context).datePickerHelpText
                : _textOf(
                    context,
                    when,
                    unit,
                    firstWeekday: firstWeekday,
                    showWeekNumbers: showWeekNumbers,
                  ),
          );
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: _Opens(
        look: look,
        isError: errorText != null,
        isTyped: _isTyped(unit),
        calendar: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            SpectrumCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: when,
              unit: unit,
              currentDate: currentDate,
              selectableDayPredicate: selectableDayPredicate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              months: months,
              autofocus: true,
              style: calendarStyle,
              onDateChanged: change == null
                  ? null
                  : (day) {
                      if (!showTime) close();
                      take(day);
                    },
            ),
            if (showTime)
              ConstrainedBox(
                // As wide as the days over it, however wide the window.
                constraints: BoxConstraints(
                  maxWidth: SpectrumMonths.widthOf(context, months: months),
                ),
                child: SpectrumTimeField(
                  labelText: RawWidgetsLocalizations.of(context)
                      .timePickerInputHelpText,
                  value: when == null
                      ? null
                      : SpectrumTimeOfDay.fromDateTime(when),
                  alwaysUse24HourFormat: long,
                  onChanged: change == null
                      ? null
                      : (next) {
                          if (next != null) {
                            change(
                              at(when ?? currentDate ?? DateTime.now(), next),
                            );
                          }
                        },
                ),
              ),
          ],
        ),
        child: showTime
            ? RawWrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [days, time()],
              )
            : days,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('showTime', value: showTime, ifTrue: 'showTime'))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for a first and a last date, which the user types or chooses from a
/// calendar. With [unit] it is for whole weeks, months, quarters or years.
///
/// ```dart
/// SpectrumDateRangePicker(
///   labelText: 'Leave',
///   value: leave,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => leave = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDateRangePicker extends StatefulWidget {
  /// A field for two dates between [firstDate] and [lastDate].
  const SpectrumDateRangePicker({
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
    this.months = 1,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The selected dates; null for none.
  final SpectrumDateRange? value;

  /// Called when both dates are complete; null disables it.
  final ValueChanged<SpectrumDateRange>? onChanged;

  /// The first date that can be chosen.
  final DateTime firstDate;

  /// The last date that can be chosen.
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

  /// Whether the number of each week is beside it, and the field shows weeks by
  /// their numbers. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// How many months are side by side in the calendar.
  final int months;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final SpectrumStyle? style;

  /// The style of the calendar, over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? calendarStyle;

  @override
  State<SpectrumDateRangePicker> createState() =>
      _SpectrumDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumDateRangePickerState extends State<SpectrumDateRangePicker> {
  // What is typed: a span counts once both its ends are there, in order.
  late DateTime? _start = widget.value?.start, _end = widget.value?.end;

  @override
  void didUpdateWidget(SpectrumDateRangePicker old) {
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
      SpectrumDateRange(
        start: start,
        // A typed month is its first day.
        end: widget.unit == RawCalendarUnit.month
            ? DateTime(end.year, end.month + 1, 0)
            : end,
      ),
    );
  }

  // The two days under the picker's own name for a screen reader, if it has one.
  static Widget _named(String? name, Widget days) => name == null
      ? days
      : Semantics(
          container: true,
          explicitChildNodes: true,
          label: name,
          child: days,
        );

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, widget.size);
    final change = widget.onChanged;
    final words = RawWidgetsLocalizations.of(context);
    final look = _Look(
      [widget.style, SpectrumTheme.of(context).textFieldStyle],
      own,
      change != null,
    );
    final isTyped = _isTyped(widget.unit);
    final span = widget.value;
    return spectrumField(
      size: own,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      mergeSemantics: !isTyped,
      child: _Opens(
        look: look,
        isError: widget.errorText != null,
        isTyped: isTyped,
        calendar: (context, close) => SpectrumCalendar.range(
          namedRanges: widget.namedRanges,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          selectedRange: span,
          unit: widget.unit,
          currentDate: widget.currentDate,
          selectableDayPredicate: widget.selectableDayPredicate,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          months: widget.months,
          autofocus: true,
          style: widget.calendarStyle,
          onRangeChanged: change == null
              ? null
              : (next) {
                  close();
                  change(next);
                },
        ),
        // Both days on one line, or under one another where that is too long.
        child: _named(
          widget.semanticLabel,
          !isTyped
              ? look.chosen(
                  context,
                  span == null
                      ? words.dateRangePickerHelpText
                      : _rangeText(span),
                )
              : RawWrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final isStart in const [true, false]) ...[
                      if (!isStart) look.between(context),
                      _days(
                        look,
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
                        semanticLabel: isStart
                            ? words.dateRangeStartLabel
                            : words.dateRangeEndLabel,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  String _rangeText(SpectrumDateRange span) {
    if (widget.unit != RawCalendarUnit.week) {
      return RawPeriodWords.of(context)
          .rangeLabel(RawDateRange(span.start, span.end), unit: widget.unit);
    }
    // Two weeks, or the days from the first to the last.
    final numbers = widget.showWeekNumbers ?? true;
    return [
      for (final day in [span.start, span.end])
        _textOf(
          context,
          day,
          numbers ? RawCalendarUnit.week : RawCalendarUnit.day,
          firstWeekday: widget.firstWeekday,
        ),
    ].join(' – ');
  }
}

/// A text field for a range of times in a day, such as opening hours.
///
/// An end before the start is on the next day, as of a night shift: the field
/// says so beside the length.
///
/// ```dart
/// SpectrumTimeRangePicker(
///   labelText: 'Opening hours',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTimeRangePicker extends StatefulWidget {
  /// A field for a range of times.
  const SpectrumTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  State<SpectrumTimeRangePicker> createState() =>
      _SpectrumTimeRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumTimeRangePickerState extends State<SpectrumTimeRangePicker> {
  // What it shows, and what the app was given: of the same time twice, null.
  late RawTimeRange? _shown = widget.value, _given = widget.value;

  @override
  void didUpdateWidget(SpectrumTimeRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _given) _shown = _given = widget.value;
  }

  void _typed(RawTimeRange? range) {
    setState(() => _shown = range);
    final next = range == null || range.isEmpty ? null : range;
    if (next == _given) return;
    _given = next;
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, widget.size);
    final layers = [widget.style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = widget.onChanged != null;
    final look = _Look(layers, own, enabled);
    final words = RawPeriodWords.of(context);
    final range = _shown;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        widget.errorText ?? (isWrong ? words.sameTimesLabel : null);
    return spectrumField(
      size: own,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: enabled,
      child: SpectrumFieldShell(
        layers: layers,
        size: own,
        enabled: enabled,
        isError: errorText != null,
        // On one line, or under one another where that is too long.
        child: RawWrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            RawTimeRangeField(
              value: range,
              onChanged: enabled ? _typed : null,
              alwaysUse24HourFormat:
                  widget.alwaysUse24HourFormat ??
                  MediaQuery.alwaysUse24HourFormatOf(context),
              semanticLabel: widget.semanticLabel ?? widget.labelText,
              literalBuilder: look.literal,
              segmentBuilder: look.segment,
              separatorBuilder: look.between,
            ),
            if (range != null && !isWrong)
              // A screen reader hears it with the range.
              ExcludeSemantics(
                child: look.note(
                  context,
                  [
                    words.durationLabel(range.duration),
                    if (range.endsNextDay) words.nextDayLabel,
                  ].join(' · '),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Whether a [unit] is typed into the field, and not only chosen.
bool _isTyped(RawCalendarUnit unit) =>
    unit == RawCalendarUnit.day || unit == RawCalendarUnit.month;

String _textOf(
  BuildContext context,
  DateTime day,
  RawCalendarUnit unit, {
  required int? firstWeekday,
  bool? showWeekNumbers,
}) => RawPeriodWords.of(context).dateLabel(
  day,
  unit: unit,
  firstWeekday: firstWeekday,
  numbersWeeks: showWeekNumbers ?? true,
);

// The parts of a date or a time on one line.
Widget _line(BuildContext context, Set<WidgetState> states, Widget segments) =>
    segments;

Widget _days(
  _Look look, {
  required DateTime? value,
  required ValueChanged<DateTime?>? onChanged,
  required DateTime? firstDate,
  required DateTime? lastDate,
  bool showDay = true,
  required String? semanticLabel,
}) => RawDateField(
  value: value,
  showDay: showDay,
  onChanged: onChanged,
  firstDate: firstDate,
  lastDate: lastDate,
  semanticLabel: semanticLabel,
  frameBuilder: _line,
  literalBuilder: look.literal,
  segmentBuilder: look.segment,
);

// How the parts of a date or a time look in a field.
class _Look {
  const _Look(this.layers, this.size, this.enabled);

  final List<SpectrumStyle?> layers;
  final SpectrumSize size;
  final bool enabled;

  SpectrumPart _part(BuildContext context) => SpectrumPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  }, size: size);

  Widget literal(BuildContext context, String words) {
    final part = _part(context);
    return Text(words, style: part.text(part.words, part.ink(part.inkOwn)));
  }

  // Between the two ends of a range.
  Widget between(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: ExcludeSemantics(child: literal(context, '–')),
  );

  // What is chosen and can't be typed, as high as the field to press.
  Widget chosen(BuildContext context, String words) => SizedBox(
    height: math.max(_part(context).heightOf(context) - 4, 0),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: literal(context, words),
    ),
  );

  // Something about the value, after it.
  Widget note(BuildContext context, String words) {
    final part = _part(context);
    return Text(
      words,
      style: part.text(part.words, enabled ? part.colors.detail : part.inkOwn),
    );
  }

  // One part: the day, the hour. The one the keys go to is blue.
  Widget segment(BuildContext context, RawDateSegmentDetails segment) {
    final part = _part(context);
    final here = segment.states.contains(WidgetState.focused);
    return SizedBox(
      // As high as the field to press.
      height: math.max(part.heightOf(context) - 4, 0),
      child: Center(
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: here ? part.colors.palette[SpectrumHue.blue][800] : null,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Text(
              segment.text,
              style: part.text(
                part.words,
                here ? const Color(0xFFFFFFFF) : part.ink(part.inkOwn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A field with the entries [child], whose key opens [calendar] under it.
class _Opens extends StatelessWidget {
  const _Opens({
    required this.look,
    required this.isError,
    this.isTyped = true,
    required this.calendar,
    required this.child,
  });

  final _Look look;
  final bool isError;

  // Whether people can type in it too. Else a press anywhere opens it.
  final bool isTyped;
  final Widget Function(BuildContext context, VoidCallback close) calendar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = look._part(context);
    return RawPopover(
      motion: spectrumOpeningMotion,
      semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
      placement: const RawPopoverPlacement(
        gap: 8,
        margin: 12,
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        maxWidth: 720,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => SpectrumFieldShell(
        layers: look.layers,
        size: look.size,
        enabled: look.enabled,
        isError: isError,
        padding: EdgeInsetsDirectional.only(
          start: part.edge,
          end: spectrumFieldKeysEnd(part),
        ),
        trailing: RawButton(
          onPressed: look.enabled ? anchor.toggle : null,
          expanded: anchor.isOpen,
          semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
          mouseCursor: SpectrumPart.cursor(look.layers, enabled: look.enabled),
          builder: (context, states, _) => SpectrumFieldKey(
            sign: const SpectrumIcon(SpectrumIcons.calendar),
            states: {...states, if (anchor.isOpen) WidgetState.hovered},
            size: look.size,
          ),
        ),
        child: _pressed(
          onPressed: isTyped || !look.enabled ? null : anchor.toggle,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
      overlayBuilder: (context, info) => ConstrainedBox(
        constraints: BoxConstraints.loose(
          Size(_widest(info), info.maxSize.height),
        ),
        child: SpectrumFloating(
          info: info,
          layers: [SpectrumTheme.of(context).popoverStyle],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: SingleChildScrollView(child: calendar(context, info.close)),
        ),
      ),
    );
  }

  // For the pointer: the keyboard and a screen reader have the button.
  static Widget _pressed({
    required VoidCallback? onPressed,
    required Widget child,
  }) => onPressed == null
      ? child
      : MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onPressed,
            child: child,
          ),
        );
}
