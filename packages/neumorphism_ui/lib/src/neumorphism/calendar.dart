// The inline calendar and the date range picker on ui_core's RawCalendarDatePicker: each day is the date picker's cap, raised
// out of the wall; a chosen day is pressed in with the pigment's dash under its figure; a range is a groove running
// between its two pressed ends.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'fields.dart' show NeumorphicFormField;
import 'frames.dart';
import 'helpers/cell_bank.dart' show neumorphicControlWidth;
import 'helpers/error_under.dart';
import 'helpers/panel.dart';
import 'localizations.dart';
import 'raised.dart';
import 'chrome_metrics.dart';
import 'theme.dart';
import 'helpers/reach.dart' show neumorphicAtEnd;
import 'helpers/day_face.dart';
import 'helpers/out_of_use.dart';
import 'helpers/month_name.dart';
import 'helpers/moulded.dart';
import 'helpers/named_ranges.dart';
import 'helpers/relief.dart';
import 'helpers/icon_slot.dart';
import 'helpers/inner_shade.dart';

export 'package:ui_core/ui_core.dart' show RawCalendarUnit, RawNamedDateRange;

/// The name of a month, with the buttons for the month before and the one after. Of several months, the first and the
/// last have one button each.
Widget _header(
  BuildContext context,
  RawCalendarHeaderDetails h, {
  required bool first,
  required bool last,
}) {
  final words = NeumorphicLocalizations.of(context);
  final isOfDays = h.unit.index <= RawCalendarUnit.week.index;
  final title = NeumorphicMonthName(
    isOfDays ? words.formatMonthYear(h.month) : h.label,
    onPressed: h.zoomOut,
  );
  final back = NeumorphicIconButton(
    neumorphicGlyph(context, RawGlyph.chevronStart),
    semanticLabel: isOfDays ? words.previousMonth : h.previousLabel,
    onPressed: h.previous,
  );
  final forward = neumorphicAtEnd(
    NeumorphicIconButton(
      neumorphicGlyph(context, RawGlyph.chevronEnd),
      semanticLabel: isOfDays ? words.nextMonth : h.nextLabel,
      onPressed: h.next,
    ),
  );
  // An arrow a month leaves out keeps its room, unseen and out of reach, so the name centres over the month's days.
  Widget room(Widget arrow) => ExcludeFocus(
    child: ExcludeSemantics(
      child: IgnorePointer(child: Opacity(opacity: 0, child: arrow)),
    ),
  );
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        first ? back : room(back),
        Expanded(child: Center(heightFactor: 1, child: title)),
        last ? forward : room(forward),
      ],
    ),
  );
}

Widget _weekday(BuildContext context, int weekday, String label) {
  final t = NeumorphicTheme.of(context);
  return SizedBox(
    height: 32,
    child: Center(child: Text(label, style: t.textTheme.micro)),
  );
}

/// The number of a week beside it.
Widget _weekNumber(BuildContext context, int number, String label) => Center(
  heightFactor: 1,
  child: Text(
    label,
    maxLines: 1,
    style: NeumorphicTheme.of(context).textTheme.micro.tabular,
  ),
);

bool _isEnd(RawCalendarDayDetails day) =>
    // All days of a chosen week.
    day.unit == RawCalendarUnit.week && day.isChosen ||
    day.selected ||
    day.isRangeStart ||
    day.isRangeEnd ||
    // The day a waiting range's preview ends on (the pointer's, or the keyboard's) is drawn as its end until a press
    // makes it one.
    (day.isPreviewEnd && (day.inRange || day.inPreview));

/// A day, or a week with its [days], or a month, a quarter or a year, which is as wide as its place.
Widget _day(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
  NeumorphicStyle? style,
  RawCalendarController controller,
  int firstWeekday, [
  Widget? days,
]) {
  final t = NeumorphicTheme.of(context);
  final c = t.colors;
  final end = _isEnd(day);
  final isDay = day.unit == RawCalendarUnit.day;
  final own = {
    ...isDay ? states : states.difference(const {WidgetState.selected}),
    if (end) WidgetState.selected,
  };
  final look = neumorphicStyleOf([style, t.datePickerStyle], own);
  final enabled = day.enabled;
  final run = isDay ? _runOf(day, controller, firstWeekday) : _periodRunOf(day);
  // A day is a key in a row: it stands at the medium line (NeumorphicChromeMetrics.lineOf), as a button beside it would,
  // and grows with the reader's text: its figure's measured line, its mark, its insets and the face's rim.
  final painter = TextPainter(
    text: TextSpan(
      text: day.label,
      style: _figureStyle(t, day, end: end, look: look),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final line = painter.height;
  painter.dispose();
  final height = math.max(
    math.max(NeumorphicChromeMetrics.lineOf(context), line + 6 + 6 + 6),
    isDay || days != null ? 0.0 : NeumorphicPeriodHeight.of(context),
  );
  // A day is as good as square, with the look's round corners. A longer one is round at both ends, as a range is, unless
  // the theme's round ends have a small radius.
  final half = height / 2 - _wellInset;
  final most = t.shapes.corners.fullMaxRadius ?? 24;
  final cap = isDay
      ? t.shapes.cap
      : most < 24
      ? math.min(most, half)
      : half;
  final cell = t.shapes.corner(cap);
  return SizedBox(
    height: height,
    // A day is a figure on the calendar's own surface. The chosen days are pressed in: one well for a day, and for a
    // range one smooth pressed channel along each week, its own ends marked by their figures.
    child: CustomPaint(
      painter: run == null
          ? null
          : _Channel(
              c,
              neumorphicElevation(t, look),
              run,
              cap: cap,
              flat: NeumorphicFlatScope.of(context),
              rtl: Directionality.of(context) == TextDirection.rtl,
              preview: !day.inRange && day.inPreview,
            ),
      // The days stand on the week's whole width, over its well.
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(_wellInset),
            child: CustomPaint(
              foregroundPainter: states.contains(WidgetState.focused)
                  ? neumorphicFocusLift(t, cell)
                  : null,
              child: NeumorphicOutOfUse(
                off: !enabled,
                child: NeumorphicDaySurface(
                  shape: cell,
                  hovered: run == null && states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                  style: style,
                  themeStyle: t.datePickerStyle,
                  states: {
                    ...isDay ? states : own,
                    if (!enabled) WidgetState.disabled,
                  },
                  child: days == null
                      ? _figure(t, day, end: end, look: look)
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          ?days,
        ],
      ),
    ),
  );
}

/// The space round the background of a chosen day.
const double _wellInset = 3;

/// The same for a whole week, month, quarter or year: its piece of the channel ends with the range, and with the row.
({int index, int count, bool deepFirst, bool deepLast})? _periodRunOf(
  RawCalendarDayDetails day,
) {
  if (!day.inRange && !day.inPreview) {
    return day.selected
        ? (index: 0, count: 1, deepFirst: true, deepLast: true)
        : null;
  }
  final isWeek = day.unit == RawCalendarUnit.week;
  final isLast = day.isRangeEnd || day.isPreviewEnd;
  final isFirst = day.isRangeStart || isWeek || day.isRowStart;
  final isLastOfRow = isLast || isWeek || day.isRowEnd;
  return (
    index: isFirst ? 0 : 1,
    count: 1 + (isFirst ? 0 : 1) + (isLastOfRow ? 0 : 1),
    deepFirst: day.isRangeStart,
    deepLast: isLast,
  );
}

/// Where [day] is among the chosen days of its week, and whether the first and the last of them are the ends of the
/// range. Null when [day] isn't chosen.
({int index, int count, bool deepFirst, bool deepLast})? _runOf(
  RawCalendarDayDetails day,
  RawCalendarController controller,
  int firstWeekday,
) {
  final range = day.inRange
      ? controller.selectedRange
      : day.inPreview
      ? controller.preview
      : null;
  if (range == null) {
    return day.selected
        ? (index: 0, count: 1, deepFirst: true, deepLast: true)
        : null;
  }
  final d = day.date;
  final column = (d.weekday - firstWeekday) % 7;
  final weekStart = DateTime(d.year, d.month, d.day - column);
  final weekEnd = DateTime(d.year, d.month, d.day - column + 6);
  final from = range.start.isAfter(weekStart) ? range.start : weekStart;
  final last = range.end ?? range.start;
  final to = last.isBefore(weekEnd) ? last : weekEnd;
  int days(DateTime a, DateTime b) => (b.difference(a).inHours / 24).round();
  return (
    index: days(from, d),
    count: days(from, to) + 1,
    deepFirst: days(range.start, from) == 0,
    deepLast: days(to, last) == 0,
  );
}

/// Draws the background of the chosen days of a week as one bar with round ends. Each day draws its own piece.
class _Channel extends CustomPainter {
  _Channel(
    this.c,
    this.elevation,
    this.run, {
    required this.cap,
    required this.flat,
    required this.rtl,
    required this.preview,
  });

  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final ({int index, int count, bool deepFirst, bool deepLast}) run;

  /// The corner radius of a day that is chosen alone.
  final double cap;
  final bool flat, rtl, preview;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    // This day's share of its week row's run: the run starts [index] days before it, on the reading side.
    final start = (rtl ? run.index - run.count + 1 : -run.index) * w;
    final own = Rect.fromLTWH(
      _wellInset,
      _wellInset,
      w - 2 * _wellInset,
      size.height - 2 * _wellInset,
    );
    // One smooth channel per week row: straight along the top and bottom, fully round at both ends. A day chosen
    // alone is one well with the look's round corners.
    // A range's one day on a week's edge (its start on a Saturday) is a piece of the channel, round at both ends: as a
    // lone well's square corners it read as a day chosen apart from the run.
    final channel = run.count == 1 && run.deepFirst && run.deepLast
        ? neumorphicRound(
            RRect.fromRectAndRadius(
              own,
              Radius.circular(math.min(cap, own.shortestSide / 2)),
            ),
          )
        : neumorphicRound(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(
                start + _wellInset,
                own.top,
                start + run.count * w - _wellInset,
                own.bottom,
              ),
              Radius.circular(own.height / 2),
            ),
          );
    final face = Color.alphaBlend(
      c.pigment.withValues(alpha: preview ? .05 : .10),
      c.background,
    );
    canvas.save();
    // Whole pixels: where a day ends inside one, two soft edges left a light seam across the channel.
    canvas.clipRect(Offset.zero & size, doAntiAlias: false);
    neumorphicPaintPressed(
      canvas,
      channel,
      c,
      light: (const Offset(-2, -2), 5),
      dark: (const Offset(2, 2), 5),
      surface: RawLinearGradient(colors: [face, face])
          .createShader(channel.getBounds()),
      flat: flat,
      elevation: elevation.copyWith(
        depth: elevation.depth * (preview ? .5 : 1) * (run.count > 1 ? .75 : 1),
      ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Channel old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.cap != cap ||
      old.run != run ||
      old.flat != flat ||
      old.rtl != rtl ||
      old.preview != preview;
}

TextStyle _figureStyle(
  NeumorphicThemeData t,
  RawCalendarDayDetails day, {
  required bool end,
  required RawStyleOf look,
}) => t.textTheme.body.tabular
    .copyWith(
      // The chosen days' and today's figures are in the pigment: the well says chosen, the underline says today.
      color: end || day.isToday
          ? t.colors.pigmentText
          : day.inMonth
          ? t.colors.text
          : t.colors.textTertiary,
      fontWeight: end || day.isToday ? FontWeight.w800 : FontWeight.w500,
    )
    .merge(look.textStyle)
    .copyWith(color: look.foregroundColor);

Widget _figure(
  NeumorphicThemeData t,
  RawCalendarDayDetails day, {
  required bool end,
  required RawStyleOf look,
}) {
  final c = t.colors;
  // The figure stands on the face's middle; its mark hangs under it, in the room the day keeps below (no day's number
  // rides high for a mark most days don't have).
  return Center(
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // One line always: a seventh of a phone is narrower than two large digits, so they shrink there, never wrap.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            day.label,
            maxLines: 1,
            softWrap: false,
            style: _figureStyle(t, day, end: end, look: look),
          ),
        ),
        // As wide as the mark at least, whatever the digit's width.
        PositionedDirectional(
          start: -8,
          end: -8,
          bottom: -6,
          height: 6,
          child: Center(
            child: SizedBox(
              width: 8,
              height: 2,
              child: ColoredBox(
                color: day.isToday ? c.mark : const Color(0x00000000),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// A calendar to choose a day in, or a range or several days, as the [controller] says. The arrow keys move between the
/// days, Page Up and Page Down between the months, and Enter chooses.
///
/// With a [RawCalendarUnit] it is for whole weeks, months, quarters or years.
///
/// Without a [controller] it chooses one day between [firstDate] and [lastDate], and calls [onChanged]. Create a
/// controller once, such as in `initState`, and dispose it.
///
/// ```dart
/// NeumorphicCalendar(controller: dates)
/// ```
///
/// ```dart
/// NeumorphicCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (day) {})
/// ```
class NeumorphicCalendar extends StatefulWidget {
  /// A calendar with [controller], or for one day between [firstDate] and [lastDate].
  const NeumorphicCalendar({
    super.key,
    this.controller,
    this.firstDate,
    this.lastDate,
    this.initialDate,
    this.months = 1,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.style,
  }) : assert(months >= 1),
       assert((firstWeekday ?? 1) >= 1 && (firstWeekday ?? 7) <= 7),
       assert(
         controller != null || (firstDate != null && lastDate != null),
         'A NeumorphicCalendar without a controller needs a firstDate and a lastDate.',
       );

  /// Holds the chosen days, the month and the limits. You create it and dispose it; null chooses one day between
  /// [firstDate] and [lastDate].
  final RawCalendarController? controller;

  /// The first day that can be chosen, without a [controller].
  final DateTime? firstDate;

  /// The last day that can be chosen, without a [controller].
  final DateTime? lastDate;

  /// The day that is chosen at first, without a [controller]. Later changes do nothing.
  final DateTime? initialDate;

  /// How many months show side by side. With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Called with the day that the user chose.
  final ValueChanged<DateTime>? onChanged;

  /// What is chosen, without a [controller]: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether the chosen day, or else today, takes the focus when the calendar first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.datePickerStyle]. It is for the days, in each state.
  final NeumorphicStyle? style;

  /// The smallest width of a month. In less space the months scroll sideways.
  static const double minMonthWidth = 7 * 36;

  @override
  State<NeumorphicCalendar> createState() => _NeumorphicCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>(
          'controller',
          controller,
          defaultValue: null,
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
        DiagnosticsProperty<DateTime>(
          'initialDate',
          initialDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Creates a controller when the widget gets none, and creates it again when the first or the last day changes.
mixin _OwnCalendar<W extends StatefulWidget> on State<W> {
  RawCalendarController? _own;

  RawCalendarController? get _handed;
  DateTime? get _first;
  DateTime? get _last;
  RawCalendarUnit get _unit;
  RawCalendarController _make(RawCalendarController? before);

  RawCalendarController get _controller => _handed ?? (_own ??= _make(null));

  void _update(DateTime? oldFirst, DateTime? oldLast, RawCalendarUnit oldUnit) {
    final own = _own;
    if (own == null) return;
    if (_handed != null) {
      own.dispose();
      _own = null;
    } else if (_unit != oldUnit ||
        !_sameDay(_first, oldFirst) ||
        !_sameDay(_last, oldLast)) {
      _own = _make(own);
      own.dispose();
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }
}

bool _sameDay(DateTime? a, DateTime? b) => a == null || b == null
    ? a == b
    : a.year == b.year && a.month == b.month && a.day == b.day;

/// The [day] if it is between [first] and [last], otherwise null.
DateTime? _within(DateTime? day, DateTime first, DateTime last) {
  if (day == null) return null;
  final d = DateTime(day.year, day.month, day.day);
  return d.isBefore(DateTime(first.year, first.month, first.day)) ||
          d.isAfter(DateTime(last.year, last.month, last.day))
      ? null
      : day;
}

class _NeumorphicCalendarState extends State<NeumorphicCalendar>
    with _OwnCalendar<NeumorphicCalendar> {
  @override
  RawCalendarController? get _handed => widget.controller;
  @override
  DateTime? get _first => widget.firstDate;
  @override
  DateTime? get _last => widget.lastDate;
  @override
  RawCalendarUnit get _unit => widget.unit;

  @override
  RawCalendarController _make(RawCalendarController? before) {
    final first = widget.firstDate!, last = widget.lastDate!;
    return RawCalendarController(
      firstDate: first,
      lastDate: last,
      unit: widget.unit,
      selectedDate: before == null
          ? widget.initialDate
          : _within(before.selectedDate, first, last),
      initialMonth: before?.month,
    );
  }

  @override
  void didUpdateWidget(NeumorphicCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update(oldWidget.firstDate, oldWidget.lastDate, oldWidget.unit);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final months = widget.months;
    final firstWeekday = widget.firstWeekday;
    final style = widget.style;
    final words = NeumorphicLocalizations.of(context);
    final calendar = RawCalendarDatePicker(
      controller: controller,
      months: months,
      onChanged: widget.onChanged,
      autofocus: widget.autofocus,
      firstWeekday: firstWeekday ?? words.firstDayOfWeek,
      showWeekNumbers:
          widget.showWeekNumbers ?? controller.unit == RawCalendarUnit.week,
      monthLabel: words.formatMonthYear,
      dayLabel: words.formatFullDate,
      headerBuilder: (context, h) =>
          _header(context, h, first: h.index == 0, last: h.index == months - 1),
      weekdayBuilder: _weekday,
      monthsBuilder: (context, list) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, month) in list.indexed) ...[
            if (i > 0) const SizedBox(width: 28),
            Expanded(child: month),
          ],
        ],
      ),
      weekNumberBuilder: _weekNumber,
      weekBuilder: (context, week, states, days) => _day(
        context,
        week,
        states,
        style,
        controller,
        firstWeekday ?? words.firstDayOfWeek,
        days,
      ),
      dayBuilder: (context, day, states) {
        if (day.unit == RawCalendarUnit.week) {
          final t = NeumorphicTheme.of(context);
          return _figure(
            t,
            day,
            end: _isEnd(day),
            look: neumorphicStyleOf([style, t.datePickerStyle], states),
          );
        }
        final cell = _day(
          context,
          day,
          states,
          style,
          controller,
          firstWeekday ?? words.firstDayOfWeek,
        );
        // Where the page of the months is as high as that of the days, each keeps its own height.
        return day.unit == RawCalendarUnit.day
            ? cell
            : Center(heightFactor: 1, child: cell);
      },
    );
    final least = NeumorphicCalendar.minMonthWidth * months + 28 * (months - 1);
    // The widest a month is laid out from a medium window up: seven days of the medium line, never under 44 each.
    final most =
        7 *
            math.max<double>(44, NeumorphicChromeMetrics.lineOf(context)) *
            months +
        28 * (months - 1);
    // A month's figures grow with the text only so far (1.3), as Material's date picker's do: at twice the text on a
    // phone its figures would run together and into the well's walls.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: _sized(calendar, least, most),
    );
  }

  Widget _sized(Widget calendar, double least, double most) {
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) return calendar;
        if (box.maxWidth < least) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: least, child: calendar),
          );
        }
        // From a medium window up a month keeps to its seven days, from its column's start: a week spread over a 1440
        // column would read as a band. On a phone it spans its column.
        final width = neumorphicControlWidth(context, box.maxWidth, most);
        if (width >= box.maxWidth) return calendar;
        return Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: SizedBox(width: width, child: calendar),
        );
      },
    );
  }
}

/// A calendar to choose a range of days in, or with [unit] of whole weeks, months, quarters or years, with the chosen
/// range written above it. From a width of 640 it shows two
/// months. To open it in a dialog, use [showNeumorphicDateRangePicker].
///
/// Without a [controller] it chooses a range between [firstDate] and [lastDate], and calls [onChanged]. Create a
/// controller once, such as in `initState`, and dispose it.
///
/// ```dart
/// NeumorphicDateRangePicker(controller: stay)
/// ```
///
/// ```dart
/// NeumorphicDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (range) {})
/// ```
class NeumorphicDateRangePicker extends StatefulWidget {
  /// A calendar with [controller], which must be for a range, or for a range between [firstDate] and [lastDate].
  const NeumorphicDateRangePicker({
    super.key,
    this.controller,
    this.firstDate,
    this.lastDate,
    this.initialDateRange,
    this.namedRanges = const [],
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.onChanged,
    this.nightsLabel,
    this.style,
    this.errorText,
  }) : assert(
         controller != null || (firstDate != null && lastDate != null),
         'A NeumorphicDateRangePicker without a controller needs a firstDate and a lastDate.',
       );

  /// The error text under it. In a [NeumorphicFormField], set the error there.
  final String? errorText;

  /// Holds the chosen range, the month and the limits. You create it and dispose it; null chooses a range between
  /// [firstDate] and [lastDate].
  final RawCalendarController? controller;

  /// The first day that can be chosen, without a [controller].
  final DateTime? firstDate;

  /// The last day that can be chosen, without a [controller].
  final DateTime? lastDate;

  /// The range that is chosen at first, without a [controller]. Later changes do nothing.
  final RawDateRange? initialDateRange;

  /// Ranges to choose by name, such as "Last 7 days", beside the calendar or in a row above it.
  final List<RawNamedDateRange> namedRanges;

  /// What is chosen, without a [controller]: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today, without a [controller]; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Called with the new range. Its `end` is null while only the first day is chosen.
  final ValueChanged<RawDateRange?>? onChanged;

  /// Writes the number of nights after the dates of a range of days; null uses [NeumorphicLocalizations.nights].
  final String Function(int nights)? nightsLabel;

  /// The style; it overrides [NeumorphicThemeData.datePickerStyle]. It is for the days, in each state.
  final NeumorphicStyle? style;

  @override
  State<NeumorphicDateRangePicker> createState() =>
      _NeumorphicDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>(
          'controller',
          controller,
          defaultValue: null,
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
        DiagnosticsProperty<RawDateRange>(
          'initialDateRange',
          initialDateRange,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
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
        ObjectFlagProperty<ValueChanged<RawDateRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(int nights)>.has(
          'nightsLabel',
          nightsLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _NeumorphicDateRangePickerState extends State<NeumorphicDateRangePicker>
    with _OwnCalendar<NeumorphicDateRangePicker> {
  @override
  RawCalendarController? get _handed => widget.controller;
  @override
  DateTime? get _first => widget.firstDate;
  @override
  DateTime? get _last => widget.lastDate;
  @override
  RawCalendarUnit get _unit => widget.unit;

  @override
  RawCalendarController _make(RawCalendarController? before) {
    final first = widget.firstDate!, last = widget.lastDate!;
    final range = before == null
        ? widget.initialDateRange
        : before.selectedRange;
    final kept =
        range != null &&
        _within(range.start, first, last) != null &&
        (range.end == null || _within(range.end, first, last) != null);
    return RawCalendarController(
      firstDate: first,
      lastDate: last,
      mode: RawCalendarMode.range,
      unit: widget.unit,
      currentDate: widget.currentDate,
      selectedRange: kept ? range : null,
      initialMonth: before?.month,
    );
  }

  @override
  void didUpdateWidget(NeumorphicDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update(oldWidget.firstDate, oldWidget.lastDate, oldWidget.unit);
  }

  @override
  Widget build(BuildContext context) {
    return neumorphicErrorUnder(
      errorText: widget.errorText,
      enabled: true,
      child: Builder(builder: _built),
    );
  }

  Widget _built(BuildContext context) {
    final controller = _controller;
    final onChanged = widget.onChanged;
    final nightsLabel = widget.nightsLabel;
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final months =
              box.maxWidth >= _twoMonths + _besideOf(widget.namedRanges)
              ? 2
              : 1;
          final calendar = NeumorphicCalendar(
            controller: controller,
            months: months,
            firstWeekday: widget.firstWeekday,
            showWeekNumbers: widget.showWeekNumbers,
            style: widget.style,
            onChanged: (_) => onChanged?.call(controller.selectedRange),
          );
          final r = controller.selectedRange;
          final nights = r == null || r.end == null
              ? null
              : r.end!.difference(r.start).inDays;
          final span = r == null
              ? '${words.startDate} – ${words.endDate}'
              : controller.unit != RawCalendarUnit.day
              ? RawPeriodWords.of(context).rangeLabel(
                      r,
                      unit: controller.unit,
                      firstWeekday: widget.firstWeekday ?? words.firstDayOfWeek,
                      numbersWeeks: widget.showWeekNumbers ?? true,
                    ) +
                    (r.end == null ? ' – …' : '')
              : '${words.formatFullDate(r.start)} – ${r.end == null ? '…' : words.formatFullDate(r.end!)}'
                    '${nights == null ? '' : ', ${nightsLabel?.call(nights) ?? words.nights(nights)}'}';
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(span, style: t.textTheme.body.tabular),
              ),
              const SizedBox(height: 12),
              if (widget.namedRanges.isEmpty)
                calendar
              else
                NeumorphicNamedRanges(
                  controller: controller,
                  ranges: widget.namedRanges,
                  months: months,
                  width:
                      months * NeumorphicCalendar.minMonthWidth +
                      (months - 1) * 28,
                  onChanged: onChanged ?? (_) {},
                  calendar: calendar,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The width from which [NeumorphicDateRangePicker] shows two months.
const double _twoMonths = 640;

/// The width of the list of [ranges] beside the months.
double _besideOf(List<RawNamedDateRange> ranges) =>
    ranges.isEmpty ? 0 : NeumorphicNamedRanges.room;

/// The style of the dialog for a range: as wide as its months and the list [beside] them, with less padding on a phone.
/// Padding and widths of the theme's dialog style come first.
NeumorphicStyle? _rangeDialogStyle(BuildContext context, double beside) {
  final look = neumorphicStyleOf([
    NeumorphicTheme.of(context).dialogStyle,
  ], const {});
  final own = look.padding(Directionality.of(context));
  final media = MediaQuery.of(context);
  // The slab stands 20 in from the window's sides.
  final room = media.size.width - media.padding.horizontal - 40;
  final side = ((room - 7 * 40) / 2).clamp(12.0, 24.0);
  final sides = own?.horizontal ?? 2 * side;
  double? most;
  if (look.maximumSize == null &&
      look.fixedSize == null &&
      NeumorphicWindow.forWidth(media.size.width) != NeumorphicWindow.compact) {
    final month =
        7 * math.max<double>(44, NeumorphicChromeMetrics.lineOf(context));
    final months = room - sides >= _twoMonths + beside ? 2 * month + 28 : month;
    most = sides + months + (room - sides >= months + beside ? beside : 0);
  }
  if ((own != null || side == 24) && most == null) return null;
  return NeumorphicStyle(
    padding: own != null || side == 24
        ? null
        : WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: side, vertical: 24),
          ),
    maximumSize: most == null
        ? null
        : WidgetStatePropertyAll(Size(most, double.infinity)),
  );
}

/// Opens a [NeumorphicDateRangePicker] in a dialog. Completes with the range after a press on "Done", otherwise with
/// null.
///
/// [namedRanges] are ranges to choose by name, counted from [currentDate]; null uses today. [nightsLabel] writes the
/// number of nights.
///
/// ```dart
/// final stay = await showNeumorphicDateRangePicker(context, firstDate: today, lastDate: nextYear);
/// ```
Future<RawDateRange?> showNeumorphicDateRangePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  RawDateRange? initialDateRange,
  DateTime? currentDate,
  List<RawNamedDateRange> namedRanges = const [],
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstWeekday,
  bool? showWeekNumbers,
  String? title,
  String? doneLabel,
  String Function(int nights)? nightsLabel,
}) {
  final words = NeumorphicLocalizations.of(context);
  return showNeumorphicDialog<RawDateRange>(
    context,
    builder: (context) => _RangeDialog(
      controller: () => RawCalendarController(
        firstDate: firstDate,
        lastDate: lastDate,
        mode: RawCalendarMode.range,
        unit: unit,
        selectedRange: initialDateRange,
        currentDate: currentDate,
      ),
      namedRanges: namedRanges,
      firstWeekday: firstWeekday,
      showWeekNumbers: showWeekNumbers,
      nightsLabel: nightsLabel,
      title: title ?? words.chooseDates,
      cancelLabel: words.cancel,
      doneLabel: doneLabel ?? words.done,
    ),
  );
}

// The dialog owns the controller, so that it goes with the dialog also when the page under it is taken away.
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({
    required this.controller,
    required this.namedRanges,
    required this.firstWeekday,
    required this.showWeekNumbers,
    required this.nightsLabel,
    required this.title,
    required this.cancelLabel,
    required this.doneLabel,
  });

  final RawCalendarController Function() controller;
  final List<RawNamedDateRange> namedRanges;
  final int? firstWeekday;
  final bool? showWeekNumbers;
  final String Function(int nights)? nightsLabel;
  final String title, cancelLabel, doneLabel;

  @override
  State<_RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<_RangeDialog> {
  late final _controller = widget.controller();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NeumorphicDialog(
    style: _rangeDialogStyle(context, _besideOf(widget.namedRanges)),
    title: Text(widget.title),
    content: [
      NeumorphicDateRangePicker(
        controller: _controller,
        namedRanges: widget.namedRanges,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        nightsLabel: widget.nightsLabel,
      ),
    ],
    actions: [
      NeumorphicButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(widget.cancelLabel),
      ),
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => NeumorphicButton.filled(
          onPressed: _controller.selectedRange?.isComplete ?? false
              ? () => Navigator.of(context).pop(_controller.selectedRange)
              : null,
          child: Text(widget.doneLabel),
        ),
      ),
    ],
  );
}
