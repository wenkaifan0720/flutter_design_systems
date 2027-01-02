/// [BrutalCalendar], [BrutalDatePicker], [BrutalDateRangePicker],
/// [BrutalWheelPicker], [BrutalTimePicker] and [BrutalColorPicker].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/field_frame.dart';
import 'shared/keyed_row.dart';
import 'shared/named_ranges.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

import 'shared/glyph_slot.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeOfDay, RawTimeRange;

/// A range of days from [start] to [end], for a [BrutalCalendar] or a
/// [BrutalDateRangePicker].
///
/// ```dart
/// BrutalDateRange(start: DateTime(2026, 11, 14), end: DateTime(2026, 11, 16))
/// ```
@immutable
class BrutalDateRange {
  /// A range from [start] to [end], which must not be before [start].
  BrutalDateRange({required this.start, required this.end})
    : assert(!end.isBefore(start));

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// The time from [start] to [end].
  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is BrutalDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'BrutalDateRange($start, $end)';
}

/// A time of day, for a [BrutalTimePicker].
///
/// ```dart
/// const BrutalTime(hour: 19, minute: 30)
/// ```
@immutable
class BrutalTime {
  /// The time [hour]:[minute], with 24 hours a day.
  const BrutalTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, 0 to 23.
  final int hour;

  /// The minute, 0 to 59.
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is BrutalTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      'BrutalTime(${hour.toString().padLeft(2, '0')}:'
      "${minute.toString().padLeft(2, '0')})";
}

/// Draws the line at the top and the start of a cell, [width] wide. The table
/// draws those at its end and its bottom. The line below the cell is that of
/// the next row, or the last of a month with fewer weeks than the one beside it.
///
/// Each line goes a [pixel] further than its cell, below the line of the next
/// one, so that no gap shows between them.
class _TopStart extends CustomPainter {
  _TopStart(this.color, this.direction, this.width, this.pixel);

  final Color color;
  final TextDirection direction;
  final double width;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    final w = width;
    final rtl = direction == TextDirection.rtl;
    final paint = Paint()..color = color;
    canvas.drawRect(
      Rect.fromLTWH(rtl ? -pixel : 0, 0, size.width + pixel, w),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(rtl ? -pixel : 0, size.height, size.width + pixel, w),
      paint,
    );
    final x = rtl ? size.width - w : 0.0;
    canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height + pixel), paint);
  }

  @override
  bool shouldRepaint(_TopStart old) =>
      old.color != color ||
      old.direction != direction ||
      old.width != width ||
      old.pixel != pixel;
}

/// Draws the colour of a cell. It goes a [pixel] below the lines around it, so
/// that no gap shows between them.
class _Fill extends CustomPainter {
  _Fill(this.color, this.direction, this.width, this.pixel);

  final Color color;
  final TextDirection direction;
  final double width;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    final under = width - pixel;
    canvas.drawRect(
      Rect.fromLTRB(
        rtl ? -pixel : under,
        under,
        rtl ? size.width - under : size.width + pixel,
        size.height + pixel,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Fill old) =>
      old.color != color ||
      old.direction != direction ||
      old.width != width ||
      old.pixel != pixel;
}

/// A cell of the calendar with its lines, its colour and its content in the
/// middle.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.height,
    required this.child,
    required this.rule,
    required this.width,
    this.grows = false,
    this.fill,
    this.focus,
    this.pointer,
  });

  final double height;

  // Whether a [child] taller than [height] makes the cell taller.
  final bool grows;
  final Widget child;
  final Color rule;
  final double width;
  final Color? fill;
  final Color? focus;

  // The ink of the rule round it under a pointer; null away from one.
  final Color? pointer;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final w = width;
    final direction = Directionality.of(context);
    final pixel = 1 / MediaQuery.devicePixelRatioOf(context);
    final cell = CustomPaint(
      painter: fill == null ? null : _Fill(fill!, direction, w, pixel),
      foregroundPainter: _TopStart(rule, direction, w, pixel),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: w, top: w),
        child: CustomPaint(
          foregroundPainter: focus != null
              ? BrutalInsetFocusPainter(focus!)
              : pointer != null
              ? BrutalKeyedRowPainter(pointer!)
              : null,
          child: ColoredBox(
            color: fill ?? c.foreground.withValues(alpha: 0),
            child: Center(child: child),
          ),
        ),
      ),
    );
    return grows
        ? ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: cell,
          )
        : SizedBox(height: height, child: cell);
  }
}

/// The lines at the end and the bottom of the table around [child].
class _Table extends StatelessWidget {
  const _Table({required this.rule, required this.width, required this.child});

  final Color rule;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final direction = Directionality.of(context);
    return CustomPaint(
      foregroundPainter: _EndBottom(rule, direction, w),
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: w, bottom: w),
        child: child,
      ),
    );
  }
}

class _EndBottom extends CustomPainter {
  _EndBottom(this.color, this.direction, this.width);

  final Color color;
  final TextDirection direction;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final w = width;
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(0, size.height - w, size.width, w), paint);
    final x = direction == TextDirection.rtl ? 0.0 : size.width - w;
    canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
  }

  @override
  bool shouldRepaint(_EndBottom old) =>
      old.color != color || old.direction != direction || old.width != width;
}

/// A calendar to choose a day, or with [BrutalCalendar.range] a range of days.
/// With [unit] it is for whole weeks, months, quarters or years.
///
/// It shows a month as a table, or several beside each other. The selected day
/// is filled, the days of a range have the colour [BrutalColors.lead], and
/// today is bold with a line below it.
///
/// The arrow keys go to another day or week, Page Up and Page Down to another
/// month, and Enter chooses. The text grows with the user's text size up to
/// twice its size.
///
/// ```dart
/// BrutalCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
class BrutalCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const BrutalCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       namedRanges = const [],
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar to choose a range of days, with this many [months] beside each
  /// other.
  const BrutalCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.months = 1,
    this.namedRanges = const [],
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The selected day.
  final DateTime? selectedDate;

  /// Called with the chosen day; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The selected range.
  final BrutalDateRange? selectedRange;

  /// Called with the range when both of its ends are chosen; null disables the
  /// calendar.
  final ValueChanged<BrutalDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// Whether a day between [firstDate] and [lastDate] can be chosen; null
  /// allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are beside each other.
  /// With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Ranges to choose by their names, such as "Last 7 days", beside the months,
  /// or above them when there is no room.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [BrutalThemeData.calendarStyle].
  ///
  /// Uses only `backgroundColor` for the selected day, `foregroundColor` for
  /// the others, `sideColor` and `side` for the lines, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` for the days, `iconSize` for the
  /// arrows, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  final bool _range;

  @override
  State<BrutalCalendar> createState() => _BrutalCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<BrutalDateRange>('selectedRange', selectedRange),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

// The look's week: a calendar's row of days stands 44 tall, a visual row
// (as its weekday row and its bar are), not a tap target. The finger's floor
// of 40 stands inside it; a larger floor grows it.
const double _weekHeight = 44;

class _BrutalCalendarState extends State<BrutalCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    unit: widget.unit,
    selectedDate: widget.selectedDate,
    selectedRange: widget.selectedRange == null
        ? null
        : RawDateRange(widget.selectedRange!.start, widget.selectedRange!.end),
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(BrutalCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.unit != widget.unit ||
        old._range != widget._range;
    final selection = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              !_controller.isSelected(widget.selectedDate!);
    if (rebuilt || selection) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(DateTime day) {
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(BrutalDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) => widget.namedRanges.isEmpty
      ? _months(context)
      : BrutalNamedRanges(
          controller: _controller,
          ranges: widget.namedRanges,
          months: widget.months,
          width: widget.months * 300,
          onChanged: (range) => _changed(range.end!),
          calendar: _months(context),
        );

  Widget _months(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.calendarStyle];
    final frame = RawStyleOf(layers, {if (!_enabled) WidgetState.disabled});
    final rule = frame.ruleColor(c) ?? theme.ruleColor;
    final w = frame.ruleWidth(theme.borderWidth);
    // A day's row grows with its figure (at large text, to twice its
    // size), never under the look's week (a visual row, which a finger's
    // floor of 40 stands inside) nor under the look's tap floor where it
    // stands, so each day's face fills its tap target and the rows' rules
    // meet.
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxTextScale);
    final floor = RawTapTargets.of(context).sizeOn().height;
    final dayHeight = math.max(
      math.max(_weekHeight, floor),
      scaler.scale(15) * 20 / 15 + 3 * w + 4,
    );
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final firstWeekday = widget.firstWeekday ?? words.firstDayOfWeek;
    // A cell of the header that is a button: it turns over under a press.
    Widget key(
      Widget Function(Color ink) child, {
      String? semanticLabel,
      required VoidCallback? onPressed,
      bool grows = false,
    }) => brutalTapTarget(
      context,
      frame,
      child: RawButton(
        mouseCursor: brutalCursor(layers),
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          final ink = states.contains(WidgetState.disabled)
              ? c.disabled
              : pressed
              ? c.paper
              : c.foreground;
          return _Cell(
            height: dayHeight + w,
            grows: grows,
            rule: rule,
            width: w,
            fill: pressed ? c.foreground : null,
            focus: states.contains(WidgetState.focused)
                ? theme.focusColorOn(pressed ? c.foreground : c.surface)
                : null,
            pointer: brutalPointed(states) ? ink : null,
            child: child(ink),
          );
        },
      ),
    );
    Widget turn(RawGlyph icon, String label, VoidCallback? onPressed) => key(
      (ink) =>
          brutalGlyph(context, icon, size: frame.iconSize ?? 20, color: ink),
      semanticLabel: label,
      onPressed: onPressed,
    );
    // The month's name. At large text a long month takes a second line rather
    // than lose its year.
    Widget name(String label, Color? ink) => RawCapCenter(
      capHeightFactor: theme.capHeightFactor,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: t.label.copyWith(color: ink),
      ),
    );
    _DayCell dayCell(RawCalendarDayDetails day, Set<WidgetState> states) =>
        _DayCell(
          day: day,
          states: states,
          layers: layers,
          height: dayHeight,
          rule: rule,
          width: w,
        );
    return // Its sizes hold it.
    frame.constrain(
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: _maxTextScale,
        child: _Table(
          rule: rule,
          width: w,
          child: RawCalendarDatePicker(
            controller: _controller,
            months: widget.months,
            firstWeekday: widget.firstWeekday,
            showWeekNumbers: numbers,
            autofocus: widget.autofocus,
            onChanged: _changed,
            // The header is a row of the day grid: each way a day's column
            // wide, the month's name over the five between, on the grid's
            // rules.
            headerBuilder: (context, header) {
              final place = header.index;
              // Months side by side share a pair of arrows: back over the
              // first, on over the last. A name has the cells between.
              final back = place == 0;
              final on = place == widget.months - 1;
              return IntrinsicHeight(
                // Every cell the row's height (the arrows' tap target's, where
                // it is taller than a cell), so its rules meet the table's.
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (back)
                      Expanded(
                        child: turn(
                          RawGlyph.chevronStart,
                          header.previousLabel,
                          header.previous,
                        ),
                      ),
                    Expanded(
                      flex: (numbers ? 8 : 7) - (back ? 1 : 0) - (on ? 1 : 0),
                      child: header.zoomOut == null
                          ? _Cell(
                              height: dayHeight + w,
                              grows: true,
                              rule: rule,
                              width: w,
                              child: name(header.label, null),
                            )
                          : key(
                              (ink) => name(header.label, ink),
                              onPressed: header.zoomOut,
                              grows: true,
                            ),
                    ),
                    if (on)
                      Expanded(
                        child: turn(
                          RawGlyph.chevronEnd,
                          header.nextLabel,
                          header.next,
                        ),
                      ),
                  ],
                ),
              );
            },
            weekdayBuilder: (context, weekday, label) {
              final cell = _Cell(
                height: 32,
                rule: rule,
                width: w,
                child: Text(
                  theme.letters(
                    label,
                    locale: Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel: label,
                  maxLines: 1,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
              );
              if (!numbers || weekday != firstWeekday) return cell;
              // The corner over the numbers of the weeks has its lines too.
              final isRtl = Directionality.of(context) == TextDirection.rtl;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  cell,
                  Positioned.fill(
                    child: FractionalTranslation(
                      translation: Offset(isRtl ? 1 : -1, 0),
                      child: _Cell(
                        height: 32,
                        rule: rule,
                        width: w,
                        child: const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ],
              );
            },
            weekNumberBuilder: (context, number, label) => _Cell(
              height: dayHeight,
              rule: rule,
              width: w,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
              ),
            ),
            weekBuilder: (context, week, states, days) => _WeekStates(
              states: states,
              child: _WeekFrame(
                day: week,
                states: states,
                layers: layers,
                width: w,
                child: days,
              ),
            ),
            dayBuilder: (context, day, states) => dayCell(day, states),
          ),
        ),
      ),
    );
  }

  // How far its words and figures grow with the reader's text.
  static const double _maxTextScale = 2;
}

// The states of a week that is one button, for its days.
class _WeekStates extends InheritedWidget {
  const _WeekStates({required this.states, required super.child});

  final Set<WidgetState> states;

  static Set<WidgetState>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeekStates>()?.states;

  @override
  bool updateShouldNotify(_WeekStates old) => !setEquals(old.states, states);
}

// The colour of the cell of [day] and of its figure: ink for a chosen one, the
// lead colour between the ends of a range.
({Color? fill, Color ink}) _dayColors(
  BrutalThemeData theme,
  RawStyleOf layered,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) {
  final c = theme.colors;
  if (!day.enabled) {
    return day.isChosen
        ? (fill: c.disabled, ink: c.surface)
        : (fill: null, ink: c.disabled);
  }
  if (states.contains(WidgetState.pressed)) {
    return (fill: c.foreground, ink: c.paper);
  }
  if (day.isChosen) {
    final fill = layered.backgroundColor ?? c.foreground;
    return (fill: fill, ink: c.onColor(fill));
  }
  if (day.inBand) return (fill: c.lead, ink: c.onBlock);
  return (
    fill: null,
    ink: day.inMonth ? layered.foregroundColor ?? c.foreground : c.textMuted,
  );
}

RawStyleOf _dayStyle(
  List<BrutalStyle?> layers,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) => RawStyleOf(layers, {
  ...states.difference(const {WidgetState.selected}),
  if (!day.enabled) WidgetState.disabled,
  if (day.isChosen) WidgetState.selected,
});

// The cell of a day, a month, a quarter or a year. Today is bold with a line
// under it.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.states,
    required this.layers,
    required this.height,
    required this.rule,
    required this.width,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<BrutalStyle?> layers;
  final double height;
  final Color rule;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    // A day of a week turns over with the whole week, which shows the focus and
    // the pointer itself.
    final week = _WeekStates.maybeOf(context);
    final shown = week ?? states;
    final layered = _dayStyle(layers, day, shown);
    final (:fill, :ink) = _dayColors(theme, layered, day, shown);
    return _Cell(
      height: height,
      // A month's cell fills its row, which can be taller than one of days.
      grows: day.unit.index > RawCalendarUnit.week.index,
      rule: layered.ruleColor(c) ?? rule,
      width: layered.ruleWidth(width),
      fill: fill,
      focus: week == null && states.contains(WidgetState.focused)
          ? theme.focusColorOn(fill ?? c.surface)
          : null,
      pointer: week == null && day.enabled && brutalPointed(states)
          ? ink
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // One line; at large text on a phone it shrinks to its cell rather than
          // breaking the figure in two.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                day.label,
                maxLines: 1,
                softWrap: false,
                style: layered
                    .text(
                      theme.textTheme.label.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                      ),
                    )
                    .copyWith(
                      color: ink,
                      fontWeight: day.isToday
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
              ),
            ),
          ),
          SizedBox(
            width: 12,
            height: width,
            child: day.isToday ? ColoredBox(color: ink) : null,
          ),
        ],
      ),
    );
  }
}

// The focus and the pointer on a week, round all its days.
class _WeekFrame extends StatelessWidget {
  const _WeekFrame({
    required this.day,
    required this.states,
    required this.layers,
    required this.width,
    required this.child,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<BrutalStyle?> layers;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = _dayStyle(layers, day, states);
    final (:fill, :ink) = _dayColors(theme, layered, day, states);
    final painter = states.contains(WidgetState.focused)
        ? BrutalInsetFocusPainter(
            theme.focusColorOn(fill ?? theme.colors.surface),
          )
        : day.enabled && brutalPointed(states)
        ? BrutalKeyedRowPainter(ink)
        : null;
    return Stack(
      children: [
        child,
        if (painter != null)
          PositionedDirectional(
            start: width,
            top: width,
            end: 0,
            bottom: 0,
            child: CustomPaint(painter: painter),
          ),
      ],
    );
  }
}

/// A field that opens a calendar, with its text and an icon. It uses
/// [BrutalThemeData.textFieldStyle], as all fields do.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.anchor,
    required this.text,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.error,
  });

  final RawOverlayAnchor anchor;
  final String? text;
  final String? hint;
  final RawGlyph icon;
  final bool enabled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final height = brutalGrownHeight(
      context,
      RawStyleOf([theme.textFieldStyle], const {}).minimumSize?.height ??
          theme.controlHeight,
    );
    return RawButton(
      mouseCursor: brutalCursor([theme.textFieldStyle]),
      onPressed: enabled ? anchor.toggle : null,
      expanded: anchor.isOpen,
      semanticValue: text,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          [theme.textFieldStyle],
          {...states, if (error) WidgetState.error},
        );
        final rule =
            layered.ruleColor(c) ??
            (!enabled
                ? c.disabled
                : error
                ? c.danger
                : c.foreground);
        final ink =
            layered.foregroundColor ?? (enabled ? c.foreground : c.disabled);
        final held = enabled && states.contains(WidgetState.pressed);
        final cell = height - 2 * theme.borderWidth;
        // A value longer than the field at a large text size (a date at 200%
        // in a narrow column) takes a second line and the field grows with
        // it, rather than cutting the date short.
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: BrutalRuledSurface(
            states: states,
            motion: BrutalTheme.of(context).motion.color,
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: layered.backgroundColor ?? c.surface,
                border: rule,
                foreground: ink,
                focus: states.contains(WidgetState.focused) || anchor.isOpen
                    ? (error
                          ? c.danger
                          : theme.focusColorOn(
                              layered.backgroundColor ?? c.surface,
                            ))
                    : rule.withValues(alpha: 0),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            // The glyph's cell stands over the field's whole height, however
            // tall its words make it.
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        // A line's own height and a hair of room keep one line inside
                        // the field's height, as a select's; a second line at a
                        // large text size grows it.
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: BrutalSpacing.medium,
                              vertical: BrutalSpacing.tight,
                            ),
                        child: RawCapCenter(
                          capHeightFactor: theme.capHeightFactor,
                          child: Text(
                            text ?? hint ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: layered
                                .text(theme.textTheme.body)
                                .copyWith(
                                  color: !enabled
                                      ? c.disabled
                                      : text == null
                                      ? c.textMuted
                                      : ink,
                                ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: cell + theme.borderWidth),
                  ],
                ),
                // Held down, the glyph's cell turns over, as a cell does
                // under a press.
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: cell,
                  child: ColoredBox(
                    color: held ? rule : rule.withValues(alpha: 0),
                    child: Center(
                      child: brutalGlyph(
                        context,
                        icon,
                        size: layered.iconSize ?? 20,
                        color: held
                            ? layered.backgroundColor ?? c.surface
                            : ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The box with the calendar that a field opens.
///
/// It is as wide as its field, but at least wide enough for its [months]. When
/// the field is more than one and a half times as wide as the box would be, the
/// box keeps its own width of 360 for each month.
Widget _panel(
  BuildContext context,
  RawPopoverInfo info,
  List<BrutalStyle?> layers,
  Widget child, {
  required int months,
  // What stands beside the months, where there is room for it.
  double beside = 0,
}) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf(layers, const {});
  final inset = BrutalSpacing.medium + theme.borderWidth;
  final least = (months == 1 ? 320.0 : 600.0) + 2 * inset;
  final own = 360.0 * months;
  final field = info.anchorRect.width;
  final calendar = field <= own * _fieldWideUpTo ? math.max(field, least) : own;
  final width = math.min(
    // Beside the names the months give way, down to their least.
    beside > 0 && least + beside <= info.maxSize.width
        ? math.max(own, least) + beside
        : calendar,
    info.maxSize.width,
  );
  return FadeTransition(
    opacity: info.animation,
    child: ConstrainedBox(
      constraints: layered.boxOf(
        BoxConstraints(
          maxHeight: info.maxSize.height,
          minWidth: width,
          maxWidth: width,
        ),
      ),
      child: BrutalSurface(
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: layered.backgroundColor ?? c.surface,
            border: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
            foreground: c.foreground,
            shadow: theme.shadowColor,
          ),
        ),
        child: SingleChildScrollView(
          primary: false,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(BrutalSpacing.medium),
          child: child,
        ),
      ),
    ),
  );
}

// How much wider than the panel's own width a field may be and still have
// its calendar stand edge to edge with it.
const double _fieldWideUpTo = 1.5;

/// A [field] with its label, help text and error.
Widget _labelled(
  Widget field, {
  required String? label,
  required String? helper,
  required String? error,
  required bool enabled,
  Widget? labelWidget,
  Widget? helperWidget,
  Widget? errorWidget,
}) => BrutalFieldFrame(
  labelText: label,
  helperText: helper,
  errorText: error,
  label: labelWidget,
  helper: helperWidget,
  error: errorWidget,
  enabled: enabled,
  child: field,
);

/// A field for a date that opens a [BrutalCalendar]. Choosing a day closes it.
/// With [unit] it is for a whole week, month, quarter or year, and [value] is its
/// first day.
///
/// The date is written as in the user's language, such as "Oct 2, 2026" in
/// American English.
///
/// ```dart
/// BrutalDatePicker(labelText: 'Date', value: day, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => day = d))
/// ```
class BrutalDatePicker extends StatelessWidget {
  /// A field for a date.
  const BrutalDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.style,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the chosen date; null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field; null uses "Select date" in the user's
  /// language.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style of the calendar and its box, over
  /// [BrutalThemeData.calendarStyle]. The field uses
  /// [BrutalThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final layers = [style, BrutalTheme.of(context).calendarStyle];
    return _labelled(
      RawPopover(
        motion: RawMotion.spring(
          dampingRatio: BrutalTheme.of(context)
              .motion
              .overlaySpring
              .dampingRatio,
          stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
        ),
        semanticLabel: labelText ?? brutalTextOf(label),
        // The calendar opens where its whole month fits: below while below
        // holds it, else above; it shrinks and scrolls only where neither
        // side does.
        // It meets the field on the field's own rule, below it or above
        // it, as a select's list meets its button.
        placement: RawPopoverPlacement(
          gap: -BrutalTheme.of(context).borderWidth,
          margin: BrutalSpacing.small,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) => _PickerField(
          anchor: anchor,
          text: value == null
              ? null
              : RawPeriodWords.of(context).dateLabel(
                  value!,
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          hint: hintText ?? words.datePickerHelpText,
          icon: RawGlyph.calendar,
          enabled: enabled,
          error: wrong,
        ),
        overlayBuilder: (context, info) => _panel(
          context,
          info,
          layers,
          BrutalCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: value,
            unit: unit,
            currentDate: currentDate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            autofocus: true,
            style: style,
            onDateChanged: (d) {
              info.close();
              onChanged?.call(d);
            },
          ),
          months: 1,
        ),
      ),
      label: labelText,
      helper: helperText,
      error: errorText,
      labelWidget: label,
      helperWidget: helper,
      errorWidget: error,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for a range of dates that opens a [BrutalCalendar.range], with two
/// months in a window of 600 or wider. Choosing both ends closes it. With [unit]
/// the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// BrutalDateRangePicker(labelText: 'Dates', value: span, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (r) => setState(() => span = r))
/// ```
class BrutalDateRangePicker extends StatelessWidget {
  /// A field for a range of dates.
  const BrutalDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
  });

  /// The range; null for none.
  final BrutalDateRange? value;

  /// Called with the chosen range; null disables the field.
  final ValueChanged<BrutalDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field; null uses "Select date" in the user's
  /// language.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by their names, such as "Last 7 days", beside the
  /// calendar, or above it when there is no room.
  final List<RawNamedDateRange> namedRanges;

  /// The style of the calendar and its box, over
  /// [BrutalThemeData.calendarStyle]. The field uses
  /// [BrutalThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  // The span as the date field writes a day ("Dec 18, 2026"), the first
  // day's year left off when the two share it: "Sep 7 – Dec 18, 2026".
  static String _span(RawWidgetsLocalizations words, BrutalDateRange r) {
    final a = r.start;
    final b = r.end;
    final first = a.year == b.year
        ? words.formatShortMonthDay(a)
        : words.formatMediumDate(a);
    return '$first – ${words.formatMediumDate(b)}';
  }

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final list = namedRanges.isEmpty ? 0.0 : BrutalNamedRanges.room;
    final two = MediaQuery.sizeOf(context).width >= 600 + list;
    final layers = [style, BrutalTheme.of(context).calendarStyle];
    return _labelled(
      RawPopover(
        motion: RawMotion.spring(
          dampingRatio: BrutalTheme.of(context)
              .motion
              .overlaySpring
              .dampingRatio,
          stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
        ),
        semanticLabel: labelText ?? brutalTextOf(label),
        // The calendar opens where its whole month fits: below while below
        // holds it, else above; it shrinks and scrolls only where neither
        // side does.
        // It meets the field on the field's own rule, below it or above
        // it, as a select's list meets its button.
        placement: RawPopoverPlacement(
          gap: -BrutalTheme.of(context).borderWidth,
          margin: BrutalSpacing.small,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) => _PickerField(
          anchor: anchor,
          text: value == null
              ? null
              : unit == RawCalendarUnit.day
              ? _span(words, value!)
              : RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(value!.start, value!.end),
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          hint: hintText ?? words.datePickerHelpText,
          icon: BrutalGlyph.dateRange,
          enabled: enabled,
          error: wrong,
        ),
        overlayBuilder: (context, info) => _panel(
          context,
          info,
          layers,
          BrutalCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: value,
            unit: unit,
            currentDate: currentDate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            months: two ? 2 : 1,
            namedRanges: namedRanges,
            autofocus: true,
            style: style,
            onRangeChanged: (r) {
              info.close();
              onChanged?.call(r);
            },
          ),
          months: two ? 2 : 1,
          beside: list,
        ),
      ),
      label: labelText,
      helper: helperText,
      error: errorText,
      labelWidget: label,
      helperWidget: helper,
      errorWidget: error,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(
        DiagnosticsProperty<BrutalDateRange>(
          'value',
          value,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<BrutalDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// A wheel's row.
const double _wheelRow = 40;

/// Several wheels beside each other, one for each list of [labels], with lines
/// between them. [names] are their names for a screen reader, and a wheel
/// without a width in [widths] shares the space that is left.
///
/// The rows keep their size at any text size, as in Cupertino's wheels. A drag
/// that starts on a wheel turns it and doesn't scroll the page.
Widget _wheels(
  BuildContext context, {
  required List<List<String>> labels,
  required List<String?> names,
  required List<double?> widths,
  required List<int> selection,
  required ValueChanged<List<int>>? onChanged,
  required List<BrutalStyle?> layers,
  required int rows,
  String? semanticLabel,
  bool ltr = false,
}) {
  if (ltr && Directionality.of(context) != TextDirection.ltr) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(
        builder: (context) => _wheels(
          context,
          labels: labels,
          names: names,
          widths: widths,
          selection: selection,
          onChanged: onChanged,
          layers: layers,
          rows: rows,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final enabled = onChanged != null;
  final box = RawStyleOf(layers, {if (onChanged == null) WidgetState.disabled});
  final rule = box.ruleColor(c) ?? (enabled ? theme.ruleColor : c.disabled);
  final half = theme.borderWidth / 2;
  final last = labels.length - 1;
  // What of a column the rules stand over: half a rule at a side with a
  // neighbour.
  EdgeInsetsDirectional ruled(int i) => EdgeInsetsDirectional.only(
    start: i > 0 ? half : 0,
    end: i < last ? half : 0,
  );
  // A mouse drag turns a wheel too (a scrollable takes none by default).
  final behavior = ScrollConfiguration.of(context);
  return MediaQuery.withNoTextScaling(
    child: ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: RawPicker(
        motion: RawMotion.spring(
          dampingRatio: BrutalTheme.of(context).motion.moveSpring.dampingRatio,
          stiffness: BrutalTheme.of(context).motion.moveSpring.stiffness,
        ),
        columns: (_) => [
          for (final (i, column) in labels.indexed)
            RawPickerColumn(
              itemCount: column.length,
              itemLabel: (row) => column[row],
              semanticLabel: names[i],
            ),
        ],
        selection: selection,
        onChanged: onChanged,
        itemExtent: _wheelRow,
        visibleItemCount: rows,
        // Flat: no lean and no squeeze, as a list of rows on a page.
        diameterRatio: 1000,
        squeeze: 1,
        semanticLabel: semanticLabel,
        itemBuilder: (context, row) {
          final layered = RawStyleOf(layers, {
            if (!enabled) WidgetState.disabled,
          });
          return Padding(
            // Clear of the rules beside the column.
            padding: ruled(row.column),
            child: Center(
              child: Text(
                row.label,
                maxLines: 1,
                style: layered
                    .text(theme.textTheme.label)
                    .copyWith(
                      fontSize: row.selected ? 20 : 16,
                      fontWeight: row.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: !enabled
                          ? c.disabled
                          : row.selected
                          ? layered.foregroundColor ?? c.foreground
                          : c.textMuted,
                    ),
              ),
            ),
          );
        },
        columnBuilder: (context, column, wheel) {
          final layered = RawStyleOf(layers, {
            ...column.states,
            if (!enabled) WidgetState.disabled,
          });
          final band =
              layered.ruleColor(c) ?? (enabled ? theme.ruleColor : c.disabled);
          // A rule between two columns is half in each one's reach, so a drag
          // on it turns a wheel; the later column draws it whole, over the
          // half before its start. What a column paints stands clear of it.
          final inset = ruled(column.column);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // The chosen row's band: two heavy rules.
              Positioned.fill(
                child: Padding(
                  padding: inset,
                  child: Center(
                    child: SizedBox(
                      height: column.itemExtent,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.symmetric(
                            horizontal: BorderSide(
                              color: band,
                              width: theme.borderWidth,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              wheel,
              if (column.column > 0)
                PositionedDirectional(
                  start: -half,
                  top: 0,
                  bottom: 0,
                  width: theme.borderWidth,
                  child: IgnorePointer(child: ColoredBox(color: rule)),
                ),
              if (column.states.contains(WidgetState.focused))
                Positioned.fill(
                  child: IgnorePointer(
                    child: Padding(
                      padding: inset,
                      child: CustomPaint(
                        painter: BrutalInsetFocusPainter(c.foreground),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        layoutBuilder: (context, columns) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, column) in columns.indexed)
              if (widths[i] case final width?)
                SizedBox(width: width + ruled(i).horizontal, child: column)
              else
                Expanded(child: column),
          ],
        ),
      ),
    ),
  );
}

/// A wheel to choose one of several values. The selected one stands in the
/// middle between two lines.
///
/// The arrow keys go to the next value, Page Up and Page Down five further,
/// Home and End to the ends, and typing goes to the value that starts with the
/// letters.
///
/// ```dart
/// BrutalWheelPicker<int>(items: const [1, 2, 3, 4, 5, 6], value: count, labelOf: (n) => '$n', semanticLabel: 'Tickets', onChanged: (n) => setState(() => count = n))
/// ```
class BrutalWheelPicker<T> extends StatelessWidget {
  /// A wheel with [items].
  const BrutalWheelPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelOf,
    this.semanticLabel,
    this.visibleRows = 5,
    this.width = 160,
    this.style,
  });

  /// The values, from the top.
  final List<T> items;

  /// The selected value.
  final T value;

  /// Called with the new value when the wheel stops; null disables the wheel.
  final ValueChanged<T>? onChanged;

  /// The text of a value.
  final String Function(T item) labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows are shown.
  final int visibleRows;

  /// The width.
  final double width;

  /// Its style, over [BrutalThemeData.wheelPickerStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` for the border and the two lines,
  /// `foregroundColor` for the selected value, `padding`, and `textStyle` for
  /// the values, whose size stays.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.wheelPickerStyle];
    final box = RawStyleOf(layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    return // Its sizes hold it.
    box.constrain(
      Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox(
          width: width,
          child: BrutalSurface(
            decoration: box.form(
              BrutalSurfaceDecoration(
                fill: box.backgroundColor ?? c.surface,
                border:
                    box.ruleColor(c) ??
                    (onChanged == null ? c.disabled : theme.ruleColor),
                foreground: c.foreground,
              ),
            ),
            child: Padding(
              padding:
                  box.padding(Directionality.of(context)) ?? EdgeInsets.zero,
              child: _wheels(
                context,
                labels: [
                  [for (final i in items) labelOf(i)],
                ],
                names: [semanticLabel],
                widths: const [null],
                selection: [items.indexOf(value).clamp(0, items.length - 1)],
                onChanged: onChanged == null
                    ? null
                    : (picked) => onChanged!(items[picked.first]),
                rows: visibleRows,
                layers: layers,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('visibleRows', visibleRows))
      ..add(DoubleProperty('width', width))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A time of day on two wheels, one for the hours and one for the minutes, with
/// 24 hours a day. Where [alwaysUse24HourFormat] is false there is a third one for
/// AM and PM.
///
/// ```dart
/// BrutalTimePicker(value: const BrutalTime(hour: 19, minute: 30), onChanged: (t) => setState(() => doors = t))
/// ```
class BrutalTimePicker extends StatelessWidget {
  /// A time picker that shows [value].
  const BrutalTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.alwaysUse24HourFormat = true,
    this.semanticLabel,
    this.errorText,
    this.style,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The time.
  final BrutalTime value;

  /// Called with the new time when a wheel stops; null disables the picker.
  final ValueChanged<BrutalTime>? onChanged;

  /// The step of the minutes.
  final int minuteInterval;

  /// Whether the hours go to 24; with false to 12, with AM and PM beside them.
  final bool alwaysUse24HourFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The error text below the picker, with a red border. An empty one shows
  /// only the border. In a [BrutalFormField] it also shows the error of that
  /// one.
  final String? errorText;

  /// Its style, over [BrutalThemeData.wheelPickerStyle], as that of a
  /// [BrutalWheelPicker].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => brutalErrorField(
    errorText: errorText,
    ownSize: true,
    enabled: onChanged != null,
    child: Builder(builder: _picker),
  );

  Widget _picker(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final wrong = RawInputDecorator.isErrorOf(context);
    final layers = [style, theme.wheelPickerStyle];
    final box = RawStyleOf(layers, {
      if (onChanged == null) WidgetState.disabled,
      if (wrong) WidgetState.error,
    });
    final rule =
        box.ruleColor(c) ??
        (!enabled
            ? c.disabled
            : wrong
            ? c.danger
            : theme.ruleColor);
    // The wheels' figures in the app's digits on the locale's 24-hour clock
    // (formatHour: "09", Arabic's "٠٩", Persian's "۹"), and their spoken
    // names in the reader's language.
    final words = RawWidgetsLocalizations.of(context);
    final h24 = alwaysUse24HourFormat;
    final perDay = h24 ? 24 : 12;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    final nearest = minutes.lastWhere(
      (m) => m <= value.minute,
      orElse: () => 0,
    );
    return // Its sizes hold it.
    box.constrain(
      Semantics(
        container: true,
        label: semanticLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: BrutalSurface(
            decoration: box.form(
              BrutalSurfaceDecoration(
                fill: box.backgroundColor ?? c.surface,
                border: rule,
                foreground: c.foreground,
              ),
            ),
            // Hours stand before minutes, left to right, in either direction,
            // as Material's time picker keeps them and as the same figures
            // read in a line of text ("٠٩:٠٥").
            child: Padding(
              padding:
                  box.padding(Directionality.of(context)) ?? EdgeInsets.zero,
              child: _wheels(
                context,
                ltr: true,
                labels: [
                  [
                    for (var h = 0; h < perDay; h++)
                      words.formatHour(
                        RawTimeOfDay(hour: h, minute: 0),
                        alwaysUse24HourFormat: h24,
                      ),
                  ],
                  [
                    for (final m in minutes)
                      words.formatMinute(RawTimeOfDay(hour: 0, minute: m)),
                  ],
                  if (!h24)
                    [
                      words.anteMeridiemAbbreviation,
                      words.postMeridiemAbbreviation,
                    ],
                ],
                names: [
                  words.timePickerHourLabel,
                  words.timePickerMinuteLabel,
                  if (!h24) null,
                ],
                widths: [88, 88, if (!h24) 88],
                selection: [
                  value.hour % perDay,
                  minutes.indexOf(nearest),
                  if (!h24) value.hour ~/ 12,
                ],
                onChanged: enabled
                    ? (picked) => onChanged!(
                        BrutalTime(
                          hour: picked[0] + (h24 ? 0 : picked[2] * 12),
                          minute: minutes[picked[1]],
                        ),
                      )
                    : null,
                rows: 5,
                layers: layers,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BrutalTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<BrutalTime>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('minuteInterval', minuteInterval))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifFalse: '12-hour',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A colour picker: an area for saturation and brightness, a track for the hue,
/// and the colour with its code.
///
/// The arrow keys move the knobs.
///
/// ```dart
/// BrutalColorPicker(value: tint, onChanged: (c) => setState(() => tint = c))
/// ```
class BrutalColorPicker extends StatefulWidget {
  /// A colour picker that shows [value].
  const BrutalColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with each new colour; null disables the picker.
  final ValueChanged<Color>? onChanged;

  /// Whether there is a track for the opacity.
  final bool showAlpha;

  /// Its style, over [BrutalThemeData.colorPickerStyle].
  ///
  /// Uses `sideColor` for the borders, `backgroundColor`, and `textStyle` for
  /// the code. Doesn't use `foregroundColor` and `padding`.
  final BrutalStyle? style;

  @override
  State<BrutalColorPicker> createState() => _BrutalColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<Color>?>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BrutalColorPickerState extends State<BrutalColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) {
      widget.onChanged?.call(_controller.color);
    }
  }

  @override
  void didUpdateWidget(BrutalColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _controller.value = HSVColor.fromColor(widget.value);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  Widget _thumb(
    BrutalColors c,
    double w,
    Set<WidgetState> states,
    Color fill,
    Color rule,
  ) => Center(
    child: SizedBox.square(
      dimension: 20,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: rule, width: w),
          boxShadow: [
            BoxShadow(color: c.paper, spreadRadius: w),
            if (states.contains(WidgetState.focused))
              BoxShadow(
                color: c.foreground,
                spreadRadius: w + BrutalMetrics.focusWidth,
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final w = theme.borderWidth;
    final layered = RawStyleOf(
      [widget.style, theme.colorPickerStyle],
      {if (widget.onChanged == null) WidgetState.disabled},
    );
    final off = widget.onChanged == null;
    final rule = layered.ruleColor(c) ?? (off ? c.disabled : theme.ruleColor);
    Widget ruled(Widget child) => BrutalSurface(
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: layered.backgroundColor ?? c.surface,
          border: rule,
          foreground: c.foreground,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    final picker = RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      areaHeight: 180,
      areaBuilder: (context, area) => ruled(
        CustomPaint(painter: _AreaPainter(area.color.hue), size: Size.infinite),
      ),
      areaThumbBuilder: (context, area) =>
          _thumb(c, w, area.states, area.color.toColor(), rule),
      trackBuilder: (context, channel, color) => Center(
        child: SizedBox(
          height: 16,
          child: ruled(
            CustomPaint(
              painter: _TrackPainter(channel, color),
              size: Size.infinite,
            ),
          ),
        ),
      ),
      thumbBuilder: (context, states) =>
          _thumb(c, w, states, _controller.color.withValues(alpha: 1), rule),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: BrutalSpacing.small),
            part,
          ],
          const SizedBox(height: BrutalSpacing.small),
          ValueListenableBuilder<HSVColor>(
            valueListenable: _controller,
            builder: (context, hsv, _) => Row(
              children: [
                SizedBox.square(
                  dimension: theme.controlHeight,
                  child: BrutalSurface(
                    decoration: layered.form(
                      BrutalSurfaceDecoration(
                        fill: hsv.toColor(),
                        border: rule,
                        foreground: c.foreground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: BrutalSpacing.medium),
                Text(
                  _controller.hex,
                  style: layered
                      .text(theme.textTheme.label)
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!off) return picker;
    return // Its sizes hold it.
    layered.constrain(
      Semantics(
        enabled: false,
        child: ExcludeFocus(child: IgnorePointer(child: picker)),
      ),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pure = HSVColor.fromAHSV(1, hue, 1, 1).toColor();
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(colors: [const Color(0xFFFFFFFF), pure])
              .createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_AreaPainter old) => old.hue != hue;
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.channel, this.color);

  final RawColorChannel channel;
  final HSVColor color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = channel == RawColorChannel.hue
        ? [
            for (var h = 0; h <= 360; h += 60)
              HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
          ]
        : [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    canvas.drawRect(
      rect,
      Paint()..shader = LinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel || old.color != color;
}
