// Calendar and clock choices, with the same soft cells and raised sheets.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'controls.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'entries.dart';
import 'fields.dart' show NeumorphicFormField;
import 'helpers/cell_bank.dart'
    show neumorphicControlWidth, neumorphicWideButtonSpace;
import 'localizations.dart';
import 'raised.dart';
import 'chrome_metrics.dart';
import 'theme.dart';
import 'helpers/reach.dart' show neumorphicAtEnd;
import 'helpers/day_face.dart';
import 'helpers/eased_lines.dart';
import 'helpers/error_line.dart';
import 'helpers/out_of_use.dart';
import 'helpers/moulded.dart';
import 'helpers/icon_slot.dart';

import 'package:ui_core/ui_core.dart';

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);
bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;
DateTime _clampDay(DateTime date, DateTime first, DateTime last) =>
    date.isBefore(first)
    ? first
    : date.isAfter(last)
    ? last
    : date;

/// A month of soft day cells. Arrow keys move focus; Enter or Space selects.
/// Page Up and Page Down change months, Home and End move within the week.
///
/// ```dart
/// NeumorphicDatePicker(value: date, onChanged: chooseDate)
/// ```
class NeumorphicDatePicker extends StatefulWidget {
  /// Creates a [NeumorphicDatePicker].
  const NeumorphicDatePicker({
    super.key,
    this.value,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.autofocus = false,
    this.style,
    this.errorText,
  });

  /// What is wrong, said under the calendar as a field says it: the look's error mark leads the words, and a screen
  /// reader hears the calendar as invalid, the words as its hint. Inside a [NeumorphicFormField], leave it null and give
  /// the field the error.
  final String? errorText;

  /// Day cells before the date-picker component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The selected date, or null for no selection.
  final DateTime? value;

  /// The first selectable date; null uses 1 January 1900.
  final DateTime? firstDate;

  /// The last selectable date; null uses 31 December 2100.
  final DateTime? lastDate;

  /// The date used for the today marker, or the current date when null.
  final DateTime? currentDate;

  /// Whether the chosen day (else today, within the bounds) takes the focus as the picker mounts, as
  /// `RawCalendarDatePicker(autofocus:)` does. [showNeumorphicDatePicker] sets it.
  final bool autofocus;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<DateTime>? onChanged;
  @override
  State<NeumorphicDatePicker> createState() => _NeumorphicDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      );
  }
}

/// The most a month stands wide in a wide column: seven days of the medium line ([NeumorphicChromeMetrics.lineOf]).
double _monthMost(BuildContext context) =>
    7 * NeumorphicChromeMetrics.lineOf(context);

class _NeumorphicDatePickerState extends State<NeumorphicDatePicker> {
  final _nodes = List.generate(31, (_) => FocusNode());
  late DateTime _month, _focused;

  // A day that arrives under a still pointer (the month opened in a sheet where the pointer rested) stays at rest until
  // the pointer moves, as an open list's row does: otherwise a day would show hover with the pointer elsewhere.
  var _pointerMoved = false;
  DateTime get _first => _day(widget.firstDate ?? DateTime(1900));
  DateTime get _last => _day(widget.lastDate ?? DateTime(2100, 12, 31));
  DateTime get _today => _day(widget.currentDate ?? DateTime.now());
  void _validate() {
    if (_first.isAfter(_last)) {
      throw ArgumentError('first must not be after last');
    }
    if (widget.value != null &&
        (_day(widget.value!).isBefore(_first) ||
            _day(widget.value!).isAfter(_last))) {
      throw ArgumentError.value(
        widget.value,
        'value',
        'must be between first and last',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _validate();
    _focused = _clampDay(_day(widget.value ?? _today), _first, _last);
    _month = DateTime(_focused.year, _focused.month);
  }

  @override
  void didUpdateWidget(NeumorphicDatePicker old) {
    super.didUpdateWidget(old);
    _validate();
    if (widget.value != old.value && widget.value != null) {
      _focused = _day(widget.value!);
      _month = DateTime(_focused.year, _focused.month);
    } else if (widget.firstDate != old.firstDate ||
        widget.lastDate != old.lastDate) {
      _focused = _clampDay(_focused, _first, _last);
      _month = DateTime(_focused.year, _focused.month);
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _move(DateTime target, {bool requestFocus = true}) {
    target = _clampDay(target, _first, _last);
    setState(() {
      _focused = target;
      _month = DateTime(target.year, target.month);
    });
    if (requestFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final node = _nodes[_focused.day - 1];
        node.requestFocus();
        if (node.context != null) {
          Scrollable.ensureVisible(
            node.context!,
            duration: NeumorphicMotion.of(context).move,
          );
        }
      });
    }
  }

  DateTime _inMonth(DateTime date, int delta) {
    final target = DateTime(date.year, date.month + delta);
    return DateTime(
      target.year,
      target.month,
      math.min(date.day, DateTime(target.year, target.month + 1, 0).day),
    );
  }

  KeyEventResult _key(DateTime date, KeyEvent event) {
    if (widget.onChanged == null ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final first = NeumorphicLocalizations.of(context).firstDayOfWeek;
    final offset = (date.weekday - first + 7) % 7;
    final key = event.logicalKey;
    final target = switch (key) {
      LogicalKeyboardKey.arrowLeft => DateTime(
        date.year,
        date.month,
        date.day + (rtl ? 1 : -1),
      ),
      LogicalKeyboardKey.arrowRight => DateTime(
        date.year,
        date.month,
        date.day + (rtl ? -1 : 1),
      ),
      LogicalKeyboardKey.arrowUp => DateTime(
        date.year,
        date.month,
        date.day - 7,
      ),
      LogicalKeyboardKey.arrowDown => DateTime(
        date.year,
        date.month,
        date.day + 7,
      ),
      LogicalKeyboardKey.home => DateTime(
        date.year,
        date.month,
        date.day - offset,
      ),
      LogicalKeyboardKey.end => DateTime(
        date.year,
        date.month,
        date.day + 6 - offset,
      ),
      LogicalKeyboardKey.pageUp => _inMonth(date, -1),
      LogicalKeyboardKey.pageDown => _inMonth(date, 1),
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    _move(target);
    return KeyEventResult.handled;
  }

  // From a medium window up the month keeps its seven days' width (7 medium lines), at the start of its column, never cut;
  // on a phone it spans the column.
  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the look's mark leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return NeumorphicFormField(
      errorText: errorText,
      enabled: widget.onChanged != null,
      group: true,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  // Its figures grow with the text only so far (1.3), as the calendar's do: at twice the text its days would run
  // together (2324252627) and its chosen day outgrow its cell.
  Widget _built(BuildContext context) => neumorphicWideButtonSpace(
    AlignmentDirectional.topStart,
    Listener(
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onPointerHover: (event) {
        if (event.kind == PointerDeviceKind.touch) return;
        if (!_pointerMoved) setState(() => _pointerMoved = true);
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(builder: _picker),
      ),
    ),
    most: _monthMost(context),
  );

  Widget _picker(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final firstWeekday = words.firstDayOfWeek;
    final lead = (_month.weekday - firstWeekday + 7) % 7;
    final length = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((lead + length) / 7).ceil();
    final previous = DateTime(_month.year, _month.month - 1);
    final next = DateTime(_month.year, _month.month + 1);
    final canPrevious = !DateTime(
      previous.year,
      previous.month + 1,
      0,
    ).isBefore(_first);
    final canNext = !next.isAfter(_last);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            NeumorphicIconButton(
              neumorphicGlyph(context, RawGlyph.chevronStart),
              semanticLabel: words.previousMonth,
              onPressed: widget.onChanged == null || !canPrevious
                  ? null
                  : () => _move(_inMonth(_focused, -1), requestFocus: false),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                header: true,
                child: Text(
                  words.formatMonthYear(_month),
                  style: t.textTheme.title,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            neumorphicAtEnd(
              NeumorphicIconButton(
                neumorphicGlyph(context, RawGlyph.chevronEnd),
                semanticLabel: words.nextMonth,
                onPressed: widget.onChanged == null || !canNext
                    ? null
                    : () => _move(_inMonth(_focused, 1), requestFocus: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final available = box.hasBoundedWidth ? box.maxWidth : 350.0;
            final look = neumorphicStyleOf([
              widget.style,
              t.datePickerStyle,
            ], const {});
            final inset = (look.shape ?? t.shapes.corner(t.shapes.cap))
                .dimensions
                .resolve(Directionality.of(context));
            final pad =
                look.padding(Directionality.of(context)) ?? EdgeInsets.zero;
            final width = math.max(
              7.0 *
                  math.max(
                    NeumorphicChromeMetrics.lineOf(context),
                    math.max(
                      look.minimumSize?.width ?? 0.0,
                      28.0 + inset.horizontal + pad.horizontal,
                    ),
                  ),
              available,
            );
            final cellWidth = width / 7;
            final cellHeight = math.max(
              // A day is a key in a row: it stands at the medium line, as a button beside it would.
              math.max(
                NeumorphicChromeMetrics.lineOf(context),
                look.minimumSize?.height ?? 0.0,
              ),
              MediaQuery.textScalerOf(context)
                      .scale(look.textStyle?.fontSize ?? 22) +
                  14 +
                  inset.vertical +
                  pad.vertical,
            );
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  words.weekdaysShort[(firstWeekday - 1 + i) %
                                      7],
                                  style: t.textTheme.micro,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (var row = 0; row < rows; row++)
                      Row(
                        children: [
                          for (var col = 0; col < 7; col++)
                            Builder(
                              builder: (context) {
                                final day = row * 7 + col - lead + 1;
                                if (day < 1 || day > length) {
                                  return SizedBox(
                                    width: cellWidth,
                                    height: cellHeight,
                                  );
                                }
                                final date = DateTime(
                                  _month.year,
                                  _month.month,
                                  day,
                                );
                                final selected = _sameDay(date, widget.value),
                                    today = _sameDay(date, _today);
                                final enabled =
                                    widget.onChanged != null &&
                                    !date.isBefore(_first) &&
                                    !date.isAfter(_last);
                                final node = _nodes[day - 1];
                                node.skipTraversal = !_sameDay(date, _focused);
                                return SizedBox(
                                  width: cellWidth,
                                  height: cellHeight,
                                  child: NeumorphicTap(
                                    style: widget.style,
                                    themeStyle: t.datePickerStyle,
                                    shape: t.shapes.corner(t.shapes.cap),
                                    focusNode: node,
                                    autofocus:
                                        widget.autofocus &&
                                        _sameDay(date, _focused),
                                    focusInset: 2,
                                    radius: t.shapes.cap,
                                    onKeyEvent: (_, event) => _key(date, event),
                                    selected: selected,
                                    semanticLabel:
                                        '${words.formatFullDate(date)}${today ? ', ${words.today}' : ''}',
                                    onPressed: !enabled
                                        ? null
                                        : () {
                                            _focused = date;
                                            widget.onChanged!(date);
                                          },
                                    child: Builder(
                                      builder: (context) {
                                        final states = {
                                          ...NeumorphicStatesScope.of(context),
                                          if (selected) WidgetState.selected,
                                          if (!enabled) WidgetState.disabled,
                                        };
                                        if (!_pointerMoved) {
                                          states.remove(WidgetState.hovered);
                                        }
                                        final look = neumorphicStyleOf([
                                          widget.style,
                                          t.datePickerStyle,
                                        ], states);
                                        return Padding(
                                          padding: const EdgeInsets.all(2),
                                          child: NeumorphicOutOfUse(
                                            off: !enabled,
                                            // A figure on the picker's surface; the chosen day alone is a
                                            // well, today only its figure and underline in the pigment.
                                            child: NeumorphicDaySurface(
                                              style: widget.style,
                                              themeStyle: t.datePickerStyle,
                                              shape: t.shapes.corner(
                                                t.shapes.cap,
                                              ),
                                              states: states,
                                              hovered: states.contains(
                                                WidgetState.hovered,
                                              ),
                                              pressed: states.contains(
                                                WidgetState.pressed,
                                              ),
                                              chosen: selected,
                                              child: Center(
                                                // The figure on the face's middle, its mark hung under it (as the calendar's day).
                                                child: Stack(
                                                  clipBehavior: Clip.none,
                                                  alignment: Alignment.center,
                                                  children: [
                                                    Text(
                                                      words.formatDay(date),
                                                      style: t.textTheme.body
                                                          .copyWith(
                                                            color:
                                                                selected ||
                                                                    today
                                                                ? t
                                                                      .colors
                                                                      .pigmentText
                                                                : null,
                                                            fontWeight:
                                                                selected ||
                                                                    today
                                                                ? FontWeight
                                                                      .w800
                                                                : FontWeight
                                                                      .w500,
                                                          )
                                                          .merge(look.textStyle)
                                                          .copyWith(
                                                            color: look
                                                                .foregroundColor,
                                                          ),
                                                    ),
                                                    PositionedDirectional(
                                                      start: -8,
                                                      end: -8,
                                                      bottom: -6,
                                                      height: 6,
                                                      child: SizedBox(
                                                        height: 6,
                                                        child: Center(
                                                          child: SizedBox(
                                                            width: 8,
                                                            height: 2,
                                                            child: ColoredBox(
                                                              color: today
                                                                  ? t
                                                                        .colors
                                                                        .pigment
                                                                  : const Color(
                                                                      0x00000000,
                                                                    ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// A time of day independent of Material's TimeOfDay.
@immutable
class NeumorphicTime {
  /// Creates a [NeumorphicTime].
  const NeumorphicTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour in the 24-hour range 0 through 23.
  final int hour;

  /// The minute in the range 0 through 59.
  final int minute;

  /// Returns a time with the supplied clock fields replaced.
  NeumorphicTime copyWith({int? hour, int? minute}) =>
      NeumorphicTime(hour ?? this.hour, minute ?? this.minute);

  /// Formats this time using the supplied localizations and clock convention.
  String format({
    bool twentyFour = false,
    NeumorphicLocalizations? localizations,
  }) {
    final words = localizations ?? const NeumorphicLocalizationsEn();
    if (twentyFour) {
      // The standalone value works before an app loads intl date symbols.
      // An installed delegate still owns its locale's time pattern.
      if (localizations != null) {
        return words.formatTime(DateTime(2000, 1, 1, hour, minute));
      }
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    }
    final h = words.formatNumber(hour % 12 == 0 ? 12 : hour % 12);
    final m = words.formatNumber(minute).padLeft(2, words.formatNumber(0));
    return '$h:$m ${hour < 12 ? words.am : words.pm}';
  }

  @override
  bool operator ==(Object other) =>
      other is NeumorphicTime && other.hour == hour && other.minute == minute;
  @override
  int get hashCode => Object.hash(hour, minute);
}

/// A clock value chosen from moulded hour and minute banks, with a 12/24-hour mode.
///
/// ```dart
/// NeumorphicTimePicker(value: time, minuteStep: 15, onChanged: choose)
/// ```
class NeumorphicTimePicker extends StatelessWidget {
  /// Creates a [NeumorphicTimePicker].
  const NeumorphicTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.minuteStep = 5,
    this.twentyFour,
    this.hourLabel,
    this.minuteLabel,
    this.periodLabel,
    this.style,
    this.errorText,
  }) : assert(minuteStep > 0 && minuteStep <= 30 && 60 % minuteStep == 0);

  /// What is wrong, said under the picker as a field says it: the look's error mark leads the words, and a screen
  /// reader hears the picker as invalid, the words as its hint. Inside a [NeumorphicFormField], leave it null and give
  /// the field the error.
  final String? errorText;

  /// Hour, minute and period cells before the time-picker theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The selected time, or null for no selection.
  final NeumorphicTime? value;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<NeumorphicTime>? onChanged;

  /// The interval between selectable minutes.
  final int minuteStep;

  /// Whether to use 24-hour time; null follows the media query.
  final bool? twentyFour;

  /// An optional localized label for the hour group.
  final String? hourLabel;

  /// An optional localized label for the minute group.
  final String? minuteLabel;

  /// An optional localized label for the AM/PM group.
  final String? periodLabel;
  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the look's mark leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return NeumorphicFormField(
      errorText: errorText,
      enabled: onChanged != null,
      group: true,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  Widget _built(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final partStyle = NeumorphicStyle.layered([style, t.timePickerStyle]);
    final words = NeumorphicLocalizations.of(context);
    // The figures in the app's digits (ui_core's formatHour, formatMinute
    // and formatDecimal), as the calendar's days are: intl's Arabic writes
    // Western digits, and with no delegate the words above are English's.
    final digits = RawWidgetsLocalizations.of(context);
    final time = value ?? const NeumorphicTime(12, 0);
    final fullDay = twentyFour ?? MediaQuery.alwaysUse24HourFormatOf(context);
    String minuteOf(int minute) =>
        digits.formatMinute(RawTimeOfDay(hour: 0, minute: minute));
    // The heading: "09:05" on the 24-hour face, "9:05 AM" on the 12-hour
    // one; the half day's words are the look's.
    String heading(NeumorphicTime v) {
      final at = RawTimeOfDay(hour: v.hour, minute: v.minute);
      if (fullDay) {
        return '${digits.formatHour(at, alwaysUse24HourFormat: true)}:'
            '${digits.formatMinute(at)}';
      }
      return '${digits.formatDecimal(at.hourOfPeriod)}:'
          '${digits.formatMinute(at)} ${at.isPm ? words.pm : words.am}';
    }

    final minutes = {
      for (var i = 0; i < 60; i += minuteStep) i,
      if (value != null) value!.minute,
    }.toList()..sort();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            value == null ? words.chooseTime : heading(value!),
            style: t.textTheme.page,
            // On the column's edge, as the hour and minute rows under it start.
            textAlign: TextAlign.start,
          ),
        ),
        const SizedBox(height: 20),
        Text(hourLabel ?? words.hour, style: t.textTheme.caption),
        const SizedBox(height: 8),
        NeumorphicSegmentedButton<int>(
          style: partStyle,
          semanticLabel: hourLabel ?? words.hour,
          value: value == null
              ? null
              : fullDay
              ? time.hour
              : time.hour % 12,
          segments: [
            for (var hour = 0; hour < (fullDay ? 24 : 12); hour++)
              NeumorphicButtonSegment(
                hour,
                label: Text(
                  digits.formatDecimal(!fullDay && hour == 0 ? 12 : hour),
                ),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (hour) => onChanged!(
                  time.copyWith(
                    hour: fullDay ? hour : hour + (time.hour >= 12 ? 12 : 0),
                  ),
                ),
        ),
        const SizedBox(height: 20),
        Text(minuteLabel ?? words.minute, style: t.textTheme.caption),
        const SizedBox(height: 8),
        NeumorphicSegmentedButton<int>(
          style: partStyle,
          semanticLabel: minuteLabel ?? words.minute,
          value: value?.minute,
          segments: [
            for (final minute in minutes)
              NeumorphicButtonSegment(minute, label: Text(minuteOf(minute))),
          ],
          onChanged: onChanged == null
              ? null
              : (minute) => onChanged!(time.copyWith(minute: minute)),
        ),
        if (!fullDay) ...[
          const SizedBox(height: 20),
          Text(periodLabel ?? words.period, style: t.textTheme.caption),
          const SizedBox(height: 8),
          NeumorphicSegmentedButton<int>(
            style: partStyle,
            semanticLabel: periodLabel ?? words.period,
            value: value == null ? null : time.hour ~/ 12,
            segments: [
              NeumorphicButtonSegment(0, label: Text(words.am)),
              NeumorphicButtonSegment(1, label: Text(words.pm)),
            ],
            onChanged: onChanged == null
                ? null
                : (period) => onChanged!(
                    time.copyWith(hour: time.hour % 12 + period * 12),
                  ),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicTime>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<NeumorphicTime>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5))
      ..add(
        DiagnosticsProperty<bool>('twentyFour', twentyFour, defaultValue: null),
      )
      ..add(StringProperty('hourLabel', hourLabel, defaultValue: null))
      ..add(StringProperty('minuteLabel', minuteLabel, defaultValue: null))
      ..add(StringProperty('periodLabel', periodLabel, defaultValue: null));
  }
}

/// Raises a calendar in a sheet and returns its value only when confirmed.
/// [currentDate] sets the day marked as current and the initial selection when [value]
/// is omitted. By default the sheet uses the device date when opened.
///
/// ```dart
/// final date = await showNeumorphicDatePicker(context, value: selected);
/// ```
///
/// [style] reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
/// `tapTargetSize`.
Future<DateTime?> showNeumorphicDatePicker(
  BuildContext context, {
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? currentDate,
  String? title,
  String? confirmLabel,
  String? cancelLabel,
  bool useRootNavigator = true,
  NeumorphicStyle? style,
}) {
  final start = _day(firstDate ?? DateTime(1900)),
      end = _day(lastDate ?? DateTime(2100, 12, 31));
  if (start.isAfter(end)) throw ArgumentError('first must not be after last');
  final current = _day(currentDate ?? DateTime.now());
  var selected = _clampDay(_day(value ?? current), start, end);
  final words = NeumorphicLocalizations.of(context);
  return showNeumorphicBottomSheet<DateTime>(
    context,
    useRootNavigator: useRootNavigator,
    // Where the sheet's column would hold the month at a control's width (from a medium window up), the sheet narrows
    // round the month instead, so the month spans it, rather than stopping two thirds across a desk's dialog with its
    // arrows short of the close button.
    builder: (context) => LayoutBuilder(
      builder: (context, box) {
        // The sheet's body keeps 20 each side.
        const inset = 40.0;
        final room = box.maxWidth - inset;
        final most = _monthMost(context);
        final month = box.hasBoundedWidth && room > most * 1.5
            ? neumorphicControlWidth(context, room, most)
            : room;
        final sheet = StatefulBuilder(
          builder: (context, setState) => NeumorphicBottomSheet(
            title: Text(title ?? words.chooseDate),
            actions: [
              NeumorphicButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(cancelLabel ?? words.cancel),
              ),
              NeumorphicButton.filled(
                onPressed: () => Navigator.of(context).pop(selected),
                child: Text(confirmLabel ?? words.choose),
              ),
            ],
            child: NeumorphicDatePicker(
              autofocus: true,
              style: style,
              value: selected,
              firstDate: start,
              lastDate: end,
              currentDate: current,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        );
        return month < room
            ? SizedBox(width: month + inset, child: sheet)
            : sheet;
      },
    ),
  );
}

/// A day and a time typed in a field's groove: the date's figures, then the
/// clock's, the one the keys are on lifted in the quiet tint as selected
/// text is, the label over the groove lit while the keys are in it. The
/// calendar key at the groove's end raises the month and the time in a sheet;
/// its filled OK sets both at once, Cancel or Escape leaves the value as it
/// was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the sheet offers before one is set
/// (null leaves it to be typed).
///
/// ```dart
/// NeumorphicDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class NeumorphicDateTimePicker extends StatelessWidget {
  /// A date-time field named [labelText]; a null [onChanged] puts it out of
  /// use.
  const NeumorphicDateTimePicker({
    super.key,
    required this.labelText,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectable,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The field's name, over the groove.
  final String labelText;

  /// The moment; null while a figure is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null when a figure is cleared.
  /// Null puts the field out of use.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The time the sheet offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// Help under the groove.
  final String? helperText;

  /// What is wrong, under the groove after the mark.
  final String? errorText;

  /// The day the sheet's month marks as today; the clock's when null.
  final DateTime? currentDate;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus as it first shows, on its first figure.
  final bool autofocus;

  /// The groove's slots, over [NeumorphicThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  // The groove a text field sinks, the figures in it; [label] over it,
  // lit while the keys are in it; [trailing] at its end.
  ({
    RawDateFieldFrameBuilder frame,
    RawDateLiteralBuilder literal,
    RawDateSegmentBuilder segment,
  })
  _groove(
    BuildContext context, {
    required bool enabled,
    String? label,
    required Widget trailing,
  }) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final figures = t.textTheme.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return (
      frame: (context, states, segments) {
        final all = {
          ...states,
          if (errorText != null || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
        };
        final box = NeumorphicOutOfUse(
          off: !enabled,
          child: NeumorphicFieldBox(
            style: style,
            states: all,
            child: Padding(
              padding: t.density.padding(
                const EdgeInsets.symmetric(vertical: 6),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: segments,
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing,
                ],
              ),
            ),
          ),
        );
        if (label == null) return box;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The one label style, lit in the pigment's ink while focused,
            // as a text field's.
            NeumorphicFieldLabel(
              focused: enabled && states.contains(WidgetState.focused),
              style: t.textTheme.caption.copyWith(fontWeight: FontWeight.w700),
              child: ExcludeSemantics(child: Text(label)),
            ),
            const SizedBox(height: 8),
            box,
          ],
        );
      },
      literal: (context, literal) =>
          Text(literal, style: figures.copyWith(color: c.textSecondary)),
      segment: (context, segment) {
        final on = enabled && segment.states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: on ? c.quiet.withValues(alpha: .45) : null,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              segment.text,
              style: figures.copyWith(
                color: segment.isPlaceholder ? c.textTertiary : c.text,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _open(BuildContext context) async {
    final words = NeumorphicLocalizations.of(context);
    final raw = RawWidgetsLocalizations.of(context);
    final when = await showNeumorphicBottomSheet<DateTime>(
      context,
      builder: (context) => LayoutBuilder(
        builder: (context, box) {
          // As the date sheet: where the column would hold the month at a
          // control's width, the sheet narrows round the month.
          const inset = 40.0;
          final room = box.maxWidth - inset;
          final most = _monthMost(context);
          final month = box.hasBoundedWidth && room > most * 1.5
              ? neumorphicControlWidth(context, room, most)
              : room;
          final sheet = RawDateTimePicker(
            initialValue: value,
            initialTime: initialTime,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            selectable: selectable,
            onCancel: () => Navigator.of(context).pop(),
            onCommit: (when) => Navigator.of(context).pop(when),
            builder: (context, picker) {
              final time = _groove(
                context,
                enabled: true,
                trailing: neumorphicGlyph(
                  context,
                  RawGlyph.clock,
                  size: 18,
                  color: NeumorphicTheme.of(context).colors.textSecondary,
                ),
              );
              return NeumorphicBottomSheet(
                title: Text(labelText),
                actions: [
                  NeumorphicButton(
                    onPressed: picker.cancel,
                    child: Text(words.cancel),
                  ),
                  NeumorphicButton.filled(
                    onPressed: picker.commit,
                    child: Text(raw.okButtonLabel),
                  ),
                ],
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NeumorphicDatePicker(
                      autofocus: true,
                      style: style,
                      value: picker.calendar.selectedDate,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      currentDate: currentDate,
                      onChanged: picker.calendar.select,
                    ),
                    const SizedBox(height: 16),
                    RawTimeField(
                      value: picker.time,
                      onChanged: picker.onTimeChanged,
                      onEditingComplete: picker.commit,
                      alwaysUse24HourFormat: alwaysUse24HourFormat,
                      semanticLabel: raw.timePickerInputHelpText,
                      frameBuilder: time.frame,
                      literalBuilder: time.literal,
                      segmentBuilder: time.segment,
                    ),
                  ],
                ),
              );
            },
          );
          return month < room
              ? SizedBox(width: month + inset, child: sheet)
              : sheet;
        },
      ),
    );
    if (when != null) onChanged?.call(when);
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final enabled = onChanged != null;
    final groove = _groove(
      context,
      enabled: enabled,
      label: labelText,
      trailing: NeumorphicIconButton(
        neumorphicGlyph(
          context,
          RawGlyph.calendar,
          size: 18,
          color: t.colors.textSecondary,
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
        size: 36,
        onPressed: enabled ? () => _open(context) : null,
      ),
    );
    return RawInputDecorator(
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          parts.control,
          // The help or the failure eases in under the groove.
          NeumorphicHintSlot(
            child: errorText != null
                ? NeumorphicErrorLine(live: false, child: parts.error!)
                : helperText != null
                ? DefaultTextStyle.merge(
                    style: t.textTheme.caption,
                    child: parts.helper!,
                  )
                : null,
          ),
        ],
      ),
      child: RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText,
        autofocus: autofocus,
        frameBuilder: groove.frame,
        literalBuilder: groove.literal,
        segmentBuilder: groove.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: 4,
        separatorBuilder: (context) => const SizedBox(width: 14),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Raises a clock in a sheet and returns its value only when confirmed.
///
/// ```dart
/// final time = await showNeumorphicTimePicker(context, value: selected);
/// ```
///
/// [style] reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
/// `tapTargetSize`.
Future<NeumorphicTime?> showNeumorphicTimePicker(
  BuildContext context, {
  NeumorphicTime? value,
  int minuteStep = 5,
  bool? twentyFour,
  String? title,
  String? confirmLabel,
  String? cancelLabel,
  bool useRootNavigator = true,
  NeumorphicStyle? style,
}) {
  final now = DateTime.now();
  var selected = value ?? NeumorphicTime(now.hour, now.minute);
  final words = NeumorphicLocalizations.of(context);
  return showNeumorphicBottomSheet<NeumorphicTime>(
    context,
    useRootNavigator: useRootNavigator,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => NeumorphicBottomSheet(
        title: Text(title ?? words.chooseTime),
        actions: [
          NeumorphicButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(cancelLabel ?? words.cancel),
          ),
          NeumorphicButton.filled(
            onPressed: () => Navigator.of(context).pop(selected),
            child: Text(confirmLabel ?? words.choose),
          ),
        ],
        child: NeumorphicTimePicker(
          style: style,
          value: selected,
          minuteStep: minuteStep,
          twentyFour: twentyFour,
          onChanged: (v) => setState(() => selected = v),
        ),
      ),
    ),
  );
}
