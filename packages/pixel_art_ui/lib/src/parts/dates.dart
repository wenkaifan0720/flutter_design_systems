import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'focus.dart';
import 'named_ranges.dart';
import 'overlays.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// A time of day, on a 24-hour clock.
///
/// {@category Forms}
typedef PixelTime = RawTimeOfDay;

/// A range of days, from [start] to [end], with both of them.
///
/// {@category Forms}
@immutable
class PixelDateRange {
  /// The days from [start] to [end]; the time of day is dropped.
  PixelDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is PixelDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PixelDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

// A day's square, in art pixels: the figures' line and 3 above and under,
// at least 18. The calendar's type stops at 1.3 times, as Material's does.
int _cell(BuildContext context) {
  final grid = PixelGrid.of(context);
  final line = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(0),
      style: PixelTheme.of(context).textTheme.body,
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final cell = math.max(18, grid.ceil(line.height) + 6);
  line.dispose();
  return cell;
}

/// A calendar with the days of a month, to choose a day or a range.
/// With [unit] it is for whole weeks, months, quarters or years.
///
/// The arrow keys move between the days, and Page Up and Page Down between the
/// months.
///
/// ```dart
/// PixelCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
///
/// {@category Forms}
class PixelCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const PixelCalendar({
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

  /// A calendar to choose a range: first its start, then its end.
  const PixelCalendar.range({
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

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day that is chosen; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final PixelDateRange? selectedRange;

  /// Called with the range once both ends are chosen; null disables it.
  final ValueChanged<PixelDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen, such as only weekdays; null allows them all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months stand side by side.
  /// With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.calendarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`
  /// and `slots`.
  final PixelStyle? style;

  final bool _range;

  @override
  State<PixelCalendar> createState() => _PixelCalendarState();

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
      ..add(DiagnosticsProperty<PixelDateRange>('selectedRange', selectedRange))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _PixelCalendarState extends State<PixelCalendar> {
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
    selectedRange: switch (widget.selectedRange) {
      final r? => RawDateRange(r.start, r.end),
      null => null,
    },
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(PixelCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.unit != widget.unit ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              !_controller.isSelected(widget.selectedDate!);
    if (rebuilt || moved) {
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
      widget.onDateChanged?.call(_controller.selectedDate ?? day);
      return;
    }
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(PixelDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = widget.months;
    final numbers = _hasNumbers(widget.unit, widget.showWeekNumbers);
    final calendar = _CalendarView(
      controller: _controller,
      range: widget._range,
      months: months,
      firstWeekday: widget.firstWeekday,
      numbers: numbers,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : PixelNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: months,
            width: PixelGrid.of(context)
                .art(_widthOf(context, months: months, numbers: numbers)),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

bool _hasNumbers(RawCalendarUnit unit, bool? showWeekNumbers) =>
    showWeekNumbers ?? unit == RawCalendarUnit.week;

// The width of [months] side by side in art pixels, of weeks with their numbers
// or without.
int _widthOf(
  BuildContext context, {
  required int months,
  required bool numbers,
}) => months * (numbers ? 8 : 7) * _cell(context) + (months - 1) * 12;

// The calendar's face over [controller]: a [PixelCalendar]'s and a
// date-time picker's.
class _CalendarView extends StatelessWidget {
  const _CalendarView({
    required this.controller,
    required this.range,
    this.months = 1,
    this.firstWeekday,
    this.numbers = false,
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  final RawCalendarController controller;
  final bool range;
  final int months;
  final int? firstWeekday;

  // Whether the number of each week is beside it.
  final bool numbers;
  final bool autofocus;
  final ValueChanged<DateTime>? onChanged;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => PixelTheme.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final cell = _cell(context);
    final layers = [style, theme.calendarStyle];
    final columns = numbers ? 8 : 7;
    Widget dayOf(
      RawCalendarDayDetails day,
      Set<WidgetState> states, {
      Widget? days,
    }) => _Day(
      day: day,
      states: states,
      cell: cell,
      range: range,
      finished: switch (controller.selectedRange) {
        final r? => range && r.end != null && r.start != r.end,
        null => false,
      },
      layers: layers,
      days: days,
    );
    final calendar = RawCalendarDatePicker(
      controller: controller,
      months: months,
      autofocus: autofocus,
      onChanged: onChanged,
      firstWeekday: firstWeekday,
      showWeekNumbers: numbers,
      // A day overhangs its seventh only below the reach a finger or a
      // pointer needs; above it the drawn square fits its column.
      minDayWidth: RawTapTargets.of(context).sizeOn().width,
      headerBuilder: (context, header) {
        final place = header.index;
        return Padding(
          padding: EdgeInsets.only(bottom: grid.art(4)),
          // The title stands level with the chevrons' faces, not with their
          // whole keys (a face and the band under it).
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: grid.art(18)),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _MonthName(
                      header.label,
                      onPressed: header.zoomOut,
                      // Whole in large pixels too, where a month and its
                      // year are wider than the room beside the arrows. Months
                      // side by side keep one line, so that they stand level.
                      maxLines: months == 1 ? 2 : 1,
                    ),
                  ),
                ),
              ),
              // Months side by side share a pair of arrows: back over the first,
              // on over the last.
              if (place == 0)
                PixelIconButton(
                  flat: true,
                  onPressed: header.previous,
                  semanticLabel: header.previousLabel,
                  icon: const PixelIcon(PixelIcons.chevronStart),
                ),
              if (months == 1) const PixelGapX(2),
              // A middle one keeps the room of one, so that the weeks stand level.
              if (place > 0 || months == 1)
                Visibility(
                  visible: place == months - 1,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: PixelIconButton(
                    flat: true,
                    onPressed: header.next,
                    semanticLabel: header.nextLabel,
                    icon: const PixelIcon(PixelIcons.chevronEnd),
                  ),
                ),
            ],
          ),
        );
      },
      weekdayBuilder: (context, weekday, label) => SizedBox(
        height: grid.art(12),
        child: pixelLabel(
          // In a column a pixel short of its name, a name loses that
          // pixel, not the whole of itself.
          Text(
            _columnName(context, weekday, label),
            softWrap: false,
            overflow: TextOverflow.clip,
          ),
          style: theme.textTheme.caption,
          color: c.textMuted,
          alignment: AlignmentDirectional.center,
        ),
      ),
      monthsBuilder: (context, list) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, m) in list.indexed) ...[
            if (i > 0) const PixelGapX(12),
            Expanded(child: m),
          ],
        ],
      ),
      weekNumberBuilder: (context, number, label) => SizedBox(
        height: grid.art(cell),
        child: pixelLabel(
          Text(label),
          style: theme.textTheme.caption,
          color: c.textMuted,
          alignment: AlignmentDirectional.center,
        ),
      ),
      weekBuilder: (context, week, states, days) =>
          dayOf(week, states, days: days),
      dayBuilder: (context, day, states) => switch (day.unit) {
        RawCalendarUnit.day => dayOf(day, states),
        RawCalendarUnit.week => SizedBox(
          height: grid.art(cell),
          child: _DayFigure(day: day, layers: layers),
        ),
        // Where the page of the months is as high as that of the days, each
        // keeps its own height.
        _ => Center(heightFactor: 1, child: dayOf(day, states)),
      },
    );
    final month = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: grid.art(_widthOf(context, months: months, numbers: numbers)),
      ),
      child: calendar,
    );
    if (months > 1 || MediaQuery.sizeOf(context).width >= 480) return month;
    // On a phone a month is as wide as the page, less what is left of whole
    // art pixels: its days stay on the grid.
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) return month;
        final page = grid.floor(box.maxWidth);
        final wider = (page ~/ columns - cell) ~/ 2 * 2;
        if (wider <= 0) return month;
        final width = (cell + wider) * columns;
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: grid.art((page - width) ~/ 2),
          ),
          child: SizedBox(width: grid.art(width), child: calendar),
        );
      },
    );
  }
}

/// The name over the days, whose press shows the months of the year.
class _MonthName extends StatelessWidget {
  const _MonthName(
    this.label, {
    required this.onPressed,
    required this.maxLines,
  });

  final String label;
  final VoidCallback? onPressed;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final name = Padding(
      padding: EdgeInsets.symmetric(horizontal: grid.art(2)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: grid.art(16)),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: pixelLabel(
            Text(label),
            style: theme.textTheme.body,
            color: c.text,
            maxLines: maxLines,
          ),
        ),
      ),
    );
    if (onPressed == null) return name;
    return RawButton(
      onPressed: onPressed,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final pressed = states.contains(WidgetState.pressed);
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            painter: (canvas) {
              if (!pressed && !states.contains(WidgetState.hovered)) return;
              canvas.ditherShape(
                PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
                c.well.band,
                pressed ? 16 : 8,
              );
            },
            child: name,
          ),
        );
      },
    );
  }
}

/// The figures of [day], or the name of a month, a quarter or a year.
Widget _figure(
  BuildContext context,
  RawCalendarDayDetails day,
  PixelStyleOf look, {
  required bool isChosen,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  return pixelLabel(
    Text(day.label),
    style: look.text(theme.textTheme.body),
    color: !day.enabled
        ? c.textFaint
        : isChosen
        ? look.words(look.ramp(c.fill).onFace)
        : !day.inMonth
        ? c.textMuted
        : look.words(c.text),
    alignment: AlignmentDirectional.center,
  );
}

/// A day of a week that is chosen as a whole: its figures, and a line round them
/// where it is today.
class _DayFigure extends StatelessWidget {
  const _DayFigure({required this.day, required this.layers});

  final RawCalendarDayDetails day;
  final List<PixelStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final look = PixelStyleOf(layers, {
      if (day.isChosen) WidgetState.selected,
      if (!day.enabled) WidgetState.disabled,
    });
    final figure = _figure(context, day, look, isChosen: day.isChosen);
    if (!day.isToday || !day.inMonth) return figure;
    final c = PixelTheme.of(context).colors;
    return PixelPaint(
      painter: (canvas) => canvas.runs(
        PixelShape.box(
          canvas.width - 4,
          canvas.height - 6,
          PixelCorners.medium,
        ).outline(),
        day.isChosen ? look.ramp(c.fill).onFace : look.sideColor ?? c.fill.face,
        dx: 2,
        dy: 3,
      ),
      child: figure,
    );
  }
}

/// A day, or a week with its [days], or a month, a quarter or a year.
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.cell,
    required this.range,
    required this.finished,
    required this.layers,
    this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final int cell;
  final bool range;
  final bool finished;
  final List<PixelStyle?> layers;
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final isDay = day.unit == RawCalendarUnit.day;
    final chosen =
        day.isRangeStart ||
        day.isRangeEnd ||
        day.isPreviewEnd ||
        (isDay
            ? states.contains(WidgetState.selected) && !range
            : day.isChosen);
    final within = (day.inRange || day.inPreview) && !chosen;
    // A whole week fills its row, and a month whose range goes on in the next
    // row has no piece of the band there.
    final bandFrom =
        days == null &&
        (isDay || !day.isRowEnd && !day.isPreviewEnd) &&
        day.isRangeStart &&
        (finished || day.inPreview);
    final bandTo =
        days == null &&
        (isDay || !day.isRowStart && !day.isRangeStart) &&
        ((day.isRangeEnd && finished) || day.isPreviewEnd);
    // The places of months may end between two art pixels: the band reaches over
    // the next one.
    final over = isDay || days != null || day.isRowEnd ? 0 : 1;
    final hovered = day.enabled && states.contains(WidgetState.hovered);
    final pressed = day.enabled && states.contains(WidgetState.pressed);
    final look = PixelStyleOf(layers, {
      ...isDay ? states : states.difference(const {WidgetState.selected}),
      if (chosen) WidgetState.selected,
    });
    final ramp = look.ramp(c.fill);
    final wash = c.selection;
    final face = PixelPaint(
      painter: (canvas) {
        final s = PixelShape.box(
          canvas.width - 2,
          canvas.height - 2,
          PixelCorners.medium,
        );
        if (chosen && day.enabled) {
          canvas.shape(
            s,
            pressed
                ? ramp.shade
                : hovered
                ? Color.lerp(ramp.face, ramp.light, 0.5)!
                : ramp.face,
            dx: 1,
            dy: 1,
          );
          if (look.relief(theme.relief).bevels && !pressed) {
            final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
            canvas
              ..runs(light, ramp.light, dx: 1, dy: 1)
              ..runs(shade, ramp.shade, dx: 1, dy: 1);
          }
          canvas.runs(s.outline(), ramp.edge, dx: 1, dy: 1);
          return;
        }
        if (hovered || pressed) {
          canvas.ditherShape(s, c.well.band, pressed ? 16 : 8, dx: 1, dy: 1);
        }
        if (day.isToday && day.inMonth && days == null) {
          canvas.runs(s.outline(), look.sideColor ?? c.fill.face, dx: 1, dy: 1);
        }
      },
      child: days != null
          ? const SizedBox.expand()
          : _figure(context, day, look, isChosen: chosen),
    );
    return SizedBox(
      height: grid.art(cell),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (within || bandFrom != bandTo)
            Positioned.fill(
              child: PixelPaint(
                painter: (canvas) {
                  final w = canvas.width, h = canvas.height, half = w ~/ 2;
                  if (within) {
                    canvas.startRect(0, 2, w + over, h - 4, wash);
                  } else if (bandFrom) {
                    canvas.startRect(half, 2, w - half + over, h - 4, wash);
                  } else {
                    canvas.startRect(0, 2, half, h - 4, wash);
                  }
                },
              ),
            ),
          if (isDay)
            Center(
              child: PixelFocusMark(
                shown: states.contains(WidgetState.focused),
                // A narrow month (a long weekday line, a large text size)
                // gives a day less than its square: the square fits its
                // column, so what a tap reaches is what is drawn.
                child: LayoutBuilder(
                  builder: (context, box) => SizedBox.square(
                    dimension: grid.art(
                      math.min(cell, grid.floor(box.maxWidth)),
                    ),
                    child: face,
                  ),
                ),
              ),
            )
          else
            PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              child: face,
            ),
          ?days,
        ],
      ),
    );
  }
}

// Where a picker's window opens: under its field, at its start, or over the
// field when only that side holds the whole window. Where neither does, it
// takes the roomier side and its calendar scrolls.
// [beside] is the room of what stands beside the months.
RawPopoverPlacement _placement(
  BuildContext context, {
  bool numbers = false,
  double beside = 0,
}) {
  final grid = PixelGrid.of(context);
  return RawPopoverPlacement(
    gap: grid.art(2),
    margin: grid.art(4),
    fit: RawPopoverFit.whole,
    matchAnchorWidth: false,
    maxWidth: grid.art(2 * (numbers ? 8 : 7) * 28 + 12 + 16) + beside,
  );
}

// A picker window's content: [body] (the calendar, and the time) scrolling
// where the window is held short, and [keys] (Clear, or Cancel and OK) under
// it, [gap] art pixels down, always in view.
Widget _windowBody(Widget body, {Widget? keys, int gap = 4}) {
  final scrolled = SingleChildScrollView(child: body);
  if (keys == null) return scrolled;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Flexible(child: scrolled),
      PixelGapY(gap),
      keys,
    ],
  );
}

// [calendar] in a picker's window, a Clear key under it, at its end, when
// [clear] is given.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) =>
    _windowBody(
      calendar,
      keys: clear == null
          ? null
          : PixelButton.text(
              onPressed: clear,
              child: Text(
                RawWidgetsLocalizations.of(context).clearButtonTooltip,
              ),
            ),
    );

// A picker's field: a well showing [text] (or [hint], muted), [glyph] at its
// end; pressed, it opens what it picks from.
class _PickerWell extends StatelessWidget {
  const _PickerWell({
    required this.onPressed,
    required this.glyph,
    required this.layers,
    this.text,
    this.spoken,
    this.hint,
    this.isError = false,
    this.open = false,
    this.focusNode,
  });

  final VoidCallback? onPressed;
  final PixelIconData glyph;
  final List<PixelStyle?> layers;
  final String? text;
  final String? spoken;
  final String? hint;
  final bool isError;
  final bool open;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    return RawButton(
      focusNode: focusNode,
      onPressed: onPressed,
      expanded: open,
      // The frame's label names the field.
      semanticValue: spoken ?? text,
      isError: isError,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final look = PixelStyleOf(layers, states);
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            pixelRoom(
              theme,
              pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3),
            );
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: look.artMinimumSize(grid) ?? (24, pixelLeast(theme, 20)),
            painter: (canvas) => canvas.well(
              colors: c,
              effects: look.relief(theme.relief),
              hovered: states.contains(WidgetState.hovered) || open,
              disabled: disabled,
              error: isError,
              fill: disabled ? null : look.backgroundColor,
              edge: look.sideColor,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                room.left * u,
                room.top * u,
                room.right * u,
                room.bottom * u,
              ),
              child: Row(
                children: [
                  Expanded(
                    // A value takes the lines it needs, so a date never loses
                    // its time or its end; a hint keeps to one. The frame says
                    // the value once, in full: the shorter words drawn here
                    // aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: text != null,
                      child: pixelLabel(
                        Text(text ?? hint ?? ''),
                        maxLines: text == null ? 1 : null,
                        style: look.text(theme.textTheme.body),
                        color: disabled
                            ? c.textFaint
                            : (text == null ? c.textMuted : look.words(c.text)),
                      ),
                    ),
                  ),
                  const PixelGapX(2),
                  PixelIcon(
                    glyph,
                    color: isError
                        ? c.danger.face
                        : (disabled ? c.textFaint : look.glyph(c.textMuted)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A date field that opens a calendar. Choosing a day closes the calendar and
/// calls [onChanged].
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// ```dart
/// PixelDatePicker(labelText: 'Due back', value: due, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => due = d))
/// ```
///
/// {@category Forms}
class PixelDatePicker extends StatefulWidget {
  /// A date field with [value].
  const PixelDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the selected day, or null when it is cleared; null disables
  /// it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen, such as only weekdays; null allows them all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the calendar has a button that clears the day.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PixelThemeData.datePickerStyle], then
  /// [PixelThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `textStyle`, `padding`, `minimumSize`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The style of the calendar, as in [PixelCalendar.style].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDatePicker> createState() => _PixelDatePickerState();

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
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _PixelDatePickerState extends State<PixelDatePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final value = widget.value;
    final isOfDays = widget.unit == RawCalendarUnit.day;
    final numbers = _hasNumbers(widget.unit, widget.showWeekNumbers);
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context, numbers: numbers),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: [widget.style, theme.datePickerStyle, theme.textFieldStyle],
          text: value == null
              ? null
              : isOfDays
              ? words.formatMediumDate(value)
              : RawPeriodWords.of(context).dateLabel(
                  value,
                  unit: widget.unit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                ),
          spoken: value == null || !isOfDays
              ? null
              : words.formatFullDate(value),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _widest(context, info, numbers: numbers),
          ),
          child: PixelPopoverWindow(
            animation: info.animation,
            side: info.side,
            child: _clearable(
              context,
              PixelCalendar(
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                selectedDate: value,
                currentDate: widget.currentDate,
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
                showWeekNumbers: widget.showWeekNumbers,
                selectableDayPredicate: widget.selectableDayPredicate,
                autofocus: true,
                style: widget.calendarStyle,
                onDateChanged: (day) {
                  info.close();
                  change?.call(day);
                },
              ),
              value == null || !widget.clearable
                  ? null
                  : () {
                      info.close();
                      change?.call(null);
                    },
            ),
          ),
        ),
      ),
    );
  }
}

// The span as Flutter's Material range picker writes it: a year the two days
// share once, at the end, and none when that year is this one ("Sep 7 – Dec
// 18"; "Mar 1 – Apr 2, 2027"; "Dec 28, 2026 – Jan 3, 2027"). Pixel's letters
// are wide: two whole dates broke onto a second line in a phone's field in
// Arabic.
String _spanText(
  RawWidgetsLocalizations words,
  PixelDateRange span,
  DateTime today,
) {
  final a = span.start;
  final b = span.end;
  final shared = a.year == b.year;
  final first = shared
      ? words.formatShortMonthDay(a)
      : words.formatMediumDate(a);
  final last = shared && b.year == today.year
      ? words.formatShortMonthDay(b)
      : words.formatMediumDate(b);
  return '$first – $last';
}

/// A field for a range of days. Choosing a start and an end closes the calendar
/// and calls [onChanged].
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// PixelDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (r) => setState(() => away = r))
/// ```
///
/// {@category Forms}
class PixelDateRangePicker extends StatefulWidget {
  /// A date-range field with [value].
  const PixelDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen range; null shows [hintText].
  final PixelDateRange? value;

  /// Called with the range when both ends are chosen, or with null when it is
  /// cleared; null disables it.
  final ValueChanged<PixelDateRange?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// Whether the calendar has a button that clears the range.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, as in [PixelDatePicker.style].
  final PixelStyle? style;

  /// The style of the calendar, as in [PixelCalendar.style].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDateRangePicker> createState() => _PixelDateRangePickerState();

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
      ..add(DiagnosticsProperty<PixelDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

class _PixelDateRangePickerState extends State<PixelDateRangePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final span = widget.value;
    final beside = widget.namedRanges.isEmpty
        ? 0.0
        : PixelNamedRanges.roomOf(context);
    // Two months side by side when the view holds them and their window.
    final isOfDays = widget.unit == RawCalendarUnit.day;
    final numbers = _hasNumbers(widget.unit, widget.showWeekNumbers);
    final wide =
        MediaQuery.sizeOf(context).width >=
        PixelGrid.of(context)
                .art(_widthOf(context, months: 2, numbers: numbers) + 28) +
            beside;
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context, numbers: numbers, beside: beside),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: [widget.style, theme.datePickerStyle, theme.textFieldStyle],
          text: span == null
              ? null
              : !isOfDays
              ? RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(span.start, span.end),
                  unit: widget.unit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                )
              : _spanText(words, span, widget.currentDate ?? DateTime.now()),
          spoken: span == null || !isOfDays
              ? null
              : [
                  words.formatFullDate(span.start),
                  words.formatFullDate(span.end),
                ].join(' – '),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _widest(context, info, numbers: numbers),
          ),
          child: PixelPopoverWindow(
            animation: info.animation,
            side: info.side,
            child: _clearable(
              context,
              PixelCalendar.range(
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                selectedRange: span,
                currentDate: widget.currentDate,
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
                showWeekNumbers: widget.showWeekNumbers,
                // Months, quarters and years are a page by themselves.
                months:
                    wide && (isOfDays || widget.unit == RawCalendarUnit.week)
                    ? 2
                    : 1,
                namedRanges: widget.namedRanges,
                autofocus: true,
                style: widget.calendarStyle,
                onRangeChanged: (range) {
                  info.close();
                  change?.call(range);
                },
              ),
              span == null || !widget.clearable
                  ? null
                  : () {
                      info.close();
                      change?.call(null);
                    },
            ),
          ),
        ),
      ),
    );
  }
}

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(
  BuildContext context,
  RawPopoverInfo info, {
  bool numbers = false,
}) {
  final field = info.anchorRect.width;
  // A week and the window's sides, in the pixels the theme draws.
  final month = PixelGrid.of(context)
      .art(_widthOf(context, months: 1, numbers: numbers) + 12);
  return info.maxSize.width < 464 &&
          field >= math.max(304, month) &&
          field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

// A time field's well round its [segments].
Widget _timeWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required List<PixelStyle?> layers,
  required bool isError,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final u = grid.unit;
  final look = PixelStyleOf(layers, states);
  final room =
      look.artPadding(grid, Directionality.of(context)) ??
      pixelRoom(theme, pixelInsetsFor(Directionality.of(context), 4, 3, 4, 3));
  // A segment's target reaches into the well's room above and below its line,
  // so the well stays as high as a text field's.
  final body = theme.textTheme.body;
  final line = (body.fontSize ?? 14) * (body.height ?? 1);
  final reach = RawTapTargets.of(context).sizeOn().height;
  double beside(num room) =>
      grid.ceilExtent(math.max(0, room * u - math.max(0, reach - line) / 2));
  return PixelFocusMark(
    shown: states.contains(WidgetState.focused),
    child: PixelPaint(
      minSize: look.artMinimumSize(grid) ?? (24, pixelLeast(theme, 20)),
      painter: (canvas) => canvas.well(
        colors: c,
        effects: look.relief(theme.relief),
        hovered: states.contains(WidgetState.hovered),
        disabled: states.contains(WidgetState.disabled),
        error: isError,
        fill: states.contains(WidgetState.disabled)
            ? null
            : look.backgroundColor,
        edge: look.sideColor,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          room.left * u,
          beside(room.top),
          room.right * u,
          beside(room.bottom),
        ),
        child: segments,
      ),
    ),
  );
}

// A time segment: its figures, the one the keys are on washed in the
// selection colour as typed-over text is.
Widget _timeSegment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required List<PixelStyle?> layers,
  required bool enabled,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final look = PixelStyleOf(layers, segment.states);
  final on = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    child: PixelPaint(
      painter: (canvas) {
        if (!on) return;
        canvas.shape(
          PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
          c.selection,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: grid.art(1)),
        child: pixelLabel(
          Text(segment.text),
          style: look.text(theme.textTheme.body),
          color: !enabled
              ? c.textFaint
              : segment.isPlaceholder
              ? c.textMuted
              : look.words(c.text),
        ),
      ),
    ),
  );
}

Widget _timeLiteral(BuildContext context, String literal, bool enabled) {
  final theme = PixelTheme.of(context);
  return pixelLabel(
    Text(literal),
    style: theme.textTheme.body,
    color: enabled ? theme.colors.textMuted : theme.colors.textFaint,
  );
}

/// A field to type a time into. The up and down arrow keys change the hour or
/// the minute.
///
/// ```dart
/// PixelTimeField(labelText: 'Remind me at', value: const PixelTime(hour: 20, minute: 30), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Forms}
class PixelTimeField extends StatelessWidget {
  /// A field at [value].
  const PixelTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The time; null while the field is empty.
  final PixelTime? value;

  /// Called with the new time; null disables it.
  final ValueChanged<PixelTime?>? onChanged;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it shows 24 hours instead of AM and PM; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.timeFieldStyle], then
  /// [PixelThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`,
  /// `padding`, `minimumSize` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final enabled = onChanged != null;
    final layers = [style, theme.timeFieldStyle, theme.textFieldStyle];
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawTimeField(
          value: value,
          onChanged: onChanged,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? semanticLabel,
          frameBuilder: (context, states, segments) => _timeWell(
            context,
            states,
            segments,
            layers: layers,
            isError: errorText != null || RawInputDecorator.isErrorOf(context),
          ),
          literalBuilder: (context, literal) =>
              _timeLiteral(context, literal, enabled),
          segmentBuilder: (context, segment) =>
              _timeSegment(context, segment, layers: layers, enabled: enabled),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelTime>('value', value));
  }
}

/// A field to type a start and an end into, such as opening hours. It shows how
/// long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// PixelTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
///
/// {@category Forms}
class PixelTimeRangePicker extends StatelessWidget {
  /// A field for the range [value].
  const PixelTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in. There is a star after the label, and a
  /// screen reader says so.
  final bool required;

  /// Whether it has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, for a field without a label.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.timeFieldStyle], then
  /// [PixelThemeData.textFieldStyle].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final layers = [style, theme.timeFieldStyle, theme.textFieldStyle];
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: error,
      required: required,
      enabled: enabled,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? semanticLabel,
          frameBuilder: (context, states, times) => _timeWell(
            context,
            states,
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: grid.art(6),
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, on a line of its own.
                      padding: EdgeInsets.symmetric(
                        horizontal: grid.art(1),
                        vertical: grid.art(2),
                      ),
                      child: pixelLabel(
                        Text(
                          [
                            periods.durationLabel(range.duration),
                            if (range.endsNextDay) periods.nextDayLabel,
                          ].join(' · '),
                        ),
                        style: theme.textTheme.caption,
                        color: c.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
            layers: layers,
            isError: error != null || RawInputDecorator.isErrorOf(context),
          ),
          separatorBuilder: (context) => Padding(
            padding: EdgeInsets.symmetric(horizontal: grid.art(2)),
            child: _timeLiteral(context, '–', enabled),
          ),
          literalBuilder: (context, literal) =>
              _timeLiteral(context, literal, enabled),
          segmentBuilder: (context, segment) =>
              _timeSegment(context, segment, layers: layers, enabled: enabled),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A field for a day and a time. It opens a calendar with a time field below
/// it.
///
/// The choice counts when the user presses OK; Cancel and Escape close it
/// without a change.
///
/// ```dart
/// PixelDateTimePicker(labelText: 'Starts', value: at, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Forms}
class PixelDateTimePicker extends StatefulWidget {
  /// A field with [value].
  const PixelDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The day and the time; null shows [hintText].
  final DateTime? value;

  /// Called with the day and the time when the user presses OK; null disables
  /// it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen, such as only weekdays; null allows them all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it shows 24 hours instead of AM and PM; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, as in [PixelDatePicker.style].
  final PixelStyle? style;

  /// The style of the calendar, as in [PixelCalendar.style].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDateTimePicker> createState() => _PixelDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('value', value));
  }
}

class _PixelDateTimePickerState extends State<PixelDateTimePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    final change = widget.onChanged;
    final at = widget.value;
    String clock(DateTime t) => words.formatTimeOfDay(
      PixelTime(hour: t.hour, minute: t.minute),
      alwaysUse24HourFormat: h24,
    );
    final layers = [widget.style, theme.datePickerStyle, theme.textFieldStyle];
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: layers,
          text: at == null
              ? null
              : [words.formatMediumDate(at), clock(at)].join(' '),
          spoken: at == null
              ? null
              : [words.formatFullDate(at), clock(at)].join(' '),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => PixelPopoverWindow(
          animation: info.animation,
          side: info.side,
          // As wide as the calendar, its type no larger than 1.3 times.
          child: PixelTheme.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Builder(
              builder: (context) => SizedBox(
                width: PixelGrid.of(context).art(7 * _cell(context)),
                child: RawDateTimePicker(
                  initialValue: at,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  currentDate: widget.currentDate,
                  selectable: widget.selectableDayPredicate,
                  onCommit: (when) {
                    info.close();
                    change?.call(when);
                  },
                  onCancel: info.close,
                  builder: (context, picker) => _windowBody(
                    _CalendarView(
                      controller: picker.calendar,
                      range: false,
                      autofocus: true,
                      style: widget.calendarStyle,
                    ),
                    gap: 6,
                    // The time and the keys stay in view under a calendar that scrolls, on
                    // one line where it holds them.
                    keys: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowAlignment: OverflowBarAlignment.end,
                      overflowSpacing: PixelGrid.of(context).art(4),
                      children: [
                        RawTimeField(
                          value: picker.time,
                          onChanged: picker.onTimeChanged,
                          onEditingComplete: picker.commit,
                          alwaysUse24HourFormat: h24,
                          semanticLabel: words.timePickerInputHelpText,
                          frameBuilder: (context, states, segments) =>
                              _timeWell(
                                context,
                                states,
                                segments,
                                layers: layers,
                                isError: false,
                              ),
                          literalBuilder: (context, literal) =>
                              _timeLiteral(context, literal, true),
                          segmentBuilder: (context, segment) => _timeSegment(
                            context,
                            segment,
                            layers: layers,
                            enabled: true,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PixelButton.text(
                              onPressed: picker.cancel,
                              child: Text(words.cancelButtonLabel),
                            ),
                            const PixelGapX(4),
                            PixelButton.primary(
                              onPressed: picker.commit,
                              child: Text(words.okButtonLabel),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A weekday over its column. Chinese says 周 before every day's own sign, two
// signs that fill the column: the seven names ran into one line. The day's
// sign alone says it, as calendars in Chinese print it.
String _columnName(BuildContext context, int weekday, String name) {
  final narrow = RawWidgetsLocalizations.of(context)
      .formatNarrowWeekday(weekday);
  return name.endsWith(narrow) ? narrow : name;
}
