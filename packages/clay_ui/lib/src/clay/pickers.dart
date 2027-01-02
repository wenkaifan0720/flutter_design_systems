/// Claymorphism's calendar, its date and date range fields, wheel, time picker,
/// time field and colour picker.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'select.dart' show ClayMenuReveal;
import 'shared/corners.dart';
import 'shared/date_figure.dart';
import 'shared/entry_parts.dart';
import 'shared/error_rims.dart';
import 'shared/glyph_slot.dart';
import 'shared/menu.dart';
import 'shared/mound.dart';
import 'shared/named_ranges.dart';
import 'shared/own_size_field.dart';
import 'shared/pointed_well.dart';
import 'shared/slot.dart';
import 'shared/words_fit.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// The days from [start] to [end], including both.
@immutable
class ClayDateRange {
  /// The days from [start] to [end].
  ClayDateRange({required DateTime start, required DateTime end})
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
      other is ClayDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ClayDateRange($start – $end)';
}

/// A time of day. To write it as text, use
/// `RawWidgetsLocalizations.of(context).formatTimeOfDay`.
typedef ClayTime = RawTimeOfDay;

// [n] (0 to 99) as two figures in the reader's digits.
String _twoDigits(RawWidgetsLocalizations words, int n) => n < 10
    ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
    : words.formatDecimal(n);

/// The surface of a day in a calendar. [end] is for a chosen day, or for the
/// first or the last day of a range.
ClaySurfaceDecoration _dayFace(
  ClayColors c,
  Set<WidgetState> states, {
  required bool end,
  required double radius,
  Color? fill,
}) {
  final pressed = states.contains(WidgetState.pressed);
  final focus = states.contains(WidgetState.focused) ? 1.0 : 0.0;
  if (end) {
    final colour = fill ?? c.accent;
    return ClaySurfaceDecoration.raised(
      c,
      color: colour,
      radius: radius,
    ).copyWith(
      elevation: 0.7,
      press: pressed ? 1 : 0,
      focus: focus,
      focusColor: c.focus,
    );
  }
  return clayMound(
    c,
    states,
    radius: radius,
  ).copyWith(focus: focus, focusColor: c.focus);
}

/// A calendar to choose a day in, or with [ClayCalendar.range] a range. The
/// arrow keys move between the days.
/// With [unit] it is for whole weeks, months, quarters or years.
///
/// ```dart
/// ClayCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: DateTime(2026, 11, 19), onDateChanged: (day) {})
/// ```
class ClayCalendar extends StatefulWidget {
  /// A calendar to choose one day in.
  const ClayCalendar({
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

  /// A calendar to choose the first and the last day of a range in.
  const ClayCalendar.range({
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

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final ClayDateRange? selectedRange;

  /// Called with the range when its last day is chosen; null disables it.
  final ValueChanged<ClayDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months show side by side.
  /// With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside the months or in a
  /// row above them.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [ClayThemeData.calendarStyle]. `backgroundColor`
  /// is for the chosen day.
  ///
  /// Doesn't use `foregroundColor` and `iconSize`.
  final ClayStyle? style;

  final bool _range;

  @override
  State<ClayCalendar> createState() => _ClayCalendarState();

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
      ..add(DiagnosticsProperty<ClayDateRange>('selectedRange', selectedRange))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _ClayCalendarState extends State<ClayCalendar> {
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
  void didUpdateWidget(ClayCalendar old) {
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
      widget.onRangeChanged?.call(ClayDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.calendarStyle];
    // The days' figures grow to twice their size and no further, as
    // Material's day grid caps them on a phone.
    final dayScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2);
    // A day is a finger's height at least (the touch floor, on every input,
    // as Material's day grid keeps its cells on a desk); its ball a little
    // less.
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      dayScaler.scale(15) * 1.4 + 12,
    );
    // The widest day a month shows, in the reader's digits and the chosen
    // day's weight: every day is drawn at the one size that fits it, so 1
    // to 9 stand no bigger than 10 to 31.
    final widestDay = _widestDay(
      context,
      words,
      theme.textTheme.body.copyWith(
        fontWeight: FontWeight.w600,
        fontVariations: clayWeight(FontWeight.w600),
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      dayScaler,
    );
    const turnStyle = ClayStyle(
      minimumSize: WidgetStatePropertyAll(Size(40, 40)),
      iconSize: WidgetStatePropertyAll(18),
    );
    final frame = RawStyleOf(layers, const {});
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final range = _controller.selectedRange;
    final finished =
        widget._range && range?.end != null && range!.start != range.end;
    Widget ball(
      RawCalendarDayDetails day,
      Set<WidgetState> states, {
      double? height,
      Widget? days,
    }) => _DayBall(
      day: day,
      states: states,
      layers: layers,
      height: height ?? dayHeight,
      textScaler: dayScaler,
      widest: widestDay,
      isFinished: finished,
      days: days,
    );
    // A month is at most 420 wide (its days at 60).
    // On a phone it is as wide as the page.
    final window = MediaQuery.sizeOf(context).width;
    final width = window < 480
        ? window
        : widget.months * 420.0 + (widget.months - 1) * ClaySpacing.large;
    final calendar = ConstrainedBox(
      constraints: frame.boxOf(BoxConstraints(maxWidth: width)),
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
            padding: const EdgeInsets.only(bottom: ClaySpacing.small),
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
                  ClayIconButton(
                    onPressed: header.previous,
                    tooltip: header.previousLabel,
                    style: turnStyle,
                    icon: clayGlyph(context, RawGlyph.chevronStart),
                  ),
                if (widget.months == 1)
                  const SizedBox(width: ClaySpacing.small),
                // A middle one keeps the room of one, so that the weeks stand level.
                if (place > 0 || widget.months == 1)
                  Visibility(
                    visible: place == widget.months - 1,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: ClayIconButton(
                      onPressed: header.next,
                      tooltip: header.nextLabel,
                      style: turnStyle,
                      icon: clayGlyph(context, RawGlyph.chevronEnd),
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
              style: theme.textTheme.caption.copyWith(
                color: c.textSecondary,
                fontWeight: FontWeight.w600,
                fontVariations: clayWeight(FontWeight.w600),
              ),
            ),
          ),
        ),
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: ClaySpacing.large),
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
            style: theme.textTheme.caption.copyWith(
              color: c.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        weekBuilder: (context, week, states, days) =>
            ball(week, states, days: days),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.day => ball(day, states),
          RawCalendarUnit.week => SizedBox(
            height: dayHeight,
            child: _DayFigure(
              day: day,
              layers: layers,
              states: states,
              textScaler: dayScaler,
            ),
          ),
          // Where the page is as high as that of the days, it keeps its own
          // height.
          _ => Center(
            heightFactor: 1,
            child: ball(day, states, height: dayHeight + 4),
          ),
        },
      ),
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : ClayNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            // The months give way to the list, a little.
            width:
                widget.months * 312.0 + (widget.months - 1) * ClaySpacing.large,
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
    final theme = ClayTheme.of(context);
    final style = theme.textTheme.label.copyWith(color: theme.colors.text);
    final zoomOut = header.zoomOut;
    if (zoomOut == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.small),
        child: Text(header.label, style: style),
      );
    }
    return ClayButton.text(
      onPressed: zoomOut,
      style: ClayStyle(
        foregroundColor: WidgetStatePropertyAll(theme.colors.text),
        textStyle: WidgetStatePropertyAll(style),
        minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: ClaySpacing.small),
        ),
      ),
      child: Text(header.label),
    );
  }
}

RawStyleOf _dayStyle(
  List<ClayStyle?> layers,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) => RawStyleOf(layers, {
  ...states.difference(const {WidgetState.selected}),
  if (day.isChosen) WidgetState.selected,
});

// The colour of the figures of [day].
Color _dayInk(ClayColors c, RawStyleOf layered, RawCalendarDayDetails day) =>
    day.isChosen
    ? c.onColor(layered.backgroundColor ?? c.accent)
    : !day.enabled
    ? c.textDisabled
    // A neighbouring month's day takes a tap: its figure stands in its own
    // quiet tone, as Cupertino draws its secondary days.
    : !day.inMonth
    ? c.textQuiet
    : day.isToday
    ? c.accentText
    : c.text;

// A day on its ball, or a week, a month, a quarter or a year on a longer piece of
// clay. A chosen one is risen; the groove of a range runs behind the others.
class _DayBall extends StatelessWidget {
  const _DayBall({
    required this.day,
    required this.states,
    required this.layers,
    required this.height,
    required this.textScaler,
    required this.widest,
    required this.isFinished,
    required this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<ClayStyle?> layers;

  // The height of its row.
  final double height;
  final TextScaler textScaler;

  // The width of the widest day of a month.
  final double widest;

  // Whether a range of several days is chosen.
  final bool isFinished;

  // The days of a week.
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = _dayStyle(layers, day, states);
    final ball = height - 4;
    final isDay = day.unit == RawCalendarUnit.day;
    // A waiting range's preview ends as a finished range does: a ball on the day
    // under the pointer (or the keys), the groove stopping at it.
    final isEnd = day.isChosen;
    final isWithin = (day.inRange || day.inPreview) && !isEnd;
    // A month whose range goes on in the next row has no piece of it.
    final bandFrom =
        days == null &&
        (isDay || !day.isRowEnd) &&
        day.isRangeStart &&
        (isFinished || (day.inPreview && !day.isPreviewEnd));
    final bandTo =
        days == null &&
        (isDay || !day.isRowStart) &&
        ((day.isRangeEnd && isFinished) ||
            (day.isPreviewEnd && !day.isRangeStart));
    Widget surface(Widget Function(BuildContext context, Color ink) builder) =>
        // Each day in the style's outline, line, depth and shadows.
        AnimatedClaySurface(
          decoration: clayStyledDecoration(
            _dayFace(
              c,
              states,
              end: isEnd,
              radius: ball / 2,
              fill: layered.backgroundColor ?? c.accent,
            ),
            theme,
            layered,
            RawCorner.full,
          ),
          foreground: _dayInk(c, layered, day),
          builder: builder,
        );
    Widget stand(Widget child) => SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // A range's groove runs behind its days, end to end; each day's piece
          // reaches a pixel into its neighbours, so the days' fractional edges
          // leave no seam.
          if (isWithin || bandFrom || bandTo)
            PositionedDirectional(
              top: 5,
              bottom: 5,
              start: bandFrom ? 20 : -1,
              end: bandTo ? 20 : -1,
              child: ColoredBox(color: Color.lerp(c.well, c.accent, 0.22)!),
            ),
          child,
          ?days,
          if (days == null && day.isToday && !isEnd)
            Align(
              alignment: const Alignment(0, 0.8),
              child: SizedBox.square(
                dimension: 4,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: c.accentText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (!isDay) {
      return stand(
        Padding(
          padding: const EdgeInsets.all(2),
          child: surface(
            (context, ink) => days != null
                ? const SizedBox.expand()
                : _words(context, layered, ink, textScaler),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        // The ball is as wide as the day, at most [ball]; its figures keep 8 from
        // its sides.
        final side = math.min(ball, math.min(box.maxWidth, height));
        // At a large text size the figures shrink to keep inside their ball, all
        // of them alike, so a row's days never run together on a phone.
        final scaler = clayScalerToFit(
          textScaler,
          fontSize: theme.textTheme.body.fontSize ?? 16,
          widest: widest,
          maxWidth: side - 16,
        );
        return stand(
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints.loose(Size.square(ball)),
              child: AspectRatio(
                aspectRatio: 1,
                child: surface(
                  (context, ink) => _words(context, layered, ink, scaler),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _words(
    BuildContext context,
    RawStyleOf layered,
    Color ink,
    TextScaler scaler,
  ) => Padding(
    padding:
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 8),
    child: Center(child: _dayWords(context, day, layered, ink, scaler)),
  );
}

// The number of a day, or the name of a month, a quarter or a year.
Widget _dayWords(
  BuildContext context,
  RawCalendarDayDetails day,
  RawStyleOf layered,
  Color ink,
  TextScaler scaler,
) {
  final weight = day.isChosen || day.isToday
      ? FontWeight.w600
      : FontWeight.w400;
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      // The reader's digits: Arabic-Indic in Arabic, as the month is named.
      day.label,
      maxLines: 1,
      softWrap: false,
      textScaler: scaler,
      style: ClayTheme.of(context).textTheme.body
          .copyWith(
            color: ink,
            fontWeight: weight,
            fontVariations: clayWeight(weight),
            fontFeatures: const [FontFeature.tabularFigures()],
          )
          .merge(layered.textStyle),
    ),
  );
}

// A day of a week that is one button. Today has a dot under it.
class _DayFigure extends StatelessWidget {
  const _DayFigure({
    required this.day,
    required this.layers,
    required this.states,
    required this.textScaler,
  });

  final RawCalendarDayDetails day;
  final List<ClayStyle?> layers;
  final Set<WidgetState> states;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    final layered = _dayStyle(layers, day, states);
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: _dayWords(
            context,
            day,
            layered,
            _dayInk(c, layered, day),
            textScaler,
          ),
        ),
        if (day.isToday && !day.isChosen)
          Align(
            alignment: const Alignment(0, 0.8),
            child: SizedBox.square(
              dimension: 4,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  color: c.accentText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// The widest of a month's days, 1 to 31, as [words] writes them in [style]
// at [scaler].
double _widestDay(
  BuildContext context,
  RawWidgetsLocalizations words,
  TextStyle style,
  TextScaler scaler,
) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: scaler,
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
  final drawn = DefaultTextStyle.of(context).style.merge(style);
  var widest = 0.0;
  for (var d = 1; d <= 31; d++) {
    painter
      ..text = TextSpan(text: words.formatDecimal(d), style: drawn)
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

/// The field that shows a picker's value, with a button at its end.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.anchor,
    required this.text,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.styles,
    this.hintWidget,
    this.spoken,
  });

  final RawOverlayAnchor anchor;
  final String? text;

  /// The value for a screen reader; null uses [text].
  final String? spoken;
  final String? hint;

  /// A widget in place of [hint].
  final Widget? hintWidget;
  final RawGlyph icon;
  final bool enabled;
  final bool error;
  final String? semanticLabel;
  final List<ClayStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final height = clayGrownHeight(context, theme.controlHeight);
    return RawButton(
      onPressed: enabled ? anchor.toggle : null,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text,
      expanded: anchor.isOpen,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final open = anchor.isOpen;
        final pressed = states.contains(WidgetState.pressed);
        final layered = RawStyleOf(styles, {
          ...states,
          if (error) WidgetState.error,
        });
        final well = clayStyledDecoration(
          clayEntryDecoration(
            theme,
            {
              ...states,
              if (open) WidgetState.focused,
              if (error) WidgetState.error,
            },
            fill: layered.backgroundColor,
            edge: layered.sideColor,
            radius: clayCornerRadius(theme, layered, RawCorner.medium),
          ),
          theme,
          layered,
          RawCorner.medium,
        );
        // Its height is a floor: a date on two lines makes the well taller.
        final box = layered.boxOf(BoxConstraints(minHeight: height));
        final ball = math.max(0.0, box.minHeight - 12);
        // A long date at a large text size takes a second line rather than
        // losing its month.
        final lines = MediaQuery.textScalerOf(context).scale(10) >= 15 ? 2 : 1;
        final style = theme.textTheme.body
            .merge(layered.textStyle)
            .copyWith(
              color: !enabled
                  ? c.textDisabled
                  : text == null
                  ? c.textSecondary
                  : layered.foregroundColor ?? c.text,
            );
        return ConstrainedBox(
          constraints: box,
          child: AnimatedClaySurface(
            // Under a pointer the well gives a little, as a field's does.
            decoration:
                states.contains(WidgetState.hovered) && !pressed && !open
                ? clayPointedWell(c, well)
                : well,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: ClaySpacing.regular,
                          end: ClaySpacing.small,
                          top: 6,
                          bottom: 6,
                        ),
                    child: RawCapCenter(
                      capHeightFactor: ClayTheme.of(context).capHeightFactor,
                      // A shown value is said once, as the key's value.
                      child: ExcludeSemantics(
                        excluding: text != null,
                        child: text == null && hintWidget != null
                            ? claySlot(
                                hintWidget!,
                                style,
                                (words, style) => Text(words, style: style),
                                maxLines: lines,
                                overflow: TextOverflow.ellipsis,
                              )
                            : Text(
                                text ?? hint ?? '',
                                maxLines: lines,
                                overflow: TextOverflow.ellipsis,
                                style: style,
                              ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: (box.minHeight - ball) / 2,
                  ),
                  child: SizedBox.square(
                    dimension: ball,
                    child: AnimatedClaySurface(
                      decoration: enabled
                          ? ClaySurfaceDecoration.raised(
                              c,
                              radius: clayRoundEnd(theme, ball / 2),
                            ).copyWith(
                              elevation: 0.7,
                              press: pressed || open ? 1 : 0,
                            )
                          : ClaySurfaceDecoration.flat(
                              c,
                              radius: clayRoundEnd(theme, ball / 2),
                            ),
                      child: Center(
                        child: clayGlyph(
                          context,
                          icon,
                          size: layered.iconSize ?? 18,
                          color: !enabled
                              ? c.textDisabled
                              : open
                              ? c.accentText
                              : c.textSecondary,
                        ),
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

Widget _fieldColumn({
  required String? label,
  required bool enabled,
  required Widget box,
  required String? helper,
  required String? error,
  Widget? labelWidget,
  Widget? helperWidget,
  Widget? errorWidget,
}) => ClayFieldDecorator(
  labelText: label,
  label: labelWidget,
  helperText: helper,
  helper: helperWidget,
  errorText: error,
  error: errorWidget,
  enabled: enabled,
  child: box,
);

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

Widget _calendarPanel(
  BuildContext context,
  RawPopoverInfo info,
  Widget calendar,
) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: _widest(info)),
  child: ClaySurface(
    decoration: clayMenuDecoration(ClayTheme.of(context)),
    child: SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(ClaySpacing.medium),
      child: calendar,
    ),
  ),
);

/// A field that shows a date and opens a calendar to choose it.
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// ```dart
/// ClayDatePicker(labelText: 'Starts on', value: DateTime(2026, 11, 23), firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (day) {})
/// ```
class ClayDatePicker extends StatelessWidget {
  /// A field with [value].
  const ClayDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.style,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style; it overrides [ClayThemeData.datePickerStyle]. It is for the field.
  ///
  /// Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final theme = ClayTheme.of(context);
    return _fieldColumn(
      label: labelText,
      labelWidget: label,
      enabled: enabled,
      helper: helperText,
      helperWidget: helper,
      error: errorText,
      errorWidget: error,
      box: RawPopover(
        // The open month is named for what it is, not with the field's
        // label: the field already says its label.
        motion: RawMotion.spring(
          dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
        ),
        closeMotion: clayListCloses(context),
        semanticLabel: words.datePickerHelpText,
        // The calendar wants its whole month before it picks a side: low on
        // a phone it opens above the field rather than below in a sliver.
        placement: const RawPopoverPlacement(
          gap: ClaySpacing.small,
          margin: ClaySpacing.small,
          fit: RawPopoverFit.whole,
          matchAnchorWidth: false,
        ),
        anchorBuilder: (context, anchor) => _PickerField(
          anchor: anchor,
          // The day as the app's locale writes it ("Oct 2, 2026" in English),
          // said in full.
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
          hint: hintText ?? clayTextOf(hint),
          hintWidget: hint,
          icon: RawGlyph.calendar,
          enabled: enabled,
          error:
              (errorText != null ||
              error != null ||
              RawInputDecorator.isErrorOf(context)),
          // The field names it by its label; with none, its hint names it.
          semanticLabel: labelText == null
              ? hintText ?? clayTextOf(hint)
              : null,
          styles: [style, theme.datePickerStyle],
        ),
        overlayBuilder: (context, info) => ClayMenuReveal(
          info: info,
          child: _calendarPanel(
            context,
            info,
            ClayCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: value,
              unit: unit,
              currentDate: currentDate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              autofocus: true,
              onDateChanged: (day) {
                info.close();
                onChanged?.call(day);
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null));
  }
}

/// A field that shows a range of days and opens a calendar to choose it: first the first day, then the last one. With
/// enough space it shows two months.
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// ClayDateRangePicker(labelText: 'Break', value: null, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (range) {})
/// ```
class ClayDateRangePicker extends StatelessWidget {
  /// A field with [value].
  const ClayDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
  });

  /// The chosen range; null shows [hintText].
  final ClayDateRange? value;

  /// Called with the range when its last day is chosen; null disables it.
  final ValueChanged<ClayDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside the calendar or in a row above it.
  final List<RawNamedDateRange> namedRanges;

  /// The style; it overrides [ClayThemeData.dateRangePickerStyle]. It is for the field.
  ///
  /// Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final theme = ClayTheme.of(context);
    final wide =
        MediaQuery.sizeOf(context).width >=
        760 + (namedRanges.isEmpty ? 0 : ClayNamedRanges.room);
    return _fieldColumn(
      label: labelText,
      labelWidget: label,
      enabled: enabled,
      helper: helperText,
      helperWidget: helper,
      error: errorText,
      errorWidget: error,
      box: RawPopover(
        // The open month is named for what it is, not with the field's
        // label: the field already says its label.
        motion: RawMotion.spring(
          dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
        ),
        closeMotion: clayListCloses(context),
        semanticLabel: words.datePickerHelpText,
        // The calendar wants its whole month before it picks a side: low on
        // a phone it opens above the field rather than below in a sliver.
        placement: const RawPopoverPlacement(
          gap: ClaySpacing.small,
          margin: ClaySpacing.small,
          fit: RawPopoverFit.whole,
          matchAnchorWidth: false,
        ),
        anchorBuilder: (context, anchor) => _PickerField(
          anchor: anchor,
          text: value == null
              ? null
              : unit == RawCalendarUnit.day
              ? _rangeWords(words, value!, currentDate ?? DateTime.now())
              : RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(value!.start, value!.end),
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          hint: hintText ?? clayTextOf(hint),
          hintWidget: hint,
          icon: ClayGlyph.dateRange,
          enabled: enabled,
          error:
              (errorText != null ||
              error != null ||
              RawInputDecorator.isErrorOf(context)),
          // The field names it by its label; with none, its hint names it.
          semanticLabel: labelText == null
              ? hintText ?? clayTextOf(hint)
              : null,
          styles: [style, theme.dateRangePickerStyle],
        ),
        overlayBuilder: (context, info) => ClayMenuReveal(
          info: info,
          child: _calendarPanel(
            context,
            info,
            ClayCalendar.range(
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
      ),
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
      ..add(DiagnosticsProperty<ClayDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

// A drum's row height: 40, and taller at a large text size, so a row's
// figures keep clear of the next row's.
double _rowHeight(BuildContext context) =>
    math.max(40, MediaQuery.textScalerOf(context).scale(18) * 1.25 + 12);

/// The columns of a wheel, on the wheel picker of ui_core. With [shared], one marked row goes across all of them, as
/// for a time.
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
  RawStyleOf? layered,
}) {
  final theme = ClayTheme.of(context);
  final c = theme.colors;
  final row = _rowHeight(context);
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
    itemBuilder: (context, row) => Center(
      child: Text(
        row.label,
        maxLines: 1,
        style: theme.textTheme.title
            .merge(layered?.textStyle)
            .copyWith(
              color: !row.enabled
                  ? c.textDisabled
                  : row.selected
                  ? layered?.foregroundColor ?? c.text
                  : c.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    ),
    columnBuilder: (context, column, wheel) => SizedBox(
      width: width,
      height: row * rows,
      child: Stack(
        children: [
          // The pill the chosen row stands on: under a shared wheel's
          // columns it is drawn once, round them all; here only its focus.
          Center(
            child: SizedBox(
              width: double.infinity,
              height: row,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ClaySpacing.tight,
                ),
                child: AnimatedClaySurface(
                  decoration: shared
                      ? ClaySurfaceDecoration.flat(
                          c,
                          radius: clayHeldCorner(theme, 14),
                        ).copyWith(
                          color: c.clay.withValues(alpha: 0),
                          shadowOpacity: 0,
                          lightOpacity: 0,
                          shadeOpacity: 0,
                          focus: column.states.contains(WidgetState.focused)
                              ? 1
                              : 0,
                          focusColor: c.focus,
                        )
                      : _styledPill(
                          theme,
                          layered,
                          _pill(theme, column.states, layered?.backgroundColor),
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

// The chosen row's pill in the style's outline, line, depth and shadows.
ClaySurfaceDecoration _styledPill(
  ClayThemeData theme,
  RawStyleOf? layered,
  ClaySurfaceDecoration pill,
) => layered == null
    ? pill
    : clayStyledDecoration(pill, theme, layered, RawCorner.medium);

ClaySurfaceDecoration _pill(
  ClayThemeData theme,
  Set<WidgetState> states, [
  Color? fill,
]) {
  final c = theme.colors;
  return ClaySurfaceDecoration.raised(
    c,
    color: fill ?? c.risen,
    radius: clayHeldCorner(theme, 14),
  ).copyWith(
    elevation: 0.6,
    focus: states.contains(WidgetState.focused) ? 1 : 0,
    focusColor: c.focus,
  );
}

// The drums stand in the middle of their well, however wide it is laid.
// A range in a field, in the language's own order: each end as a day and a
// month, as a calendar writes a holiday, so a week fits a phone's well. A year
// that is not this one is written as the date field writes it, once if both
// ends share it.
String _rangeWords(
  RawWidgetsLocalizations words,
  ClayDateRange range,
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

Widget _drumWell(
  BuildContext context,
  ClayThemeData theme,
  RawStyleOf layered,
  Widget child,
) {
  // The well in the style's outline, line, depth and shadows; the drums cut
  // to its corners less its padding (family rule 8).
  final well = clayStyledDecoration(
    ClaySurfaceDecoration.well(
      theme.colors,
      radius: theme.shapeScheme.corners.large,
    ),
    theme,
    layered,
    RawCorner.large,
  );
  final pad =
      layered.padding(Directionality.of(context)) ??
      const EdgeInsets.all(ClaySpacing.tight);
  final inner = clayNestedIn(well, well, pad);
  return layered.constrain(
    ClaySurface(
      decoration: well,
      child: Padding(
        padding: pad,
        child: ClayCornerClip(
          radius: inner.radius,
          shape: inner.shape,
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
  );
}

/// A wheel to choose one value from a short list. The user drags it or uses the arrow keys. For a day or a time, use a
/// [ClayDatePicker] or a [ClayTimePicker].
///
/// ```dart
/// ClayWheelPicker<int>(items: const [5, 10, 15, 20, 30], value: 10, labelOf: (n) => '$n min', onChanged: (n) {}, semanticLabel: 'Duration')
/// ```
class ClayWheelPicker<T> extends StatelessWidget {
  /// A wheel with [items], at [value].
  const ClayWheelPicker({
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

  /// The values, in order.
  final List<T> items;

  /// The chosen one.
  final T value;

  /// Called with the value at which the wheel stops; null disables it.
  final ValueChanged<T>? onChanged;

  /// The text of a value.
  final String Function(T item) labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleRows;

  /// The width.
  final double width;

  /// The style; it overrides [ClayThemeData.wheelPickerStyle]. It is for the row of the chosen value.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final at = math.max(0, items.indexOf(value));
    final layered = RawStyleOf(
      [style, theme.wheelPickerStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    return _drumWell(
      context,
      theme,
      layered,
      _drums(
        context,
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
        layered: layered,
        layout: (context, columns) => columns.single,
        onChanged: onChanged == null
            ? null
            : (picked) => onChanged!(items[picked.single]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value));
  }
}

/// A choice of a time: the hour, the minute and, with a 12-hour clock, AM or PM.
///
/// ```dart
/// ClayTimePicker(value: const ClayTime(hour: 7, minute: 30), onChanged: (time) {})
/// ```
class ClayTimePicker extends StatelessWidget {
  /// A picker that shows [value].
  const ClayTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.semanticLabel,
    this.errorText,
    this.style,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The chosen time.
  final ClayTime value;

  /// Called with the new time; null disables it.
  final ValueChanged<ClayTime>? onChanged;

  /// The step between minutes.
  final int minuteInterval;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The error text under it. An empty text shows only the red picker, for an error text of your own elsewhere. In a
  /// [ClayFormField], set the error there.
  final String? errorText;

  /// The style; it overrides [ClayThemeData.timePickerStyle]. It is for the row of the chosen time.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => clayOwnSizeField(
    errorText: errorText,
    enabled: onChanged != null,
    child: Builder(builder: _picker),
  );

  Widget _picker(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final wrong = RawInputDecorator.isErrorOf(context);
    final layered = RawStyleOf(
      [style, theme.timePickerStyle],
      {
        if (onChanged == null) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    final h24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    final minuteAt = math.max(0, minutes.indexWhere((m) => m >= value.minute));
    final pill = clayErrorFace(
      _styledPill(
        theme,
        layered,
        _pill(theme, const {}, layered.backgroundColor),
      ),
      c,
      error: wrong,
      focused: false,
    );
    // The colon is read with the time: secondary words on the risen pill.
    final colon = Text(
      ':',
      style: theme.textTheme.title
          .merge(layered.textStyle)
          .copyWith(
            color: layered.backgroundColor == null
                ? c.risenTextSecondary
                : c.textSecondary,
          ),
    );
    final words = RawWidgetsLocalizations.of(context);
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
    ClayTime timeOf(List<int> picked) {
      final minute = minutes[picked[1]];
      if (h24) return ClayTime(hour: picked[0], minute: minute);
      final hour = (picked[0] + 1) % 12 + (picked[2] == 1 ? 12 : 0);
      return ClayTime(hour: hour, minute: minute);
    }

    final change = onChanged;
    return _drumWell(
      context,
      theme,
      layered,
      Directionality(
        // A clock reads hour then minute in every language.
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            // One pill under the hour, the minute and the half of the day:
            // the time is read as one row.
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  width: double.infinity,
                  height: _rowHeight(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpacing.tight,
                    ),
                    child: ClaySurface(decoration: pill),
                  ),
                ),
              ),
            ),
            _drums(
              context,
              columns: columns,
              selection: selection,
              rows: 5,
              // 64 a column, wider at a large text size: its widest figure
              // (AM, PM) keeps 12 clear of each side, inside the pill.
              width: math.max(
                64,
                clayWidestWord(
                      context,
                      [
                        for (final col in columns)
                          for (var i = 0; i < col.itemCount; i++)
                            col.itemLabel(i),
                      ],
                      theme.textTheme.title
                          .merge(layered.textStyle)
                          .copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                      whole: true,
                    ) +
                    2 * ClaySpacing.medium,
              ),
              shared: true,
              layered: layered,
              semanticLabel: semanticLabel,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ClayTime>('value', value))
      ..add(IntProperty('minuteInterval', minuteInterval));
  }
}

/// A field to type a time into. The digits fill the hour and then the minutes, and the up and down arrow keys change
/// them.
///
/// ```dart
/// ClayTimeField(labelText: 'Remind me at', value: const ClayTime(hour: 7, minute: 30), onChanged: (time) {})
/// ```
class ClayTimeField extends StatelessWidget {
  /// A field with [value].
  const ClayTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.showSeconds = false,
    this.autofocus = false,
    this.style,
  });

  /// The time; null if it is empty.
  final ClayTime? value;

  /// Called with each new time, or with null when it is cleared; null disables the field.
  final ValueChanged<ClayTime?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [ClayThemeData.timeFieldStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    // The pills, and the well round them, grow by as much as the figures'
    // line grows at a large text size, as a text field's well grows round
    // its words.
    double lineAt(TextScaler scaler) {
      final painter = TextPainter(
        text: TextSpan(
          text: RawWidgetsLocalizations.of(context).formatDecimal(0),
          style: theme.textTheme.body,
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      );
      final line = painter.preferredLineHeight;
      painter.dispose();
      return line;
    }

    final grown = math.max(
      0.0,
      lineAt(MediaQuery.textScalerOf(context)) - lineAt(TextScaler.noScaling),
    );
    final pill = theme.controlHeight - 12 + grown;
    final height = theme.controlHeight + grown;
    // The figures' words in the style's text style.
    final words = RawStyleOf([style, theme.timeFieldStyle], const {}).textStyle;
    return _fieldColumn(
      label: labelText,
      labelWidget: label,
      enabled: enabled,
      helper: helperText,
      helperWidget: helper,
      error: errorText,
      errorWidget: error,
      // The well fills its column as every field's does; the time sits at
      // its start and the clock at its end.
      box: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        autofocus: autofocus,
        semanticLabel: labelText ?? clayTextOf(label),
        frameBuilder: (context, states, segments) {
          final layered = RawStyleOf(
            [style, theme.timeFieldStyle],
            {
              ...states,
              if (errorText != null ||
                  error != null ||
                  RawInputDecorator.isErrorOf(context))
                WidgetState.error,
            },
          );
          return ConstrainedBox(
            constraints: layered.boxOf(BoxConstraints.tightFor(height: height)),
            child: ClayPointedWell(
              enabled: !states.contains(WidgetState.disabled),
              decoration: clayStyledDecoration(
                clayEntryDecoration(
                  theme,
                  {
                    ...states,
                    if (errorText != null ||
                        error != null ||
                        RawInputDecorator.isErrorOf(context))
                      WidgetState.error,
                  },
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                ),
                theme,
                layered,
                RawCorner.medium,
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsetsDirectional.only(
                      start: ClayDateFigure.start,
                      end: ClaySpacing.tight,
                    ).resolve(Directionality.of(context)),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: segments,
                      ),
                    ),
                    const SizedBox(width: ClaySpacing.small),
                    clayGlyph(
                      context,
                      RawGlyph.clock,
                      size: layered.iconSize ?? 18,
                      color: enabled ? c.textSecondary : c.textDisabled,
                    ),
                    const SizedBox(width: ClaySpacing.small),
                  ],
                ),
              ),
            ),
          );
        },
        literalBuilder: (context, literal) => Text(
          literal,
          style: theme.textTheme.body
              .merge(words)
              .copyWith(color: c.textSecondary),
        ),
        segmentBuilder: (context, segment) {
          final focused = segment.states.contains(WidgetState.focused);
          return ClayDateFigure(
            enabled: enabled,
            height: height,
            pill: pill,
            decoration: focused
                ? _pill(
                    theme,
                    const {},
                  ).copyWith(radius: clayHeldCorner(theme, 10))
                : ClaySurfaceDecoration.flat(
                    c,
                    radius: clayHeldCorner(theme, 10),
                  ).copyWith(
                    color: c.clay.withValues(alpha: 0),
                    shadowOpacity: 0,
                    lightOpacity: 0,
                    shadeOpacity: 0,
                  ),
            child: Text(
              segment.text,
              style: theme.textTheme.body
                  .merge(words)
                  .copyWith(
                    color: !enabled
                        ? c.textDisabled
                        : segment.isPlaceholder
                        ? c.textSecondary
                        : c.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayTime>('value', value));
  }
}

/// A colour picker: an area for brightness and saturation, a slider for the hue and, with [showAlpha], one for the
/// opacity. The chosen colour shows with its hex code. The arrow keys move the knobs too.
///
/// ```dart
/// ClayColorPicker(value: const Color(0xFFF08A6B), onChanged: (color) {})
/// ```
class ClayColorPicker extends StatefulWidget {
  /// A picker at [value].
  const ClayColorPicker({
    super.key,
    required this.value,
    this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour; null disables it.
  final ValueChanged<Color>? onChanged;

  /// Whether it has a slider for the opacity.
  final bool showAlpha;

  /// The style; it overrides [ClayThemeData.colorPickerStyle]. `backgroundColor` is for the knobs, and
  /// `foregroundColor` for the hex code.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  State<ClayColorPicker> createState() => _ClayColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _ClayColorPickerState extends State<ClayColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) {
      widget.onChanged?.call(_controller.color);
    }
  }

  @override
  void didUpdateWidget(ClayColorPicker old) {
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

  Widget _ball(
    ClayColors c,
    Set<WidgetState> states,
    Color fill, {
    Color? clay,
  }) => Center(
    child: SizedBox.square(
      dimension: 26,
      child: AnimatedClaySurface(
        decoration: ClaySurfaceDecoration.raised(c, color: clay, radius: 13)
            .copyWith(
              press: states.contains(WidgetState.pressed) ? 1 : 0,
              focus: states.contains(WidgetState.focused) ? 1 : 0,
              focusColor: c.focus,
            ),
        child: Padding(
          padding: const EdgeInsets.all(ClaySpacing.tight),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const CircleBorder(),
              color: fill,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onChanged == null;
    return IgnorePointer(
      ignoring: disabled,
      child: ExcludeFocus(
        excluding: disabled,
        child: AnimatedOpacity(
          opacity: disabled ? 0.5 : 1,
          duration: const Duration(milliseconds: 160),
          child: _picker(context),
        ),
      ),
    );
  }

  Widget _picker(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [widget.style, theme.colorPickerStyle],
      {if (widget.onChanged == null) WidgetState.disabled},
    );
    // The area's well in the style's outline, line, depth and shadows; the
    // colours cut to its corners less its padding (family rule 8).
    final well = clayStyledDecoration(
      ClaySurfaceDecoration.well(c, radius: theme.shapeScheme.corners.medium),
      theme,
      layered,
      RawCorner.medium,
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.tight);
    final inner = clayNestedIn(well, well, pad);
    return layered.constrain(
      RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: 180,
        areaBuilder: (context, area) => ClaySurface(
          decoration: well,
          child: Padding(
            padding: pad,
            child: ClayCornerClip(
              radius: inner.radius,
              shape: inner.shape,
              child: CustomPaint(
                painter: _AreaPainter(area.color.hue),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        areaThumbBuilder: (context, area) => _ball(
          c,
          area.states,
          area.color.toColor().withValues(alpha: 1),
          clay: layered.backgroundColor,
        ),
        trackBuilder: (context, channel, color) => Center(
          child: SizedBox(
            height: 16,
            child: ClaySurface(
              decoration: ClaySurfaceDecoration.well(c, radius: 8),
              child: Padding(
                padding: const EdgeInsets.all(ClaySpacing.hairline),
                child: RawClipRRect(
                  borderRadius: BorderRadius.circular(8 - ClaySpacing.hairline),
                  child: CustomPaint(
                    painter: _TrackPainter(channel, color),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ),
        ),
        thumbBuilder: (context, states) => _ball(
          c,
          states,
          _controller.color.withValues(alpha: 1),
          clay: layered.backgroundColor,
        ),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed) ...[
              if (i > 0) const SizedBox(height: ClaySpacing.medium),
              part,
            ],
            const SizedBox(height: ClaySpacing.medium),
            ValueListenableBuilder<HSVColor>(
              valueListenable: _controller,
              builder: (context, hsv, _) => Row(
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child: ClaySurface(
                      decoration: ClaySurfaceDecoration.raised(
                        c,
                        color: hsv.toColor(),
                        radius: clayRoundEnd(theme, 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: ClaySpacing.medium),
                  Text(
                    _controller.hex,
                    style: theme.textTheme.body
                        .merge(layered.textStyle)
                        .copyWith(
                          color: layered.foregroundColor ?? c.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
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
