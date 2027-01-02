/// The calendar, the fields for dates and times, the wheels, the rating and the
/// colour picker.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'error_under.dart';

import 'button.dart';
import 'choices.dart' show LacquerSegment, LacquerSegmentedButton;
import 'fonts.dart';
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'spring_value.dart';
import 'states.dart';
import 'text_field.dart';
import 'parts/named_ranges.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A range of days, from [start] to [end], with both of them.
///
/// ```dart
/// LacquerDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
@immutable
class LacquerDateRange {
  /// The days from [start] to [end]. The time of day is left out.
  LacquerDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start)),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// How many days it has, both ends included.
  int get days => end.difference(start).inDays + 1;

  @override
  bool operator ==(Object other) =>
      other is LacquerDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'LacquerDateRange($start – $end)';
}

/// A time of day. `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`
/// writes it in the format of the app's language.
typedef LacquerTime = RawTimeOfDay;

// [n] (0 to 99) as two figures in the reader's digits.
String _twoDigits(RawWidgetsLocalizations words, int n) => n < 10
    ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
    : words.formatDecimal(n);

/// A calendar with the days of a month, to choose one day or a range. With [unit]
/// it is for whole weeks, months, quarters or years.
///
/// The arrow keys move between the days, Page Up and Page Down between the
/// months, and Enter or Space chooses a day.
///
/// ```dart
/// LacquerCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: setDay)
/// ```
class LacquerCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const LacquerCalendar({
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

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const LacquerCalendar.range({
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
  final LacquerDateRange? selectedRange;

  /// Called with the range once both its ends are chosen; null disables it.
  final ValueChanged<LacquerDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null means that all can. Of a month, a quarter
  /// or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are side by side. With months, quarters or years as [unit]
  /// they are pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [LacquerThemeData.calendarStyle].
  ///
  /// Doesn't use `backgroundColor`, `side` and `iconSize`. Also uses
  /// `iconColor` and `sideColor`.
  final LacquerStyle? style;

  final bool _range;

  @override
  State<LacquerCalendar> createState() => _LacquerCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<LacquerDateRange>('selectedRange', selectedRange),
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerCalendarState extends State<LacquerCalendar> {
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
  void didUpdateWidget(LacquerCalendar old) {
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
      widget.onRangeChanged?.call(
        LacquerDateRange(start: r.start, end: r.end!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    // The days' figures grow to twice their size and no further, as
    // Material's day grid caps them on a phone.
    final dayScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2);
    // A day is a finger's height at least.
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      dayScaler.scale(15) * 1.4 + 12,
    );
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final range = _controller.selectedRange;
    final finished =
        widget._range && range?.end != null && range!.start != range.end;
    Widget plaque(
      RawCalendarDayDetails day,
      Set<WidgetState> states, {
      double? height,
      Widget? days,
    }) => _DayPlaque(
      day: day,
      states: states,
      style: widget.style,
      height: height ?? dayHeight,
      textScaler: dayScaler,
      isFinished: finished,
      days: days,
    );
    const turnStyle = LacquerStyle(iconSize: WidgetStatePropertyAll(18));
    // On a phone it is as wide as the page.
    final window = MediaQuery.sizeOf(context).width;
    final width = window < 480
        ? window
        : widget.months * 400.0 + (widget.months - 1) * LacquerSpacing.large;
    final calendar = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: numbers,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) {
          final place = header.index;
          return Padding(
            padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _MonthName(header),
                  ),
                ),
                // Months side by side share a pair of arrows: back over the first,
                // on over the last.
                if (place == 0)
                  LacquerIconButton(
                    onPressed: header.previous,
                    semanticLabel: header.previousLabel,
                    style: turnStyle,
                    icon: lacquerGlyph(context, RawGlyph.chevronStart),
                  ),
                if (widget.months == 1)
                  const SizedBox(width: LacquerSpacing.tight),
                // A middle one keeps the room of one, so that the weeks stand level.
                if (place > 0 || widget.months == 1)
                  Visibility(
                    visible: place == widget.months - 1,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: LacquerIconButton(
                      onPressed: header.next,
                      semanticLabel: header.nextLabel,
                      style: turnStyle,
                      icon: lacquerGlyph(context, RawGlyph.chevronEnd),
                    ),
                  ),
              ],
            ),
          );
        },
        weekdayBuilder: (context, weekday, label) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.secondary.copyWith(color: c.textMuted),
            ),
          ),
        ),
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: LacquerSpacing.large),
              Expanded(child: m),
            ],
          ],
        ),
        weekNumberBuilder: (context, number, label) => Center(
          heightFactor: 1,
          child: Text(
            label,
            maxLines: 1,
            textScaler: dayScaler,
            style: theme.textTheme.secondary.copyWith(
              color: c.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        weekBuilder: (context, week, states, days) =>
            plaque(week, states, days: days),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.day => plaque(day, states),
          RawCalendarUnit.week => SizedBox(
            height: dayHeight,
            child: _DayFigure(
              day: day,
              states: states,
              style: widget.style,
              textScaler: dayScaler,
            ),
          ),
          // Where the page is as high as that of the days, it keeps its own
          // height.
          _ => Center(
            heightFactor: 1,
            child: plaque(day, states, height: dayHeight + 4),
          ),
        },
      ),
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : LacquerNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            // The months give way to the list, a little.
            width:
                widget.months * 312.0 +
                (widget.months - 1) * LacquerSpacing.large,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

// The name over the days. A press shows the months of the year, and another the
// years.
class _MonthName extends StatelessWidget {
  const _MonthName(this.header);

  final RawCalendarHeaderDetails header;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final name = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LacquerSpacing.small,
        vertical: LacquerSpacing.tight,
      ),
      child: lacquerCaps(
        Text(
          header.label,
          style: theme.textTheme.label.copyWith(color: c.text),
        ),
      ),
    );
    final zoomOut = header.zoomOut;
    if (zoomOut == null) return name;
    return RawButton(
      onPressed: zoomOut,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) => CustomPaint(
          painter: LacquerPlatePainter(
            lacquerPlaque(
              theme,
              v,
              shape: lacquerShape(theme, RawCorner.extraSmall),
              foregroundColor: c.text,
              chosen: 0,
            ),
            Directionality.of(context),
          ),
          child: name,
        ),
      ),
    );
  }
}

// A day, a week, a month, a quarter or a year. A chosen one stands on a lacquer
// plaque; a range runs behind the others between two brass lines.
class _DayPlaque extends StatelessWidget {
  const _DayPlaque({
    required this.day,
    required this.states,
    required this.style,
    required this.height,
    required this.textScaler,
    required this.isFinished,
    required this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final LacquerStyle? style;

  // The height of its row.
  final double height;
  final TextScaler textScaler;

  // Whether a range of several days is chosen.
  final bool isFinished;

  // The days of a week.
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final isEnd = day.isChosen;
    final isWithin = (day.inRange || day.inPreview) && !isEnd;
    // A month whose range goes on in the next row has no piece of it.
    final isLast = day.unit != RawCalendarUnit.day && day.isRowEnd;
    final isFirst = day.unit != RawCalendarUnit.day && day.isRowStart;
    final bandFrom =
        days == null &&
        !isLast &&
        day.isRangeStart &&
        (isFinished || (day.inPreview && !day.isPreviewEnd));
    final bandTo =
        days == null &&
        !isFirst &&
        ((day.isRangeEnd && isFinished) ||
            (day.isPreviewEnd && !day.isRangeStart));
    // Between the ends of a range it has no plaque, though a week there counts as
    // selected.
    final shown = {
      ...states.difference(const {WidgetState.selected}),
      if (isEnd) WidgetState.selected,
    };
    final look = RawStyleOf([style, theme.calendarStyle], shown);
    final cell = lacquerSizeOf(look, Size(double.infinity, height));
    return lacquerTarget(
      look,
      SizedBox(
        width: cell.width.isFinite ? cell.width : null,
        height: cell.height,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // A range runs behind its days between two brass lines. The days'
            // pieces meet on whole pixels, so there is no seam.
            if (isWithin || bandFrom || bandTo)
              PositionedDirectional(
                top: 4,
                bottom: 4,
                start: bandFrom ? 20 : 0,
                end: bandTo ? 20 : 0,
                child: RawCalendarBand(
                  child: CustomPaint(
                    painter: _BandPainter(
                      fill: c.text.withValues(alpha: 0.06),
                      line: look.sideColor ?? c.metal.withValues(alpha: 0.6),
                      stroke: theme.stroke,
                    ),
                  ),
                ),
              ),
            LacquerStateSprings(
              states: shown,
              builder: (context, v, child) => Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(2),
                child: CustomPaint(
                  painter: LacquerPlatePainter(
                    lacquerPlaque(
                      theme,
                      v,
                      shape: lacquerShape(
                        theme,
                        RawCorner.extraSmall,
                        corners: look.corners,
                        shape: look.shape,
                        borderRadius: look.borderRadius,
                      ),
                      foregroundColor: _inkOf(c, look, day, v.select),
                      side: !day.enabled
                          ? lacquerStateSide(
                              look.at({...look.states, WidgetState.disabled}),
                              theme,
                            )
                          : null,
                      chosen: v.select,
                    ),
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
            days ??
                _DayFigure(
                  day: day,
                  states: states,
                  style: style,
                  textScaler: textScaler,
                ),
          ],
        ),
      ),
    );
  }
}

// The colour of the figures of [day], [chosen] of the way to a plaque's.
Color _inkOf(
  LacquerColors c,
  RawStyleOf look,
  RawCalendarDayDetails day,
  double chosen,
) =>
    look.foregroundColor ??
    lacquerInkOnPlaque(
      c,
      !day.enabled
          ? c.textDisabled
          // A neighbouring month's day: a quiet ink of its own.
          : !day.inMonth
          ? c.textOutsideMonth
          : day.isToday
          ? c.accent
          : c.text,
      chosen,
    );

// The number or the name of a day, a month, a quarter or a year. Today has a
// lozenge under it.
class _DayFigure extends StatelessWidget {
  const _DayFigure({
    required this.day,
    required this.states,
    required this.style,
    required this.textScaler,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final LacquerStyle? style;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final isEnd = day.isChosen;
    final shown = {
      ...states.difference(const {WidgetState.selected}),
      if (isEnd) WidgetState.selected,
    };
    final look = RawStyleOf([style, theme.calendarStyle], shown);
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(2),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LacquerSpacing.tight,
                ),
                child: LacquerStateSprings(
                  states: shown,
                  builder: (context, v, _) => Text(
                    // The reader's digits, as the month is named.
                    day.label,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: textScaler,
                    style: theme.textTheme.body
                        .copyWith(
                          color: _inkOf(c, look, day, v.select),
                          fontWeight: isEnd || day.isToday
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(look.textStyle),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (day.isToday && !isEnd)
          Align(
            alignment: const Alignment(0, 0.82),
            child: CustomPaint(
              size: const Size(5, 5),
              painter: _LozengePainter(look.iconColor ?? c.accent),
            ),
          ),
      ],
    );
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.fill,
    required this.line,
    required this.stroke,
  });

  final Color fill;
  final Color line;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = line
      ..isAntiAlias = false;
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..color = fill
          ..isAntiAlias = false,
      )
      ..drawRect(Rect.fromLTWH(0, 0, size.width, stroke), paint)
      ..drawRect(
        Rect.fromLTWH(0, size.height - stroke, size.width, stroke),
        paint,
      );
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.fill != fill || old.line != line || old.stroke != stroke;
}

class _LozengePainter extends CustomPainter {
  const _LozengePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_LozengePainter old) => old.color != color;
}

// The well a picker field shows its value in, a glyph at its end; pressed
// (or Space or Enter on it) it opens the picker.
class _PickerWell extends StatelessWidget {
  const _PickerWell({
    required this.anchor,
    required this.text,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.style,
    this.spoken,
  });

  final RawOverlayAnchor anchor;
  final String? text;
  final String? spoken;
  final String? hint;
  final RawGlyph icon;
  final bool enabled;
  final bool error;
  final String? semanticLabel;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.selectStyle], const {});
    // A well's height: a control's, taller as its words grow, or the style's
    // size.
    final box = lacquerConstraints(
      look,
      minHeight: lacquerGrownHeight(context, theme.metrics.controlHeight),
    );
    final height = box.minHeight;
    return RawButton(
      onPressed: enabled ? anchor.toggle : null,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text,
      expanded: anchor.isOpen,
      excludeSemantics: true,
      builder: (context, states, _) {
        final open = anchor.isOpen;
        final focus = states.contains(WidgetState.focused) || open;
        // Held, it shows the brass wash a pointer brings, as a button does
        // on a touch screen.
        final hover =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return RawTapTargetPadding(
          child: LacquerSpringValue(
            value: focus ? 1 : 0,
            spring: LacquerMotion.of(context).focusSpring,
            spatial: false,
            builder: (context, f, _) => LacquerSpringValue(
              value: hover && !focus ? 1 : 0,
              spring: LacquerMotion.of(context).hoverSpring,
              spatial: false,
              builder: (context, h, _) => lacquerSized(
                look,
                LacquerWell(
                  focus: f,
                  hover: h,
                  error: error,
                  enabled: enabled,
                  fill: look.backgroundColor,
                  corners: look.corners,
                  shape: look.shape,
                  borderRadius: look.borderRadius,
                  side: lacquerStateSide(
                    look.at({
                      ...states,
                      if (!enabled) WidgetState.disabled,
                      if (error) WidgetState.error,
                    }),
                    theme,
                  ),
                  minHeight: height,
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start: 14 + theme.density.paddingDelta / 2,
                          end: 12,
                          top: 6,
                          bottom: 6,
                        ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RawCapCenter(
                            capHeightFactor: lacquerCapHeightFactor,
                            child: Text(
                              text ?? hint ?? '',
                              // A long date at a large text size takes a
                              // second line rather than losing its month.
                              maxLines:
                                  MediaQuery.textScalerOf(context).scale(10) >=
                                      15
                                  ? 2
                                  : 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.body
                                  .copyWith(
                                    color: !enabled
                                        ? c.textDisabled
                                        : text == null
                                        ? c.textMuted
                                        : look.foregroundColor ?? c.text,
                                  )
                                  .merge(look.textStyle),
                            ),
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.small),
                        lacquerGlyph(
                          context,
                          icon,
                          size: look.iconSize ?? 18,
                          color: !enabled
                              ? c.textDisabled
                              : open
                              ? c.accent
                              : c.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

// The panel a calendar opens in: the menu's lacquer.
Widget _calendarPanel(RawPopoverInfo info, Widget calendar) =>
    LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _widest(info)),
        child: LacquerMenuPanel(
          maxHeight: info.maxSize.height,
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.all(LacquerSpacing.small),
            child: calendar,
          ),
        ),
      ),
    );

// The calendar wants its whole month before it picks a side: low on a
// phone it opens above the field rather than below in a sliver.
const RawPopoverPlacement _calendarPlacement = RawPopoverPlacement(
  gap: LacquerSpacing.tight + 2,
  margin: LacquerSpacing.small,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// A date field that opens a calendar below it. With [unit] it is for a whole
/// week, month, quarter or year, and [value] is its first day.
///
/// It writes the day as
/// `RawWidgetsLocalizations.of(context).formatMediumDate(day)` does; use that
/// for the dates in the rest of your app too.
///
/// ```dart
/// LacquerDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), onChanged: setDay)
/// ```
class LacquerDatePicker extends StatelessWidget {
  /// A date field with [value].
  const LacquerDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.style,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the chosen day; null disables it.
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

  /// The error text under it.
  final String? errorText;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen; null means that all can. Of a month, a quarter
  /// or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Its style, over [LacquerThemeData.selectStyle]. It isn't for the calendar.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: labelText,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) => _PickerWell(
          anchor: anchor,
          // The day as the app's locale writes it, said in full.
          text: value == null
              ? null
              : RawPeriodWords.of(context).dateLabel(
                  value!,
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          spoken: value == null || unit != RawCalendarUnit.day
              ? null
              : words.formatFullDate(value!),
          hint: hintText,
          icon: RawGlyph.calendar,
          enabled: enabled,
          error: errorText != null || RawInputDecorator.isErrorOf(context),
          // The field names it by its label; with none, its hint names it.
          semanticLabel: labelText == null ? hintText : null,
          style: style,
        ),
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          LacquerCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: value,
            unit: unit,
            currentDate: currentDate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            selectableDayPredicate: selectableDayPredicate,
            autofocus: true,
            onDateChanged: (day) {
              info.close();
              onChanged?.call(day);
            },
          ),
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
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

// A range in a field, in the language's own order: each end as a day and a
// month, so a week fits a phone's well. A year that is not this one is written
// as the date field writes it, once if both ends share it.
String _rangeWords(
  RawWidgetsLocalizations words,
  LacquerDateRange range,
  DateTime today,
) {
  final start = range.start;
  final end = range.end;
  final shared = start.year == end.year;
  final first = shared
      ? words.formatShortMonthDay(start)
      : words.formatMediumDate(start);
  final last = shared && end.year == today.year
      ? words.formatShortMonthDay(end)
      : words.formatMediumDate(end);
  return '$first – $last';
}

/// A field for a range of days, which opens a calendar.
///
/// The calendar closes when both ends are chosen. It shows two months in a wide
/// window. With [unit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// LacquerDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: setAway)
/// ```
class LacquerDateRangePicker extends StatelessWidget {
  /// A field with [value].
  const LacquerDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
  });

  /// The chosen range; null shows [hintText].
  final LacquerDateRange? value;

  /// Called with the range once both its ends are chosen; null disables it.
  final ValueChanged<LacquerDateRange>? onChanged;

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

  /// The error text under it.
  final String? errorText;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// Its style, over [LacquerThemeData.selectStyle]. It isn't for the calendar.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wide =
        MediaQuery.widthOf(context) >=
        760 + (namedRanges.isEmpty ? 0 : LacquerNamedRanges.room);
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: labelText,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) => _PickerWell(
          anchor: anchor,
          text: value == null
              ? null
              : unit != RawCalendarUnit.day
              ? RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(value!.start, value!.end),
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                )
              : _rangeWords(words, value!, currentDate ?? DateTime.now()),
          spoken: value == null || unit != RawCalendarUnit.day
              ? null
              : '${words.formatFullDate(value!.start)} – '
                    '${words.formatFullDate(value!.end)}',
          hint: hintText,
          icon: LacquerGlyph.dateRange,
          enabled: enabled,
          error: errorText != null || RawInputDecorator.isErrorOf(context),
          semanticLabel: labelText == null ? hintText : null,
          style: style,
        ),
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          LacquerCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: value,
            unit: unit,
            currentDate: currentDate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            months: wide ? 2 : 1,
            namedRanges: namedRanges,
            autofocus: true,
            onRangeChanged: (range) {
              info.close();
              onChanged?.call(range);
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerDateRange>('value', value))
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
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

/// A text field for a time. The up and down arrow keys change the number that
/// has the focus.
///
/// ```dart
/// LacquerTimeField(labelText: 'Remind me at', value: const LacquerTime(hour: 21, minute: 30), onChanged: setTime)
/// ```
class LacquerTimeField extends StatelessWidget {
  /// A field with [value].
  const LacquerTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.showSeconds = false,
    this.autofocus = false,
    this.style,
  });

  /// The time; null while it isn't complete.
  final LacquerTime? value;

  /// Called with the time when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<LacquerTime?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it has seconds too.
  final bool showSeconds;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    final enabled = onChanged != null;
    final well = _segmentWell(
      context,
      style: style,
      enabled: enabled,
      error: errorText != null,
      trailing: (size) => Padding(
        padding: const EdgeInsetsDirectional.only(end: LacquerSpacing.small),
        child: lacquerGlyph(
          context,
          RawGlyph.clock,
          size: size,
          color: enabled ? c.textMuted : c.textDisabled,
        ),
      ),
    );
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        autofocus: autofocus,
        semanticLabel: labelText,
        frameBuilder: well.frame,
        literalBuilder: well.literal,
        segmentBuilder: well.segment,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerTime>('value', value));
  }
}

/// A field for a date and a time, with a button that opens a calendar.
///
/// In the calendar, OK sets both; Cancel and Escape change nothing.
///
/// ```dart
/// LacquerDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class LacquerDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const LacquerDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  });

  /// The date and time; null while a part of it is missing.
  final DateTime? value;

  /// Called with the new date and time, or with null when a part of it is
  /// cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time the calendar offers while [value] is null; null leaves it empty.
  final RawTimeOfDay? initialTime;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null means that all can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final name = labelText ?? semanticLabel;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: name,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) {
          final well = _segmentWell(
            context,
            style: style,
            enabled: enabled,
            error: errorText != null,
            trailing: (size) => RawOpener(
              isOpen: anchor.isOpen,
              child: LacquerIconButton(
                onPressed: enabled ? anchor.toggle : null,
                semanticLabel: words.datePickerHelpText,
                selected: anchor.isOpen,
                style: LacquerStyle(iconSize: WidgetStatePropertyAll(size)),
                icon: lacquerGlyph(context, RawGlyph.calendar),
              ),
            ),
          );
          return RawDateTimeField(
            value: value,
            onChanged: onChanged,
            firstDate: firstDate,
            lastDate: lastDate,
            semanticLabel: name,
            autofocus: autofocus,
            frameBuilder: well.frame,
            literalBuilder: well.literal,
            segmentBuilder: well.segment,
            // The time's line under the day's, where both do not fit.
            runSpacing: LacquerSpacing.tight,
            separatorBuilder: (context) =>
                const SizedBox(width: LacquerSpacing.small),
          );
        },
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: RawDateTimePicker(
              initialValue: value,
              initialTime: initialTime,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: currentDate,
              selectable: selectableDayPredicate,
              onCancel: info.close,
              onCommit: (when) {
                info.close();
                onChanged?.call(when);
              },
              builder: (context, picker) {
                final time = _segmentWell(
                  context,
                  style: style,
                  enabled: true,
                  error: false,
                  trailing: (size) => Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: LacquerSpacing.small,
                    ),
                    child: lacquerGlyph(
                      context,
                      RawGlyph.clock,
                      size: size,
                      color: LacquerTheme.of(context).colors.textMuted,
                    ),
                  ),
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LacquerCalendar(
                      firstDate: firstDate,
                      lastDate: lastDate,
                      selectedDate: picker.calendar.selectedDate,
                      currentDate: currentDate,
                      selectableDayPredicate: selectableDayPredicate,
                      autofocus: true,
                      onDateChanged: picker.calendar.select,
                    ),
                    const SizedBox(height: LacquerSpacing.small),
                    RawTimeField(
                      value: picker.time,
                      onChanged: picker.onTimeChanged,
                      onEditingComplete: picker.commit,
                      semanticLabel: words.timePickerInputHelpText,
                      frameBuilder: time.frame,
                      literalBuilder: time.literal,
                      segmentBuilder: time.segment,
                    ),
                    const SizedBox(height: LacquerSpacing.medium),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: LacquerSpacing.small,
                      runSpacing: LacquerSpacing.small,
                      children: [
                        LacquerButton(
                          onPressed: picker.cancel,
                          child: Text(words.cancelButtonLabel),
                        ),
                        LacquerButton.primary(
                          onPressed: picker.commit,
                          child: Text(words.okButtonLabel),
                        ),
                      ],
                    ),
                  ],
                );
              },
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
      ..add(DiagnosticsProperty<DateTime>('value', value))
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// The well a time is typed in, or a day and a time: each segment on a
// lacquer plaque, [trailing] at its end (the clock's glyph; the calendar's
// button). It grows as the figures' line grows at a large text size.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentWell(
  BuildContext context, {
  required LacquerStyle? style,
  required bool enabled,
  required bool error,
  required Widget Function(double iconSize) trailing,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  // The field's height: a control's, taller as its words grow, or the style's
  // size.
  final height = lacquerConstraints(
    RawStyleOf([style, theme.textFieldStyle], const {}),
    minHeight: lacquerGrownHeight(context, theme.metrics.controlHeight),
  ).minHeight;
  final plaque = height - 12;
  return (
    frame: (context, states, segments) {
      final layered = RawStyleOf([style, theme.textFieldStyle], states);
      final focused = states.contains(WidgetState.focused);
      final hovered = states.contains(WidgetState.hovered);
      // Its own error, a day out of range, or the error of a field
      // round it.
      final wrong =
          error ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      return LacquerSpringValue(
        value: focused && enabled ? 1 : 0,
        spring: LacquerMotion.of(context).focusSpring,
        spatial: false,
        builder: (context, f, _) => LacquerSpringValue(
          value: hovered && enabled && !focused ? 1 : 0,
          spring: LacquerMotion.of(context).hoverSpring,
          spatial: false,
          builder: (context, h, _) => lacquerTarget(
            layered,
            lacquerSized(
              layered,
              LacquerWell(
                focus: f,
                hover: h,
                error: wrong,
                enabled: enabled,
                fill: layered.backgroundColor,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
                side: lacquerStateSide(
                  layered.at({...states, if (wrong) WidgetState.error}),
                  theme,
                ),
                minHeight: height,
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      // With the plaque's own room the first figure stands
                      // where a text field's words do.
                      EdgeInsetsDirectional.only(
                        start:
                            14 +
                            theme.density.paddingDelta / 2 -
                            LacquerSpacing.tight,
                        end: LacquerSpacing.tight,
                      ).resolve(Directionality.of(context)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: segments,
                        ),
                      ),
                      const SizedBox(width: LacquerSpacing.small),
                      trailing(layered.iconSize ?? 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: theme.textTheme.body.copyWith(color: c.textMuted)),
    segment: (context, segment) {
      final focused = segment.states.contains(WidgetState.focused);
      return MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: SizedBox(
          height: height,
          child: Center(
            widthFactor: 1,
            child: SizedBox(
              height: plaque,
              child: LacquerSpringValue(
                value: focused ? 1 : 0,
                spring: LacquerMotion.of(context).toggleSpring,
                spatial: false,
                builder: (context, t, child) {
                  final ink = !enabled
                      ? c.textDisabled
                      : lacquerInkOnPlaque(
                          c,
                          segment.isPlaceholder ? c.textMuted : c.text,
                          t,
                        );
                  return CustomPaint(
                    painter: LacquerPlatePainter(
                      lacquerPlaque(
                        theme,
                        const LacquerStateValues(
                          hover: 0,
                          press: 0,
                          focus: 0,
                          select: 0,
                        ),
                        shape: lacquerShape(theme, RawCorner.extraSmall),
                        foregroundColor: ink,
                        chosen: t,
                      ),
                      Directionality.of(context),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: LacquerSpacing.tight,
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          segment.text,
                          style: theme.textTheme.body
                              .copyWith(
                                color: ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              )
                              .merge(
                                RawStyleOf([
                                  style,
                                  theme.textFieldStyle,
                                ], segment.states).textStyle,
                              ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

// A wheel's row height: 40, taller at a large text size, so a row's
// figures keep clear of the next row's.
double _rowHeight(BuildContext context) =>
    math.max(40, MediaQuery.textScalerOf(context).scale(18) * 1.25 + 12);

// Lacquer's drums on ui_core's wheel picker: each column turns in a sunk
// well, its chosen row standing on a lacquer plaque across the middle (one
// plaque under every column of a [shared] wheel, read as one row).
Widget _drums(
  BuildContext context, {
  required List<RawPickerColumn> columns,
  required List<int> selection,
  required ValueChanged<List<int>>? onChanged,
  required int rows,
  required double width,
  required bool shared,
  String? semanticLabel,
  Widget Function(BuildContext context, List<Widget> columns)? layout,
  LacquerStyle? style,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  final row = _rowHeight(context);
  final enabled = onChanged != null;
  return RawPicker(
    columns: (_) => columns,
    selection: selection,
    onChanged: onChanged,
    itemExtent: row,
    visibleItemCount: rows,
    diameterRatio: 2.2,
    perspective: 0.004,
    squeeze: 1,
    semanticLabel: semanticLabel,
    layoutBuilder: layout,
    itemBuilder: (context, item) {
      final look = RawStyleOf(
        [style],
        {
          if (!enabled || !item.enabled) WidgetState.disabled,
          if (item.selected) WidgetState.selected,
        },
      );
      return Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: theme.textTheme.title
              .copyWith(
                color:
                    look.foregroundColor ??
                    (!enabled || !item.enabled
                        ? c.textDisabled
                        : item.selected
                        ? c.onLacquer
                        : c.textMuted),
                fontFeatures: const [FontFeature.tabularFigures()],
              )
              .merge(look.textStyle),
        ),
      );
    },
    columnBuilder: (context, column, wheel) => SizedBox(
      width: width,
      height: row * rows,
      child: Stack(
        children: [
          // The plaque the chosen row stands on: under a shared wheel's
          // columns it is drawn once, round them all; here only the keys'
          // two brass lines.
          Center(
            child: SizedBox(
              width: double.infinity,
              height: row,
              child: LacquerStateSprings(
                states: column.states,
                builder: (context, v, _) => CustomPaint(
                  painter: LacquerPlatePainter(
                    lacquerPlaque(
                      theme,
                      v,
                      shape: lacquerShape(theme, RawCorner.extraSmall),
                      foregroundColor: c.onLacquer,
                      chosen: shared || !enabled ? 0 : 1,
                    ),
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
          wheel,
        ],
      ),
    ),
  );
}

// The sunk well the drums turn in, its brass hairline rim.
Widget _drumWell(
  BuildContext context,
  LacquerThemeData theme,
  Widget child,
  LacquerStyle? style, {
  bool enabled = true,
}) {
  final c = theme.colors;
  // In a field in error (its own errorText puts it in one) the well's border
  // takes the danger lacquer, as a field's border does.
  final wrong = enabled && RawInputDecorator.isErrorOf(context);
  final look = RawStyleOf([style], {if (wrong) WidgetState.error});
  final shape = lacquerShape(
    theme,
    RawCorner.small,
    side: BorderSide(
      color: wrong ? c.danger : c.lineStrong,
      width: theme.stroke,
    ),
    styleSide: look.side,
    corners: look.corners,
    shape: look.shape,
    borderRadius: look.borderRadius,
  );
  return lacquerSized(
    look,
    DecoratedBox(
      decoration: ShapeDecoration(
        color: look.backgroundColor ?? c.sunk,
        shape: shape,
      ),
      child: Builder(
        builder: (context) => Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(LacquerSpacing.tight),
          child: ClipRect(
            // The drums keep their width; in a box narrower than that they draw
            // smaller, whole, rather than run past the well's edge.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A wheel of [items], turned by dragging or with the arrow keys.
///
/// ```dart
/// LacquerWheelPicker<int>(items: const [10, 20, 30, 45, 60], value: 30, labelOf: (n) => '$n min', onChanged: setMinutes, semanticLabel: 'Reading time')
/// ```
class LacquerWheelPicker<T> extends StatelessWidget {
  /// A wheel of [items] at [value].
  const LacquerWheelPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelOf,
    this.semanticLabel,
    this.visibleRows = 5,
    this.width = 160,
    this.style,
  }) : assert(visibleRows > 0);

  /// What it offers.
  final List<T> items;

  /// The chosen one.
  final T value;

  /// Called with the new item; null disables it.
  final ValueChanged<T>? onChanged;

  /// The text of an item.
  final String Function(T item) labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows are shown.
  final int visibleRows;

  /// The width.
  final double width;

  /// Its style. The theme has none for it.
  ///
  /// `foregroundColor` and `textStyle` are for the rows, by their state.
  /// Doesn't use `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final at = math.max(0, items.indexOf(value));
    return _drumWell(
      context,
      theme,
      _drums(
        context,
        style: style,
        columns: [
          RawPickerColumn(
            itemCount: items.length,
            itemLabel: (i) => labelOf(items[i]),
            semanticLabel: semanticLabel,
          ),
        ],
        selection: [at],
        rows: visibleRows,
        width: width,
        shared: false,
        layout: (context, columns) => columns.single,
        onChanged: onChanged == null
            ? null
            : (picked) => onChanged!(items[picked.single]),
      ),
      style,
      enabled: onChanged != null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A time picker made of wheels: the hour, the minute and, on a 12-hour clock,
/// AM or PM.
///
/// ```dart
/// LacquerTimePicker(value: const LacquerTime(hour: 21, minute: 30), onChanged: setTime)
/// ```
class LacquerTimePicker extends StatelessWidget {
  /// A time picker at [value].
  const LacquerTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.semanticLabel,
    this.style,
    this.errorText,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The chosen time.
  final LacquerTime value;

  /// Called with the chosen time; null disables the field.
  final ValueChanged<LacquerTime>? onChanged;

  /// The step between minutes.
  final int minuteInterval;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style. The theme has none for it.
  ///
  /// `foregroundColor` and `textStyle` are for the rows, by their state.
  /// Doesn't use `iconSize`.
  final LacquerStyle? style;

  /// The error text under it; null when there is no error. In a [LacquerField],
  /// set the error of the field instead.
  final String? errorText;

  @override
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: errorText,
    errorBuilder: lacquerErrorLine,
    enabled: onChanged != null,
    mergeSemantics: false,
    crossAxisAlignment: CrossAxisAlignment.start,
    // In a context of its own, in which it finds the error.
    child: Builder(builder: _picker),
  );

  Widget _picker(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final h24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    final minuteAt = math.max(0, minutes.indexWhere((m) => m >= value.minute));
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final colonLook = RawStyleOf(
      [style],
      {if (enabled) WidgetState.selected else WidgetState.disabled},
    );
    final colon = Text(
      ':',
      style: theme.textTheme.title
          .copyWith(
            color:
                colonLook.foregroundColor ??
                (enabled ? c.onLacquer : c.textDisabled),
          )
          .merge(colonLook.textStyle),
    );
    final columns = [
      if (h24)
        RawPickerColumn(
          itemCount: 24,
          itemLabel: (h) => _twoDigits(words, h),
          semanticLabel: words.timePickerHourLabel,
        )
      else
        RawPickerColumn(
          itemCount: 12,
          itemLabel: (i) => words.formatDecimal(i + 1),
          semanticLabel: words.timePickerHourLabel,
        ),
      RawPickerColumn(
        itemCount: minutes.length,
        itemLabel: (i) => _twoDigits(words, minutes[i]),
        semanticLabel: words.timePickerMinuteLabel,
      ),
      if (!h24)
        RawPickerColumn(
          itemCount: 2,
          itemLabel: (i) => i == 0
              ? words.anteMeridiemAbbreviation
              : words.postMeridiemAbbreviation,
          semanticLabel: words.timeFieldDayPeriodLabel,
        ),
    ];
    final selection = [
      if (h24) value.hour else value.hourOfPeriod - 1,
      minuteAt,
      if (!h24) value.isPm ? 1 : 0,
    ];
    LacquerTime timeOf(List<int> picked) {
      final minute = minutes[picked[1]];
      if (h24) return LacquerTime(hour: picked[0], minute: minute);
      final hour = (picked[0] + 1) % 12 + (picked[2] == 1 ? 12 : 0);
      return LacquerTime(hour: hour, minute: minute);
    }

    final change = onChanged;
    final row = _rowHeight(context);
    return _drumWell(
      context,
      theme,
      Directionality(
        // A clock reads hour then minute in every language.
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            // One plaque under the hour, the minute and the half of the
            // day: the time is read as one row.
            if (enabled)
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: row,
                    child: CustomPaint(
                      painter: LacquerPlatePainter(
                        lacquerPlaque(
                          theme,
                          const LacquerStateValues(
                            hover: 0,
                            press: 0,
                            focus: 0,
                            select: 1,
                          ),
                          shape: lacquerShape(theme, RawCorner.extraSmall),
                          foregroundColor: c.onLacquer,
                          chosen: 1,
                        ),
                        TextDirection.ltr,
                      ),
                    ),
                  ),
                ),
              ),
            _drums(
              context,
              columns: columns,
              selection: selection,
              rows: 5,
              width: 72,
              shared: true,
              semanticLabel: semanticLabel,
              style: style,
              layout: (context, drums) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [drums[0], colon, ...drums.skip(1)],
              ),
              onChanged: change == null
                  ? null
                  : (picked) => change(timeOf(picked)),
            ),
          ],
        ),
      ),
      style,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerTime>('value', value))
      ..add(IntProperty('minuteInterval', minuteInterval))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// LacquerTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class LacquerTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const LacquerTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.minuteInterval = 1,
    this.alwaysUse24HourFormat,
    this.style,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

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

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// The step between minutes on the wheels.
  final int minuteInterval;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    final name = labelText ?? semanticLabel;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: error,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: name,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) {
          final well = _segmentWell(
            context,
            style: style,
            enabled: enabled,
            error: error != null,
            trailing: (size) => RawOpener(
              isOpen: anchor.isOpen,
              child: LacquerIconButton(
                onPressed: enabled ? anchor.toggle : null,
                semanticLabel: words.timePickerDialHelpText,
                selected: anchor.isOpen,
                style: LacquerStyle(iconSize: WidgetStatePropertyAll(size)),
                icon: lacquerGlyph(context, RawGlyph.clock),
              ),
            ),
          );
          return RawTimeRangeField(
            value: range,
            onChanged: change,
            alwaysUse24HourFormat: h24,
            semanticLabel: name,
            frameBuilder: (context, states, times) => well.frame(
              context,
              states,
              // On one line, or under one another where that is too long.
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: LacquerSpacing.small,
                children: [
                  times,
                  if (range != null && !isWrong)
                    // A screen reader hears it with the range.
                    ExcludeSemantics(
                      child: Padding(
                        // Where the figures begin, and clear of the well's foot
                        // on a line of its own.
                        padding: const EdgeInsetsDirectional.only(
                          start: LacquerSpacing.tight,
                          top: LacquerSpacing.tight,
                          bottom: LacquerSpacing.small,
                        ),
                        child: Text(
                          [
                            periods.durationLabel(range.duration),
                            if (range.endsNextDay) periods.nextDayLabel,
                          ].join(' · '),
                          style: theme.textTheme.secondary.copyWith(
                            color: enabled ? c.textMuted : c.textDisabled,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            separatorBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: LacquerSpacing.tight,
              ),
              child: well.literal(context, '–'),
            ),
            literalBuilder: well.literal,
            segmentBuilder: well.segment,
          );
        },
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: _TimeRangeDrums(
              value: range,
              h24: h24,
              minuteInterval: minuteInterval,
              onCancel: info.close,
              onCommit: (next) {
                info.close();
                change?.call(next);
              },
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
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('minuteInterval', minuteInterval, defaultValue: 1))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// What a time range picker opens: one set of wheels for the start and the end.
// They change a draft until OK.
class _TimeRangeDrums extends StatefulWidget {
  const _TimeRangeDrums({
    required this.value,
    required this.h24,
    required this.minuteInterval,
    required this.onCancel,
    required this.onCommit,
  });

  final RawTimeRange? value;
  final bool h24;
  final int minuteInterval;
  final VoidCallback onCancel;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimeRangeDrums> createState() => _TimeRangeDrumsState();
}

class _TimeRangeDrumsState extends State<_TimeRangeDrums> {
  late RawTimeRange _draft;
  bool _isEnd = false;

  @override
  void initState() {
    super.initState();
    // Without a range the hour that comes.
    final next = DateTime.now().hour + 1;
    _draft =
        widget.value ??
        RawTimeRange(
          LacquerTime(hour: next % 24, minute: 0),
          LacquerTime(hour: (next + 1) % 24, minute: 0),
        );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    String named(String name, LacquerTime time) =>
        '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: widget.h24)}';
    final commit = _draft.isEmpty ? null : () => widget.onCommit(_draft);
    return CallbackShortcuts(
      bindings: {
        if (commit != null) ...{
          // Not as it repeats: Enter may still be down from opening the wheels.
          const SingleActivator(
            LogicalKeyboardKey.enter,
            includeRepeats: false,
          ): commit,
          const SingleActivator(
            LogicalKeyboardKey.numpadEnter,
            includeRepeats: false,
          ): commit,
        },
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.medium,
        children: [
          LacquerSegmentedButton(
            expand: true,
            segments: [
              LacquerSegment(
                value: false,
                label: Text(named(periods.startTimeLabel, _draft.start)),
              ),
              LacquerSegment(
                value: true,
                label: Text(named(periods.endTimeLabel, _draft.end)),
              ),
            ],
            value: _isEnd,
            onChanged: (isEnd) => setState(() => _isEnd = isEnd),
          ),
          Center(
            heightFactor: 1,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(alwaysUse24HourFormat: widget.h24),
              child: LacquerTimePicker(
                value: _isEnd ? _draft.end : _draft.start,
                minuteInterval: widget.minuteInterval,
                onChanged: (time) => setState(
                  () => _draft = _isEnd
                      ? RawTimeRange(_draft.start, time)
                      : RawTimeRange(time, _draft.end),
                ),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: LacquerSpacing.small,
            runSpacing: LacquerSpacing.small,
            children: [
              LacquerButton(
                onPressed: widget.onCancel,
                child: Text(words.cancelButtonLabel),
              ),
              LacquerButton.primary(
                onPressed: commit,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A rating with stars, to choose or only to show.
///
/// ```dart
/// LacquerRating(value: 4, onChanged: setRating, semanticLabel: 'Your rating')
/// ```
class LacquerRating extends StatefulWidget {
  /// A rating of [value].
  const LacquerRating({
    super.key,
    required this.value,
    this.onChanged,
    this.itemCount = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 24,
    this.semanticLabel,
    this.focusNode,
    this.style,
  }) : assert(itemCount > 0);

  /// The number of filled stars. A part of a star is shown too, such as for an
  /// average.
  final double value;

  /// Called with the new rating; null disables it. To only show a rating, set
  /// [readOnly].
  final ValueChanged<double>? onChanged;

  /// The number of stars.
  final int itemCount;

  /// Whether half stars can be chosen.
  final bool allowHalf;

  /// Whether it only shows [value].
  final bool readOnly;

  /// The size of a star.
  final double size;

  /// The name for a screen reader; "Rating" in the app's language when null.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  @override
  State<LacquerRating> createState() => _LacquerRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('itemCount', itemCount))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerRatingState extends State<LacquerRating> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null || widget.readOnly;
    final floor = RawTapTargets.of(context).touch.height;
    final slot = widget.readOnly
        ? widget.size + 4
        : math.max(widget.size, floor);
    // The star the keys are on: the last given, or the first.
    final current = math.max(0, widget.value.ceil() - 1);
    return RawRating(
      value: widget.value,
      onChanged: widget.onChanged,
      itemCount: widget.itemCount,
      allowHalf: widget.allowHalf,
      readOnly: widget.readOnly,
      focusNode: _focus,
      semanticLabel:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).ratingLabel,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final keys =
            item.states.contains(WidgetState.focused) &&
            !widget.readOnly &&
            item.index == current;
        final look = RawStyleOf(
          [widget.style],
          {...item.states, if (!enabled) WidgetState.disabled},
        );
        // The star's slot as the style sizes it; a star a finger rates keeps
        // the touch floor round it however small it draws.
        final box = lacquerSizeOf(look, Size.square(slot));
        return SizedBox.fromSize(
          size: widget.readOnly
              ? box
              : Size(math.max(box.width, floor), math.max(box.height, floor)),
          child: LacquerSpringValue(
            value: keys ? 1 : 0,
            spring: LacquerMotion.of(context).focusSpring,
            spatial: false,
            builder: (context, focus, _) => CustomPaint(
              painter: _StarPainter(
                fill: item.fill,
                colors: c,
                edge: look.sideColor,
                given: look.backgroundColor,
                preview: item.isPreview,
                enabled: enabled,
                stroke: theme.stroke,
                // The star keeps its share of the slot the style sizes.
                size: widget.size * box.shortestSide / slot,
                focus: focus,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.colors,
    required this.preview,
    required this.enabled,
    required this.stroke,
    required this.size,
    required this.focus,
    required this.rtl,
    this.edge,
    this.given,
  });

  final double fill;
  final LacquerColors colors;
  final Color? edge;
  final Color? given;
  final bool preview;
  final bool enabled;
  final double stroke;
  final double size;
  final double focus;
  final bool rtl;

  Path _star(Offset centre, double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * 0.45;
      final p = centre + Offset(d * math.cos(a), d * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size box) {
    final c = colors;
    final centre = box.center(Offset(0, size * 0.04));
    final star = _star(centre, size / 2);
    final line = edge ?? (enabled ? c.metal : c.textDisabled);
    canvas.drawPath(
      star,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.miter,
    );
    final f = fill.clamp(0.0, 1.0);
    if (f > 0) {
      final bounds = star.getBounds();
      final w = bounds.width * f;
      canvas
        ..save()
        ..clipRect(
          rtl
              ? Rect.fromLTRB(bounds.right - w, 0, bounds.right, box.height)
              : Rect.fromLTRB(bounds.left, 0, bounds.left + w, box.height),
        );
      if (given case final flat?) {
        canvas.drawPath(
          star,
          Paint()
            ..color = preview ? flat.withValues(alpha: flat.a * 0.6) : flat,
        );
      } else if (!enabled) {
        canvas.drawPath(star, Paint()..color = c.textDisabled);
      } else {
        lacquerPaintBrass(canvas, star, c, t: preview ? 0.6 : 1);
      }
      canvas.restore();
    }
    if (focus > 0) {
      lacquerPaintEndLines(
        canvas,
        Rect.fromCenter(center: centre, width: size + 10, height: size * 0.7),
        c.accent,
        focus,
        inset: 0,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.colors != colors ||
      old.edge != edge ||
      old.given != given ||
      old.preview != preview ||
      old.enabled != enabled ||
      old.focus != focus ||
      old.rtl != rtl;
}

/// A colour picker: an area for saturation and brightness, a slider for the
/// hue, and the colour with its hex code.
///
/// ```dart
/// LacquerColorPicker(value: const Color(0xFF7A1F2B), onChanged: setColor)
/// ```
class LacquerColorPicker extends StatefulWidget {
  /// A colour picker at [value].
  const LacquerColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour while it changes.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Its style. The theme has none for it.
  ///
  /// `sideColor` is for the handles. Doesn't use `backgroundColor`, `padding`
  /// and `iconSize`.
  final LacquerStyle? style;

  @override
  State<LacquerColorPicker> createState() => _LacquerColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerColorPickerState extends State<LacquerColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) widget.onChanged(_controller.color);
  }

  @override
  void didUpdateWidget(LacquerColorPicker old) {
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

  Widget _thumb(LacquerColors c, Set<WidgetState> states, Color fill) =>
      LacquerStateSprings(
        states: states,
        builder: (context, v, _) => Center(
          child: CustomPaint(
            size: const Size.square(26),
            painter: _SwatchThumbPainter(
              fill: fill,
              ring: RawStyleOf([widget.style], states).sideColor ?? c.metal,
              rim: c.ebony,
              v: v,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style], const {});
    final rim =
        look.side ?? BorderSide(color: c.lineStrong, width: theme.stroke);
    return lacquerSized(
      look,
      RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: 180,
        areaBuilder: (context, area) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: lacquerShape(
              theme,
              RawCorner.small,
              side: rim,
              corners: look.corners,
              shape: look.shape,
              borderRadius: look.borderRadius,
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: lacquerShape(
                theme,
                RawCorner.small,
                corners: look.corners,
                shape: look.shape,
                borderRadius: look.borderRadius,
              ),
              textDirection: Directionality.of(context),
            ),
            child: CustomPaint(
              painter: _AreaPainter(area.color.hue),
              size: Size.infinite,
            ),
          ),
        ),
        areaThumbBuilder: (context, area) =>
            _thumb(c, area.states, area.color.toColor().withValues(alpha: 1)),
        trackBuilder: (context, channel, color) => Center(
          child: SizedBox(
            height: 12,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: lacquerShape(
                  theme,
                  RawCorner.extraSmall,
                  side: rim,
                  corners: look.corners,
                  shape: look.shape,
                  borderRadius: look.borderRadius,
                ),
              ),
              child: CustomPaint(
                painter: _TrackPainter(channel, color),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        thumbBuilder: (context, states) =>
            _thumb(c, states, _controller.color.withValues(alpha: 1)),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed) ...[
              if (i > 0) const SizedBox(height: LacquerSpacing.medium),
              part,
            ],
            const SizedBox(height: LacquerSpacing.medium),
            ValueListenableBuilder<HSVColor>(
              valueListenable: _controller,
              builder: (context, hsv, _) => Row(
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: hsv.toColor(),
                        shape: lacquerShape(
                          theme,
                          RawCorner.extraSmall,
                          side: BorderSide(color: c.metal, width: theme.stroke),
                          corners: look.corners,
                          shape: look.shape,
                          borderRadius: look.borderRadius,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: LacquerSpacing.medium),
                  Text(
                    _controller.hex,
                    style: theme.textTheme.body
                        .copyWith(
                          color: look.foregroundColor ?? c.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(look.textStyle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchThumbPainter extends CustomPainter {
  const _SwatchThumbPainter({
    required this.fill,
    required this.ring,
    required this.rim,
    required this.v,
  });

  final Color fill;
  final Color ring;
  final Color rim;
  final LacquerStateValues v;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset(0, v.press));
    final r = size.shortestSide / 2 * (1 + 0.06 * v.hover);
    canvas
      ..drawCircle(centre, r, Paint()..color = rim)
      ..drawCircle(centre, r - 1, Paint()..color = ring)
      ..drawCircle(centre, r - 4, Paint()..color = fill);
    // The keys' two lines, inlaid on the disc in whichever of ebony or
    // ivory reads on it.
    final ink = fill.computeLuminance() > 0.4
        ? const Color(0xFF14110E)
        : const Color(0xFFF6F1E7);
    lacquerPaintEndLines(
      canvas,
      Rect.fromCenter(center: centre, width: 10, height: 8),
      ink,
      v.focus,
      inset: 0,
      reach: 1,
    );
  }

  @override
  bool shouldRepaint(_SwatchThumbPainter old) =>
      old.fill != fill ||
      old.ring != ring ||
      old.rim != rim ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus;
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = RawLinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const RawLinearGradient(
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
    final colors = switch (channel) {
      RawColorChannel.hue => [
        for (var h = 0; h <= 360; h += 60)
          HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
      ],
      RawColorChannel.saturation => [
        color.withSaturation(0).withAlpha(1).toColor(),
        color.withSaturation(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.brightness => [
        const Color(0xFF000000),
        color.withValue(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.alpha => [
        color.withAlpha(0).toColor(),
        color.withAlpha(1).toColor(),
      ],
    };
    if (channel == RawColorChannel.alpha) {
      // A chequer under the opacity, so clear reads as clear.
      const s = 6.0;
      final paint = Paint()..color = const Color(0xFFCCCCCC);
      for (var x = 0.0; x < size.width; x += s) {
        for (var y = 0.0; y < size.height; y += s) {
          if (((x / s).floor() + (y / s).floor()).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, s, s), paint);
          }
        }
      }
    }
    canvas.drawRect(
      rect,
      Paint()..shader = RawLinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel || old.color != color;
}
