import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'named_ranges.dart';
import 'menu.dart' show HologramPanel;
import 'text_field.dart' show HologramField;

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// A time of day.
///
/// {@category Parts}
typedef HologramTime = RawTimeOfDay;

/// A range of days, with both [start] and [end] in it.
///
/// {@category Parts}
@immutable
class HologramDateRange {
  /// The days from [start] to [end], without their time.
  HologramDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is HologramDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'HologramDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

// A day's square: the figures' line with room round it, never smaller than
// a control is tall. The calendar's type stops at 1.3 times, as Material's
// does, so a month keeps its seven columns on a phone.
double _cell(BuildContext context) {
  final theme = HologramTheme.of(context);
  final line = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(0),
      style: theme.textTheme.body,
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final cell = math.max(
    theme.density.height(theme.controlHeight),
    (line.height + 16).ceilToDouble(),
  );
  line.dispose();
  return cell;
}

const double _monthGap = 20;

bool _hasNumbers(RawCalendarUnit unit, bool? showWeekNumbers) =>
    showWeekNumbers ?? unit == RawCalendarUnit.week;

// The width of [months] side by side, of weeks with their numbers or without.
double _widthOf(
  BuildContext context, {
  required int months,
  required bool numbers,
}) => months * (numbers ? 8 : 7) * _cell(context) + (months - 1) * _monthGap;

/// A calendar to choose a day, or with [HologramCalendar.range] a range of
/// days. A press on the month's name shows the months of the year.
/// With [unit] it is for whole weeks, months, quarters or years.
///
/// The arrow keys move by a day or a week, and Page Up and Page Down by a
/// month.
///
/// ```dart
/// HologramCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
///
/// {@category Parts}
class HologramCalendar extends StatefulWidget {
  /// A calendar to choose a day.
  const HologramCalendar({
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

  /// A calendar to choose a range of days: the first tap is its start and the
  /// second its end.
  const HologramCalendar.range({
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

  /// Called with the chosen day; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final HologramDateRange? selectedRange;

  /// Called with the range when both ends are chosen; null disables the
  /// calendar.
  final ValueChanged<HologramDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day to mark as today; null uses the date of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all days from [firstDate] to
  /// [lastDate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// The number of months beside each other.
  /// With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Ranges with a name, such as "Last 7 days", beside the months or above
  /// them. The one that is chosen is marked.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of the days, over [HologramThemeData.calendarStyle], with
  /// [WidgetState.selected] for a chosen day.
  ///
  /// Uses `sideColor` for the surface, `foregroundColor`, `textStyle` and
  /// `borderRadius`.
  final RawStyle? style;

  final bool _range;

  @override
  State<HologramCalendar> createState() => _HologramCalendarState();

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
        DiagnosticsProperty<HologramDateRange>('selectedRange', selectedRange),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _HologramCalendarState extends State<HologramCalendar> {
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
  void didUpdateWidget(HologramCalendar old) {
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
      widget.onRangeChanged?.call(
        HologramDateRange(start: r.start, end: r.end!),
      );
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
        : HologramNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: months,
            width: _widthOf(context, months: months, numbers: numbers),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

// The calendar's face over [controller]: a [HologramCalendar]'s and a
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
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final cell = _cell(context);
    final layers = [style, theme.calendarStyle];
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

    return ConstrainedBox(
      constraints: BoxConstraints(
        // On a phone as wide as the page.
        maxWidth: MediaQuery.sizeOf(context).width < 480
            ? double.infinity
            : _widthOf(context, months: months, numbers: numbers),
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        firstWeekday: firstWeekday,
        showWeekNumbers: numbers,
        minDayWidth: cell,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _MonthName(header.label, onPressed: header.zoomOut),
                ),
              ),
              // Months side by side turn from their outer keys. One that
              // leads nowhere is dim, and stays.
              _MonthKey(
                shown: header.index == 0,
                onPressed: header.previous,
                label: header.previousLabel,
                glyph: RawGlyph.chevronStart,
              ),
              if (months == 1) const SizedBox(width: 4),
              _MonthKey(
                shown: header.index == months - 1,
                onPressed: header.next,
                label: header.nextLabel,
                glyph: RawGlyph.chevronEnd,
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: t.caption.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in list.indexed) ...[
              if (i > 0) const SizedBox(width: _monthGap),
              Expanded(child: m),
            ],
          ],
        ),
        weekNumberBuilder: (context, number, label) => SizedBox(
          height: cell,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: t.caption.copyWith(
                color: c.inkMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        weekBuilder: (context, week, states, days) =>
            dayOf(week, states, days: days),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.day => dayOf(day, states),
          RawCalendarUnit.week => SizedBox(
            height: cell,
            child: _DayFigure(day: day, layers: layers),
          ),
          // Where the page of the months is as high as that of the days, each
          // keeps its own height.
          _ => Center(heightFactor: 1, child: dayOf(day, states)),
        },
      ),
    );
  }
}

/// A button to the previous or next month. When it isn't [shown] it only takes
/// its height, so that the weeks of several months line up.
class _MonthKey extends StatelessWidget {
  const _MonthKey({
    required this.shown,
    required this.onPressed,
    required this.label,
    required this.glyph,
  });

  final bool shown;
  final VoidCallback? onPressed;
  final String label;
  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final key = HologramIconButton(
      onPressed: onPressed,
      semanticLabel: label,
      icon: HologramTheme.glyph(context, glyph),
    );
    if (shown) return key;
    return Visibility(
      visible: false,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: Align(widthFactor: 0, heightFactor: 1, child: key),
    );
  }
}

/// The name over the days, whose press shows the months of the year.
class _MonthName extends StatelessWidget {
  const _MonthName(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final name = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        label,
        style: theme.textTheme.bodyStrong.copyWith(color: theme.colors.ink),
      ),
    );
    if (onPressed == null) return name;
    final reach = RawTapTargets.of(context).sizeOn().height;
    return RawButton(
      onPressed: onPressed,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => HologramSurface(
        kind: HologramSurfaceKind.quiet,
        states: states,
        radius: hologramCorner(theme, 6),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: reach),
          child: Center(widthFactor: 1, heightFactor: 1, child: name),
        ),
      ),
    );
  }
}

Set<WidgetState> _statesOf(
  RawCalendarDayDetails day,
  Set<WidgetState> states, {
  required bool isChosen,
}) => {
  ...states.where((state) => state != WidgetState.selected),
  if (isChosen) WidgetState.selected,
  if (!day.enabled) WidgetState.disabled,
};

/// The figures of [day], or the name of a month, a quarter or a year.
Widget _figure(
  BuildContext context,
  RawCalendarDayDetails day,
  RawStyleOf look, {
  required bool isChosen,
}) {
  final theme = HologramTheme.of(context);
  return Text(
    day.label,
    maxLines: 1,
    style: (look.textStyle ?? theme.textTheme.body).copyWith(
      color: look.foregroundColor ?? _inkOf(theme, day, isChosen: isChosen),
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

Color _inkOf(
  HologramThemeData theme,
  RawCalendarDayDetails day, {
  required bool isChosen,
}) {
  final c = theme.colors;
  return !day.enabled
      ? hologramWords(theme, {WidgetState.disabled}, c.inkFaint)
      : isChosen
      ? (c.isDark ? c.ink : c.onSolid)
      : !day.inMonth
      ? c.inkFaint
      : c.ink;
}

/// A day of a week that is chosen as a whole: its figures, and a line round them
/// where it is today.
class _DayFigure extends StatelessWidget {
  const _DayFigure({required this.day, required this.layers});

  final RawCalendarDayDetails day;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf(
      layers,
      _statesOf(day, const {}, isChosen: day.isChosen),
    );
    final figure = Center(
      child: _figure(context, day, look, isChosen: day.isChosen),
    );
    if (!day.isToday || !day.inMonth) return figure;
    return Center(
      child: SizedBox.square(
        dimension: 30,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: day.isChosen
                  ? _inkOf(theme, day, isChosen: true)
                  : theme.colors.light,
            ),
            borderRadius: BorderRadius.circular(hologramCorner(theme, 6)),
          ),
          child: figure,
        ),
      ),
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
  final double cell;
  final bool range;
  final bool finished;
  final List<RawStyle?> layers;
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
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
    final lit = _statesOf(day, states, isChosen: chosen);
    final look = RawStyleOf(layers, lit);
    final side = cell - 4;
    final radius = hologramRadiusOf(
      look,
      math.min(theme.controlRadius, side / 2),
    );
    final today = day.isToday && day.inMonth;
    final kind = chosen
        ? HologramSurfaceKind.primary
        : today && days == null
        ? HologramSurfaceKind.control
        : HologramSurfaceKind.quiet;
    // The band of a span: a faint plane lit along its top and its foot, in
    // plain paint cut square at each day's sides, so day after day it joins
    // into one band.
    final night = theme.isDark;
    Widget band() => RawCalendarBand(
      child: HologramLightPaint(
        painter: (canvas, day, pen) {
          // Its sides on whole pixels, so that a week's band is one piece.
          canvas
            ..save()
            ..clipRect(
              Rect.fromLTRB(day.left, day.top - 1, day.right, day.bottom + 1),
              doAntiAlias: false,
            );
          final rect = Rect.fromLTRB(
            day.left - 1,
            day.top,
            day.right + 1,
            day.bottom,
          );
          pen.plane(
            canvas,
            Path()..addRect(rect),
            c.light,
            emitterY: rect.bottom,
            farY: rect.top,
            fill: night ? 0.08 : 0.4,
          );
          for (final y in [rect.top + 0.5, rect.bottom - 0.5]) {
            pen.line(
              canvas,
              Path()
                ..moveTo(rect.left, y)
                ..lineTo(rect.right, y),
              c.light,
              width: 1,
              strength: night ? 0.55 : 0.7,
              cap: StrokeCap.butt,
            );
          }
          canvas.restore();
        },
      ),
    );
    Widget piece({required bool start}) => PositionedDirectional(
      start: start ? cell / 2 : 0,
      end: start ? 0 : cell / 2,
      top: 2,
      bottom: 2,
      child: band(),
    );
    final face = HologramSurface(
      kind: kind,
      states: lit,
      color: look.sideColor,
      effects: look.effects,
      radius: radius,
      child: Center(
        child: days != null
            ? null
            : isDay
            ? _figure(context, day, look, isChosen: chosen)
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _figure(context, day, look, isChosen: chosen),
                ),
              ),
      ),
    );
    return SizedBox(
      height: cell,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (within)
            Positioned.fill(top: 2, bottom: 2, child: band())
          else if (bandFrom != bandTo)
            piece(start: bandFrom),
          if (isDay)
            Center(
              child: SizedBox.square(dimension: side, child: face),
            )
          else
            Padding(padding: const EdgeInsets.all(2), child: face),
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
  int months = 1,
  bool numbers = false,
  double beside = 0,
}) => RawPopoverPlacement(
  gap: 6,
  margin: 8,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
  maxWidth: _widthOf(context, months: months, numbers: numbers) + 32 + beside,
);

// A picker window's content: [body] (the calendar, and the time) scrolling
// where the window is held short, and [keys] (Clear, or Cancel and OK) under
// it, always in view.
Widget _windowBody(Widget body, {Widget? keys}) {
  final scrolled = _ScrollWhenShort(child: body);
  return Padding(
    padding: const EdgeInsets.all(12),
    child: keys == null
        ? scrolled
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(child: scrolled),
              const SizedBox(height: 10),
              keys,
            ],
          ),
  );
}

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

// A picker's window: a raised panel building from its emitter toward the
// field's far side.
Widget _window(RawPopoverInfo info, Widget child) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: _widest(info)),
  child: HologramPanel(
    animation: info.animation,
    buildDown: info.side == RawPopoverSide.below,
    child: child,
  ),
);

// [calendar] in a picker's window, a Clear key under it, at its end, when
// [clear] is given.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) =>
    _windowBody(
      calendar,
      keys: clear == null
          ? null
          : HologramButton.text(
              onPressed: clear,
              child: Text(
                RawWidgetsLocalizations.of(context).clearButtonTooltip,
              ),
            ),
    );

// A picker's field: a control's plane showing [text] (or [hint], faint),
// [glyph] at its end; pressed, it opens what it picks from, and stays lit
// while that is open.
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
  final RawGlyph glyph;
  final List<RawStyle?> layers;
  final String? text;
  final String? spoken;
  final String? hint;
  final bool isError;
  final bool open;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return RawButton(
      focusNode: focusNode,
      onPressed: onPressed,
      expanded: open,
      // The frame's label names the field.
      semanticValue: spoken ?? text,
      isError: isError,
      mouseCursor: hologramCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final look = RawStyleOf(layers, states);
        return HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {
            ...states,
            if (open) WidgetState.hovered,
            if (isError) WidgetState.error,
          },
          color: look.sideColor,
          effects: look.effects,
          radius: hologramRadiusOf(look, theme.controlRadius),
          child: RawControlBox(
            minHeight: hologramFieldHeight(context, look),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  theme.density.padding(
                    const EdgeInsetsDirectional.fromSTEB(
                      14,
                      8,
                      10,
                      8,
                    ).resolve(Directionality.of(context)),
                  ),
              child: Row(
                children: [
                  // A value takes the lines it needs, so a date never loses
                  // its time or its end; a hint keeps to one.
                  Expanded(
                    // The frame says the value once, in full: the shorter
                    // words drawn here aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: text != null,
                      child: Text(
                        text ?? hint ?? '',
                        maxLines: text == null ? 1 : null,
                        overflow: text == null ? TextOverflow.ellipsis : null,
                        style: (look.textStyle ?? theme.textTheme.body)
                            .copyWith(
                              color: disabled || text == null
                                  ? c.inkFaint
                                  : (look.foregroundColor ?? c.ink),
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconTheme.merge(
                    data: IconThemeData(
                      color: isError
                          ? c.danger
                          : disabled
                          ? c.inkFaint
                          : (look.iconColor ?? c.inkMuted),
                      size: look.iconSize ?? hologramGlyphSize(context, 18),
                    ),
                    child: HologramTheme.glyph(context, glyph),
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

/// A field that shows a date and opens a calendar to choose another.
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// The date is written as in the user's language. A chosen day closes the
/// calendar. With [clearable] there is a button to remove the date.
///
/// ```dart
/// HologramDatePicker(labelText: 'Due', value: due, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => due = d))
/// ```
///
/// {@category Parts}
class HologramDatePicker extends StatefulWidget {
  /// A field for the date [value].
  const HologramDatePicker({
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

  /// Called with the chosen day, or with null when it is removed; null disables
  /// the field.
  final ValueChanged<DateTime?>? onChanged;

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

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in. There is a star after the label, and a
  /// screen reader says so.
  final bool required;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day to mark as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen; null allows all days from [firstDate] to
  /// [lastDate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether there is a button below the calendar to remove the date.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, over [HologramThemeData.datePickerStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor`,
  /// `textStyle`, `iconColor`, `iconSize`, `padding`, `minimumSize`,
  /// `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  /// The style of the calendar, as [HologramCalendar.style].
  final RawStyle? calendarStyle;

  @override
  State<HologramDatePicker> createState() => _HologramDatePickerState();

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

class _HologramDatePickerState extends State<HologramDatePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final value = widget.value;
    final isOfDays = widget.unit == RawCalendarUnit.day;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(
          context,
          numbers: _hasNumbers(widget.unit, widget.showWeekNumbers),
        ),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
          layers: [widget.style, theme.datePickerStyle],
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
        overlayBuilder: (context, info) => _window(
          info,
          _clearable(
            context,
            HologramCalendar(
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
    );
  }
}

/// A field that shows a range of days and opens a calendar to choose another.
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// The calendar shows two months where there is room, and closes when both ends
/// are chosen. With [clearable] there is a button to remove the range.
///
/// ```dart
/// HologramDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (r) => setState(() => away = r))
/// ```
///
/// {@category Parts}
class HologramDateRangePicker extends StatefulWidget {
  /// A field for the range [value].
  const HologramDateRangePicker({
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
  final HologramDateRange? value;

  /// Called with the chosen range, or with null when it is removed; null
  /// disables the field.
  final ValueChanged<HologramDateRange?>? onChanged;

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

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in. There is a star after the label, and a
  /// screen reader says so.
  final bool required;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day to mark as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, such as "Last 7 days", beside the calendar or above
  /// it. The one that is chosen is marked.
  final List<RawNamedDateRange> namedRanges;

  /// Whether there is a button below the calendar to remove the range.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as [HologramDatePicker.style].
  final RawStyle? style;

  /// The style of the calendar, as [HologramCalendar.style].
  final RawStyle? calendarStyle;

  @override
  State<HologramDateRangePicker> createState() =>
      _HologramDateRangePickerState();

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
      ..add(DiagnosticsProperty<HologramDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

class _HologramDateRangePickerState extends State<HologramDateRangePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final span = widget.value;
    final beside = widget.namedRanges.isEmpty ? 0.0 : HologramNamedRanges.room;
    // Two months side by side when the view holds them and their window.
    final numbers = _hasNumbers(widget.unit, widget.showWeekNumbers);
    final wide =
        MediaQuery.sizeOf(context).width >=
        _widthOf(context, months: 2, numbers: numbers) + 48 + beside;
    final isOfDays = widget.unit == RawCalendarUnit.day;
    // Months, quarters and years are a page by themselves.
    final months = wide && (isOfDays || widget.unit == RawCalendarUnit.week)
        ? 2
        : 1;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(
          context,
          months: months,
          numbers: numbers,
          beside: beside,
        ),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
          layers: [widget.style, theme.datePickerStyle],
          text: span == null
              ? null
              : !isOfDays
              ? RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(span.start, span.end),
                  unit: widget.unit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                )
              : [
                  words.formatMediumDate(span.start),
                  words.formatMediumDate(span.end),
                ].join(' – '),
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
        overlayBuilder: (context, info) => _window(
          info,
          _clearable(
            context,
            HologramCalendar.range(
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectedRange: span,
              currentDate: widget.currentDate,
              unit: widget.unit,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
              months: months,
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
    );
  }
}

// A time field's control round its [segments].
Widget _timeWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required List<RawStyle?> layers,
  required bool isError,
}) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf(layers, states);
  return HologramSurface(
    kind: HologramSurfaceKind.control,
    states: {...states, if (isError) WidgetState.error},
    color: look.sideColor,
    effects: look.effects,
    radius: hologramRadiusOf(look, theme.controlRadius),
    child: RawControlBox(
      minHeight: hologramFieldHeight(context, look),
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            // With the 4 round its figures, a text field's 14.
            const EdgeInsets.symmetric(horizontal: 10),
        child: segments,
      ),
    ),
  );
}

// A time segment: its figures, the one the keys are on lit as a chosen
// segment is. A press takes the field's height, its light only its figures'.
Widget _timeSegment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required List<RawStyle?> layers,
  required bool enabled,
}) {
  final theme = HologramTheme.of(context);
  final c = theme.colors;
  final look = RawStyleOf(layers, segment.states);
  final on = segment.states.contains(WidgetState.focused);
  final words = Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    child: Text(
      segment.text,
      style: (look.textStyle ?? theme.textTheme.body).copyWith(
        color: !enabled
            ? c.inkFaint
            : segment.isPlaceholder
            ? c.inkFaint
            : (look.foregroundColor ?? c.ink),
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: hologramFieldHeight(context, const RawStyleOf([], {})),
    ),
    child: Center(
      widthFactor: 1,
      child: on
          ? HologramSurface(
              kind: HologramSurfaceKind.segment,
              states: const {WidgetState.selected},
              effects: look.effects,
              radius: hologramCorner(theme, 6),
              child: words,
            )
          : words,
    ),
  );
}

Widget _timeLiteral(BuildContext context, String literal, bool enabled) {
  final theme = HologramTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Text(
      literal,
      style: theme.textTheme.body.copyWith(
        color: enabled ? theme.colors.inkMuted : theme.colors.inkFaint,
      ),
    ),
  );
}

/// A field to type a time, with the hour and the minute apart, and AM or PM
/// where the user's language has them.
///
/// The up and down arrow keys change the one with the focus, and a typed number
/// moves on to the next.
///
/// ```dart
/// HologramTimeField(labelText: 'Remind me at', value: const HologramTime(hour: 20, minute: 30), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Parts}
class HologramTimeField extends StatelessWidget {
  /// A field for the time [value].
  const HologramTimeField({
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

  /// The time; null for an empty field.
  final HologramTime? value;

  /// Called with the new time; null disables the field.
  final ValueChanged<HologramTime?>? onChanged;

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

  /// Its style, over [HologramThemeData.timeFieldStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor`,
  /// `textStyle`, `padding`, `minimumSize` and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final enabled = onChanged != null;
    final layers = [style, theme.timeFieldStyle];
    final field = HologramField(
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
    // Beside other widgets in a row, with no width to fill, it is as wide as
    // its figures.
    return LayoutBuilder(
      builder: (context, box) =>
          box.hasBoundedWidth ? field : IntrinsicWidth(child: field),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HologramTime>('value', value));
  }
}

/// A field to type a start and an end into, such as opening hours. It shows how
/// long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// HologramTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
///
/// {@category Parts}
class HologramTimeRangePicker extends StatelessWidget {
  /// A field for the range [value].
  const HologramTimeRangePicker({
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

  /// Its style, over [HologramThemeData.timeFieldStyle], as
  /// [HologramTimeField.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = HologramTheme.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final layers = [style, theme.timeFieldStyle];
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return HologramField(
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
              spacing: 12,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, on a line of its own.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        [
                          periods.durationLabel(range.duration),
                          if (range.endsNextDay) periods.nextDayLabel,
                        ].join(' · '),
                        style: theme.textTheme.caption.copyWith(
                          color: theme.colors.inkMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            layers: layers,
            isError: error != null || RawInputDecorator.isErrorOf(context),
          ),
          separatorBuilder: (context) => _timeLiteral(context, '–', enabled),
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

/// A field that shows a day and a time and opens a calendar with a time field
/// to choose others.
///
/// OK, or Enter in the time field, calls [onChanged]. Cancel and Escape keep
/// the old value.
///
/// ```dart
/// HologramDateTimePicker(labelText: 'Starts', value: at, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Parts}
class HologramDateTimePicker extends StatefulWidget {
  /// A field for the day and time [value].
  const HologramDateTimePicker({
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

  /// The chosen day and time; null shows [hintText].
  final DateTime? value;

  /// Called with the new day and time; null disables the field.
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

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in. There is a star after the label, and a
  /// screen reader says so.
  final bool required;

  /// The day to mark as today; null uses the date of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all days from [firstDate] to
  /// [lastDate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the time has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as [HologramDatePicker.style]. The time below the
  /// calendar uses [HologramThemeData.timeFieldStyle].
  final RawStyle? style;

  /// The style of the calendar, as [HologramCalendar.style].
  final RawStyle? calendarStyle;

  @override
  State<HologramDateTimePicker> createState() => _HologramDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('value', value));
  }
}

class _HologramDateTimePickerState extends State<HologramDateTimePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    final change = widget.onChanged;
    final at = widget.value;
    String clock(DateTime t) => words.formatTimeOfDay(
      HologramTime(hour: t.hour, minute: t.minute),
      alwaysUse24HourFormat: h24,
    );
    final layers = [widget.style, theme.datePickerStyle];
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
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
        overlayBuilder: (context, info) => _window(
          info,
          // As wide as the calendar, its type no larger than 1.3 times.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Builder(
              builder: (context) => SizedBox(
                width: 7 * _cell(context) + 24,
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
                    // The time and the keys stay in view under a calendar
                    // that scrolls, on one line where it holds them.
                    keys: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowAlignment: OverflowBarAlignment.end,
                      overflowSpacing: 10,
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
                                layers: [theme.timeFieldStyle],
                                isError: false,
                              ),
                          literalBuilder: (context, literal) =>
                              _timeLiteral(context, literal, true),
                          segmentBuilder: (context, segment) => _timeSegment(
                            context,
                            segment,
                            layers: [theme.timeFieldStyle],
                            enabled: true,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HologramButton.text(
                              onPressed: picker.cancel,
                              child: Text(words.cancelButtonLabel),
                            ),
                            const SizedBox(width: 8),
                            HologramButton.primary(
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

// [child] scrolling only while it is taller than its room. A scroll view a
// touch could drag holds every press under it for the press timeout (100
// ms), in case the touch is a drag: where nothing scrolls, it takes no
// drags, so a day lights at the touch.
class _ScrollWhenShort extends StatefulWidget {
  const _ScrollWhenShort({required this.child});

  final Widget child;

  @override
  State<_ScrollWhenShort> createState() => _ScrollWhenShortState();
}

class _ScrollWhenShortState extends State<_ScrollWhenShort> {
  bool _scrolls = false;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          final scrolls = n.metrics.maxScrollExtent > n.metrics.minScrollExtent;
          if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
          return false;
        },
        child: ScrollConfiguration(
          behavior: _scrolls
              ? ScrollConfiguration.of(context)
              : ScrollConfiguration.of(context)
                    .copyWith(dragDevices: const <PointerDeviceKind>{}),
          child: SingleChildScrollView(primary: false, child: widget.child),
        ),
      );
}
