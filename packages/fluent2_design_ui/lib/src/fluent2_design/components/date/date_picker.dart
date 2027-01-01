import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/calendar.dart';
import '../../parts/corners.dart';
import '../../parts/mobile.dart';
import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/measure.dart';
import '../../parts/own_words.dart';
import '../../theme.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';

import '../../styled.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';

// The calendar's own idea of a day: midnight, local, as its controller holds one.
DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A month from which the user picks a day. For a form, use [Fluent2DatePicker].
///
/// A press on the name of the month leads to the other months, and from there to other years. With another [unit] the
/// user picks a whole week, a month, a quarter or a year.
///
/// ```dart
/// Fluent2Calendar(value: due, marks: {DateTime(2026, 11, 12)}, onChanged: (d) => setState(() => due = d))
/// ```
class Fluent2Calendar extends StatefulWidget {
  /// A calendar with [value] selected.
  const Fluent2Calendar({
    required this.value,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.month,
    this.today,
    this.firstDate,
    this.lastDate,
    this.selectable,
    this.marks = const {},
    this.showAdjacent = true,
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.focusNode,
    this.style,
    super.key,
  }) : days = null,
       onDaysChanged = null;

  /// A calendar for several days: a press adds one or takes it away.
  ///
  /// ```dart
  /// Fluent2Calendar.multiple(days: offDays, onDaysChanged: (days) => setState(() => offDays = days))
  /// ```
  const Fluent2Calendar.multiple({
    required Set<DateTime> this.days,
    this.onDaysChanged,
    this.unit = RawCalendarUnit.day,
    this.month,
    this.today,
    this.firstDate,
    this.lastDate,
    this.selectable,
    this.marks = const {},
    this.showAdjacent = true,
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.focusNode,
    this.style,
    super.key,
  }) : value = null,
       onChanged = null;

  /// The selected day; null for none. Of a week, a month or a year it can be any day.
  final DateTime? value;

  /// Called with the picked day, or the first day of the picked week, month, quarter or year; null makes it a calendar
  /// to look at.
  final ValueChanged<DateTime>? onChanged;

  /// The selected days of a [Fluent2Calendar.multiple]; null for a calendar with one [value].
  final Set<DateTime>? days;

  /// Called with all selected days after a press, with [days]; null makes it a calendar to look at.
  final ValueChanged<Set<DateTime>>? onDaysChanged;

  /// What a press picks: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The month it shows first; when null, the one of [value] or of [today].
  final DateTime? month;

  /// The day marked as today; the current day when null.
  final DateTime? today;

  /// The first day that can be picked; no limit when null.
  final DateTime? firstDate;

  /// The last day that can be picked; no limit when null.
  final DateTime? lastDate;

  /// Which days from [firstDate] to [lastDate] can be picked; all when null. Of a week, a month, a quarter or a year it
  /// gets the first day.
  final bool Function(DateTime day)? selectable;

  /// The days with a dot, such as those with an event.
  final Set<DateTime> marks;

  /// Whether it shows the days of the months before and after.
  final bool showAdjacent;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday]; the one of the app's language when null.
  final int? firstDayOfWeek;

  /// Whether the number of each week stands beside it. When null, it does where the user picks weeks that begin on
  /// Monday.
  final bool? showWeekNumbers;

  /// The focus node of the days; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [Fluent2ComponentThemes.calendar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2Calendar> createState() => _Fluent2CalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<DateTime>('days', days, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<DateTime>>?>.has(
          'onDaysChanged',
          onDaysChanged,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('month', month, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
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
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(IterableProperty<DateTime>('marks', marks, defaultValue: const {}))
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showAdjacent',
          value: showAdjacent,
          ifFalse: 'showAdjacent: false',
        ),
      );
  }
}

class _Fluent2CalendarState extends State<Fluent2Calendar> {
  late RawCalendarController _cal = _make();

  // Without a callback it only shows: nothing in it can be picked.
  bool get _shows => widget.onChanged == null && widget.onDaysChanged == null;

  Iterable<DateTime> get _given => widget.days ?? [?widget.value];

  RawCalendarController _make({DateTime? month}) => RawCalendarController(
    firstDate: widget.firstDate ?? DateTime(1900),
    lastDate: widget.lastDate ?? DateTime(2199, 12, 31),
    unit: widget.unit,
    mode: widget.days == null
        ? RawCalendarMode.single
        : RawCalendarMode.multiple,
    initialMonth: month ?? widget.month,
    selectedDate: widget.value,
    selectedDates: widget.days ?? const {},
    currentDate: widget.today,
    selectable: (day) => !_shows && (widget.selectable?.call(day) ?? true),
  );

  // Whether any of its days is one that an app lets the user pick.
  bool _inBounds(RawCalendarDayDetails day) {
    final d = day.date;
    final last = switch (day.unit) {
      RawCalendarUnit.day || RawCalendarUnit.week => d,
      RawCalendarUnit.month => DateTime(d.year, d.month + 1, 0),
      RawCalendarUnit.quarter => DateTime(d.year, d.month + 3, 0),
      RawCalendarUnit.year => DateTime(d.year, 12, 31),
    };
    return (widget.firstDate == null ||
            !last.isBefore(_day(widget.firstDate!))) &&
        (widget.lastDate == null || !d.isAfter(_day(widget.lastDate!)));
  }

  // Whether what the app gives is selected and nothing else. A month can be given by
  // any of its days.
  bool get _holdsGiven {
    final held = widget.days == null
        ? [?_cal.selectedDate]
        : _cal.selectedDates;
    final found = <DateTime>{};
    for (final day in _given) {
      final details = _cal.dayOf(day, inMonth: day);
      if (!details.selected && !details.inRange) return false;
      found.add(held.lastWhere((first) => !first.isAfter(_day(day))));
    }
    return found.length == held.length;
  }

  @override
  void didUpdateWidget(Fluent2Calendar old) {
    super.didUpdateWidget(old);
    final anew =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.today != widget.today ||
        old.unit != widget.unit ||
        (old.days == null) != (widget.days == null);
    final drifted = !_holdsGiven;
    if (!anew && !drifted) return;
    // The grid lets go of the old model as it rebuilds; free it after.
    final before = _cal;
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
    if (drifted && widget.value != null) {
      // A day chosen from outside: show its month, the keyboard on it.
      _cal = _make();
    } else {
      _cal = _make(month: before.month)..focus(before.focusedDay);
    }
  }

  @override
  void dispose() {
    _cal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
    final wide = Fluent2Layout.popsOver(context);
    final marks = {for (final m in widget.marks) _day(m)};
    final numbers = fluent2NumbersWeeks(
      context,
      show: widget.showWeekNumbers,
      unit: widget.unit,
      firstDayOfWeek: widget.firstDayOfWeek,
    );
    final columns = numbers ? 8 : 7;
    String dayLabel(DateTime d) {
      final full = words.formatFullDate(d);
      return marks.contains(_day(d))
          ? Fluent2Localizations.of(context).markedDay(full)
          : full;
    }

    // A day is 32 square on the desktop, else its seventh of the room
    // between 32 and 44; under a finger at least the floor where an app
    // raises it past that, where seven fit: a day never reaches into its
    // neighbour's, where a tap would go to the wrong day.
    final touch = Fluent2Layout.padded(context);
    final target = Fluent2Layout.hitTargetOf(context);
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final calendar = LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth.isFinite
            ? box.maxWidth
            : columns * (win == null ? 40.0 : fluent2WinDayCell);
        // A whole even number of pixels, so the disc and its day's number
        // sit on whole pixels in it rather than straddling one.
        double even(double v) => (v / 2).floorToDouble() * 2;
        final growth = fluent2DayGrowth(context);
        final phone = fluent2OnMobile(t);
        final own = phone
            ? even((room / columns).clamp(32.0, 48.0))
            : win != null
            ? even((room / columns).clamp(32.0, fluent2WinDayCell))
            : wide
            ? 32.0
            : even((room / columns).clamp(32.0, 44.0));
        final usualCell = touch
            ? math.min(math.max(own, target), even(room / columns))
            : own;
        final cell = even(math.min(room / columns, usualCell + growth));
        final disc = math.max(
          0.0,
          math.min(
            cell - (win == null ? 4 : 2),
            // CalendarViewDayCell.swift: 5 round the disc in a row of 48.
            (phone
                    ? Fluent2Mobile.pick(t, 38.0, 36.0)
                    : win == null && wide && !touch
                    ? 28.0
                    : 40.0) +
                growth,
          ),
        );
        // As tall as the look's tap floor where the month is narrower than
        // seven of it.
        final row = math.max(
          phone ? Fluent2Mobile.pick(t, 48.0, cell) : cell,
          RawTapTargets.of(context).sizeOn().height,
        );
        return FocusTraversalGroup(
          policy: OrderedTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: SizedBox(
            width: cell * columns,
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: RawCalendarDatePicker(
                controller: _cal,
                focusNode: widget.focusNode,
                // The week starts where the app's localizations say
                // (RawWidgetsLocalizations.firstDayOfWeek; English is Sunday).
                showOutsideDays: widget.showAdjacent,
                firstWeekday: widget.firstDayOfWeek,
                showWeekNumbers: numbers,
                periodColumns: 4,
                onChanged: (day) {
                  widget.onChanged?.call(day);
                  widget.onDaysChanged?.call(_cal.selectedDates.toSet());
                },
                monthLabel: words.formatMonthYear,
                dayLabel: dayLabel,
                weekdayLabel: words.formatNarrowWeekday,
                headerBuilder: (context, header) =>
                    Fluent2CalendarHeading(header),
                weekBuilder: (context, week, states, days) =>
                    Fluent2CalendarWeek(states, height: disc, days: days),
                weekNumberBuilder: (context, week, label) =>
                    Fluent2WeekNumber(label, height: row),
                weekdayBuilder: (context, weekday, label) => win != null
                    ? Padding(
                        // CalendarViewWeekDayPadding and -Margin.
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Text(
                          Fluent2Localizations.of(context)
                              .weekdaysShort[weekday - 1],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          softWrap: false,
                          style: t.caption1Strong.c(win.textFillColorPrimary),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.only(bottom: t.spacing.xs),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: t.caption1Strong.c(c.neutralForeground2),
                        ),
                      ),
                dayBuilder: (context, day, states) {
                  // The months over the days of a calendar to look at lead to
                  // others all the same.
                  final shows = _shows && day.unit == widget.unit;
                  final live = shows ? _inBounds(day) : day.enabled;
                  return switch (day.unit) {
                    RawCalendarUnit.day || RawCalendarUnit.week => _Day(
                      day: day,
                      states: states,
                      size: Size(cell, row),
                      disc: disc,
                      marked: marks.contains(day.date),
                      live: live,
                      shows: shows,
                      struck: !live && !shows && _inBounds(day),
                    ),
                    _ => Fluent2CalendarPeriod(
                      day,
                      states,
                      live: live,
                      shows: shows,
                    ),
                  };
                },
              ),
            ),
          ),
        );
      },
    );
    if (win == null || Fluent2CalendarSurface.isRound(context)) return calendar;
    // CalendarViewBackground and -BorderBrush.
    final corners = BorderRadius.circular(t.radiusMedium);
    return Container(
      decoration: BoxDecoration(
        color: win.controlFillColorInputActive,
        borderRadius: corners,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: win.controlStrokeColorDefault),
        borderRadius: corners,
      ),
      child: calendar,
    );
  }
}

/// A day in the calendar.
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.size,
    required this.disc,
    required this.marked,
    required this.live,
    required this.shows,
    required this.struck,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final Size size;
  final double disc;
  final bool marked;
  final bool live;
  final bool shows;
  final bool struck;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final isToday = day.isToday;
    final off = !live;
    final phone = fluent2OnMobile(t);
    // In a whole week the highlight is the week's, and a day has only its number.
    final week = Fluent2CalendarWeek.statesOf(context);
    final chosen = week?.selected ?? day.selected;
    if (fluent2OnWindows(t)) {
      return SizedBox.fromSize(
        size: size,
        child: Center(
          child: SizedBox.square(
            dimension: disc,
            child: Fluent2WinCalendarItem(
              day.label,
              size: disc,
              press: shows ? Fluent2Press.rest : (week ?? states).press,
              live: live,
              chosen: chosen,
              isToday: isToday,
              outside: !day.inMonth,
              struck: struck,
              marked: marked,
              inWeek: week != null,
              focused: states.contains(WidgetState.focused),
            ),
          ),
        ),
      );
    }
    final colors = fluent2CalendarColors(
      t,
      press: shows ? Fluent2Press.rest : (week ?? states).press,
      live: live,
      chosen: chosen,
      isToday: isToday,
      rest: day.inMonth ? c.neutralForeground1 : c.neutralForeground3,
    );
    final ink = colors.ink;
    final fill = week != null && (phone || !isToday || off)
        ? c.transparentBackground
        : colors.fill;
    final type = isToday || (chosen && !phone) ? t.body1Strong : t.body1;
    final corner = fluent2RoundEnd(t.shapeScheme.corners, disc);
    final round = corner >= disc / 2;
    return SizedBox.fromSize(
      size: size,
      child: Center(
        child: Container(
          width: disc,
          height: disc,
          decoration: BoxDecoration(
            color: fill,
            shape: round ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: round ? null : BorderRadius.circular(corner),
            border: chosen && isToday && !phone && week == null
                ? Border.all(color: c.neutralForegroundOnBrand)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                day.label,
                maxLines: 1,
                softWrap: false,
                style: type.c(ink).figuresIn(t),
              ),
              if (marked)
                Positioned(
                  bottom: disc * 0.12,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (phone ? chosen : isToday)
                          ? c.neutralForegroundOnBrand
                          : off
                          ? c.neutralForegroundDisabled
                          : c.brandForeground1,
                    ),
                  ),
                ),
              // RawCalendarDatePicker's grid holds the keyboard; the day it is on wears
              // the ring.
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  child: IgnorePointer(child: Fluent2FocusRing(radius: corner)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field that opens a [Fluent2Calendar] to pick a day: in a popover, or in a sheet on a phone. With another [unit] it is
/// for a whole week, a month, a quarter or a year. For a day with a time, use [Fluent2DateTimePicker].
///
/// ```dart
/// Fluent2DatePicker(semanticLabel: 'Due date', value: due, onChanged: (d) => setState(() => due = d))
/// ```
class Fluent2DatePicker extends StatefulWidget {
  /// A date field with [value].
  const Fluent2DatePicker({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.selectable,
    this.today,
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.format,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The picked day; null shows the hint. Of a week, a month, a quarter or a year it can be any day.
  final DateTime? value;

  /// Called with the picked day, or the first day of the picked week, month, quarter or year; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// What the user picks: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The name for a screen reader; when null, the surrounding form field's label.
  final String? semanticLabel;

  /// Shown while no day is picked; "Select a date..." in the app's language when null.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// The first day that can be picked; no limit when null.
  final DateTime? firstDate;

  /// The last day that can be picked; no limit when null.
  final DateTime? lastDate;

  /// Which days from [firstDate] to [lastDate] can be picked; all when null. Of a week, a month, a quarter or a year it
  /// gets the first day.
  final bool Function(DateTime day)? selectable;

  /// The day marked as today; the current day when null.
  final DateTime? today;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday]; the one of the app's language when null.
  final int? firstDayOfWeek;

  /// Whether the number of each week stands beside it, as in [Fluent2Calendar.showWeekNumbers]. A picked week is then
  /// written as "Week 47 of 2026" and not as its days.
  final bool? showWeekNumbers;

  /// Writes [value] as text; when null, as "Nov 4, 2026" or "November 2026" in the app's language.
  final String Function(DateTime date)? format;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// {@template fluent2.invalid}
  /// Whether it has a red border for an error.
  /// {@endtemplate}
  final bool invalid;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  State<Fluent2DatePicker> createState() => _Fluent2DatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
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
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(DateTime date)?>.has(
          'format',
          format,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _Fluent2DatePickerState extends State<Fluent2DatePicker> {
  final _portal = OverlayPortalController();
  final _gridFocus = FocusNode(debugLabel: 'date picker calendar');
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'date picker'));

  @override
  void dispose() {
    _gridFocus.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  String? get _name =>
      widget.semanticLabel ?? Fluent2FieldScope.maybeOf(context)?.label;

  String get _hint =>
      widget.hintText ??
      fluent2PlainText(widget.hint) ??
      Fluent2Localizations.of(context).selectADate;

  // On Windows the calendar's own colour lies over the popover's
  // (CalendarViewBackground).
  static Widget _ground(Fluent2ThemeData t, Widget child) => fluent2OnWindows(t)
      ? ColoredBox(
          color: Fluent2WinColors.of(t).controlFillColorInputActive,
          child: child,
        )
      : child;

  Fluent2Calendar _calendar(
    ValueChanged<DateTime> onChanged, {
    FocusNode? focusNode,
  }) => Fluent2Calendar(
    focusNode: focusNode,
    value: widget.value,
    unit: widget.unit,
    today: widget.today,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectable: widget.selectable,
    firstDayOfWeek: widget.firstDayOfWeek,
    showWeekNumbers: widget.showWeekNumbers,
    onChanged: onChanged,
  );

  void _pick(DateTime d) {
    if (_portal.isShowing) setState(_portal.hide);
    _focus.requestFocus();
    widget.onChanged?.call(d);
  }

  Future<void> _open() async {
    if (Fluent2Layout.popsOver(context)) {
      if (_portal.isShowing) {
        setState(_portal.hide);
      } else {
        setState(_portal.show);
        _gridFocus.requestFocus();
      }
      return;
    }
    final picked = await Fluent2Sheet.show<DateTime>(
      context,
      title:
          _name ??
          fluent2LocalizedString(context, (w) => w.chooseDate) ??
          RawWidgetsLocalizations.of(context).datePickerHelpText,
      builder: (sheetContext) => [
        Center(
          child: Fluent2CalendarSurface(
            child: _calendar(Navigator.of(sheetContext).pop),
          ),
        ),
      ],
    );
    if (mounted && picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = widget.onChanged != null;
    final m = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    final value = widget.value;
    final numbers = fluent2NumbersWeeks(
      context,
      show: widget.showWeekNumbers,
      unit: widget.unit,
      firstDayOfWeek: widget.firstDayOfWeek,
    );
    String textOf(DateTime date) =>
        widget.format?.call(date) ??
        RawPeriodWords.of(context).dateLabel(
          date,
          unit: widget.unit,
          firstWeekday: widget.firstDayOfWeek,
          numbersWeeks: numbers,
        );
    final words = value == null ? null : textOf(value);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? m.glyph;
    final type = Fluent2FieldMetrics.typeOf(
      t,
      widget.size,
    ).merge(look.textStyle);
    final open = _portal.isShowing;
    final win = fluent2OnWindows(t);
    // As a select: in a form's column, the column's width; elsewhere its
    // words (the hint, or a long date) with its room and glyph, at least
    // 250.
    final content =
        2 +
        m.combined +
        fluent2TextWidth(context, [
          _hint,
          ?words,
          textOf(DateTime(2026, 12, 28)),
        ], type) +
        m.inner +
        m.gap +
        glyphSize +
        m.root;
    return fluent2FieldWidth(
      context,
      content: content,
      child: Fluent2FieldPopover(
        controller: _portal,
        width:
            fluent2CalendarWidth(context, numbersWeeks: numbers) +
            (win ? 0 : 2 * t.spacing.m + 2),
        isWhole: true,
        opener: _focus,
        onDismiss: () => setState(_portal.hide),
        popover: (context) => Fluent2PopoverSurface(
          padding: win ? EdgeInsets.zero : EdgeInsets.all(t.spacing.m),
          child: _ground(
            t,
            CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape): () {
                  setState(_portal.hide);
                  _focus.requestFocus();
                },
              },
              // In a window too short for the whole month (a tablet on its
              // side, its touch-tall header), the calendar scrolls rather
              // than run past the popover.
              child: SingleChildScrollView(
                child: Fluent2CalendarSurface(
                  child: _calendar(_pick, focusNode: _gridFocus),
                ),
              ),
            ),
          ),
        ),
        child: RawTapTargetPadding(
          minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
          child: Fluent2FieldButton(
            autofocus: widget.autofocus,
            onOpen: live ? _open : null,
            semanticLabel: _name ?? _hint,
            value: words,
            hint: Fluent2Localizations.of(context).opensCalendar,
            expanded: open,
            focusNode: _focus,
            isError:
                widget.invalid ||
                (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
            builder: (context, focused, pressed) => Fluent2FieldFrame(
              appearance: widget.appearance,
              style: widget.style,
              focused: focused || open,
              enabled: live,
              pressed: pressed,
              invalid:
                  widget.invalid ||
                  (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
              cursor: SystemMouseCursors.click,
              minHeight: m.height,
              padding: EdgeInsetsDirectional.only(
                start: m.combined,
                end: m.root,
              ),
              child: Row(
                spacing: m.gap,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: m.inner),
                      child: fluent2CapCentred(
                        fluent2Text(
                          words != null
                              ? Text(words)
                              : widget.hint ?? Text(_hint),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.c(
                            !live
                                ? c.neutralForegroundDisabled
                                : words == null
                                ? fluent2PlaceholderColor(t, widget.appearance)
                                : c.neutralForeground1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Fluent2Icons.calendarLtr,
                    size: glyphSize,
                    color: live
                        ? c.neutralForeground3
                        : c.neutralForegroundDisabled,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
