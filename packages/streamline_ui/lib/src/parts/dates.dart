import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'card.dart';
import 'common.dart';
import 'named_ranges.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// The days from [start] to [end], both included.
///
/// {@category Inputs}
@immutable
class StreamlineDateRange {
  /// The days from [start] to [end].
  const StreamlineDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is StreamlineDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'StreamlineDateRange($start, $end)';
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// A calendar to choose a day from, or a range of days with
/// [StreamlineCalendar.range]. The chosen day stays down, and today has a light
/// under its number. On the page the calendar has a chrome edge of its own; on
/// a card it stands directly on the card. With [unit] it is for whole weeks,
/// months, quarters or years.
///
/// The arrow keys move through the days, Page Up and Page Down through the
/// months. A screen reader reads the full date and whether it is chosen. A
/// disabled calendar doesn't change months either and takes no focus.
///
/// ```dart
/// StreamlineCalendar(
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   selectedDate: departure,
///   onDateChanged: (d) => setState(() => departure = d),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineCalendar extends StatefulWidget {
  /// A calendar to choose one day from [firstDate] to [lastDate].
  const StreamlineCalendar({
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

  /// A calendar to choose a range of days, with [months] months side by side.
  const StreamlineCalendar.range({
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
  final StreamlineDateRange? selectedRange;

  /// Called with the range when both ends are chosen; null disables the
  /// calendar.
  final ValueChanged<StreamlineDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen. Of a month, a quarter or a year it gets the
  /// first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months it shows, side by side, or one below the other where there
  /// isn't enough width. With months, quarters or years as [unit] they are pages
  /// of them.
  final int months;

  /// Ranges to choose by name, as "Last 7 days". They stand beside the months
  /// or in a row above them, and the one with the chosen days is marked. The
  /// default is none.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  final bool _range;

  /// Its style, over [StreamlineThemeData.calendarStyle]. Uses
  /// `backgroundColor` for the chosen day, `foregroundColor`, `textStyle` and
  /// its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  State<StreamlineCalendar> createState() => _CalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<DateTime>(
          'selectedDate',
          selectedDate,
          defaultValue: null,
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        DiagnosticsProperty<StreamlineDateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      );
  }
}

class _CalendarState extends State<StreamlineCalendar> {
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
  void didUpdateWidget(StreamlineCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.unit != widget.unit ||
        old._range != widget._range;
    // A choice made here is already the controller's; one made by the app
    // is not.
    final bool moved;
    if (widget._range) {
      final mine = _controller.selectedRange;
      final theirs = widget.selectedRange;
      moved =
          theirs != old.selectedRange &&
          (theirs == null
              ? mine?.end != null
              : _dayOf(theirs.start) != mine?.start ||
                    _dayOf(theirs.end) != mine?.end);
    } else {
      final theirs = widget.selectedDate;
      moved =
          theirs != old.selectedDate &&
          (theirs == null
              ? _controller.selectedDate != null
              : !_controller.isSelected(theirs));
    }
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
      widget.onDateChanged?.call(day);
      return;
    }
    final r = _controller.selectedRange;
    final end = r?.end;
    if (r != null && end != null) {
      widget.onRangeChanged?.call(
        StreamlineDateRange(start: r.start, end: end),
      );
    }
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    StreamlineTheme.of(context).calendarStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final calendar = CalendarFace(
      controller: _controller,
      range: widget._range,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      autofocus: widget.autofocus,
      enabled: _enabled,
      onChanged: _changed,
    );
    final months = widget.months;
    final face = widget.namedRanges.isEmpty
        ? calendar
        : StreamlineNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: months,
            width:
                months * 7 * CalendarFace._narrowest +
                (months - 1) * CalendarFace._between,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
    if (streamlineSeated(context, StreamlineCalendar)) return face;
    return StreamlineCard(
      // The bezel's room on its own: names in a row run on up to it.
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: AppContent.own(context, face),
      ),
    );
  }
}

/// The content of a calendar over [controller], without an edge, as a
/// [StreamlineCalendar] and the date pickers show it.
class CalendarFace extends StatelessWidget {
  /// The content of a calendar over [controller].
  const CalendarFace({
    super.key,
    required this.controller,
    required this.range,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
  });

  /// The calendar's state.
  final RawCalendarController controller;

  /// Whether a range is chosen.
  final bool range;

  /// How many months it shows.
  final int months;

  /// The first day of a week; null uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it; null shows them where weeks are
  /// chosen.
  final bool? showWeekNumbers;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Called with each chosen day.
  final ValueChanged<DateTime>? onChanged;

  static const double _between = 26;

  /// The least width of a day.
  static const double _narrowest = 40;

  /// How far the days grow with the user's text size. A month is seven days
  /// wide, and a phone has no space for more.
  static const double _largest = 1.6;

  /// How many columns a month of [unit] has: a day's each, and one for the numbers
  /// of the weeks.
  static int columnsOf(RawCalendarUnit unit, bool? showWeekNumbers) =>
      switch (unit) {
        RawCalendarUnit.day => showWeekNumbers ?? false,
        RawCalendarUnit.week => showWeekNumbers ?? true,
        _ => false,
      }
      ? 8
      : 7;

  /// The size of a day at the user's text size.
  static double cellOf(BuildContext context) => math.max(
    40,
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _largest).scale(15) +
        25,
  );

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !enabled,
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: _largest,
      child: months == 1
          ? Builder(builder: (context) => _build(context, stacked: false))
          : LayoutBuilder(
              builder: (context, box) => _build(
                context,
                stacked:
                    box.maxWidth <
                    months * _narrowest * _columns + (months - 1) * _between,
              ),
            ),
    ),
  );

  int get _columns => columnsOf(controller.unit, showWeekNumbers);

  Widget _build(BuildContext context, {required bool stacked}) {
    final m = Metal.of(context);
    final type = m.theme.textTheme;
    final locale = Localizations.maybeLocaleOf(context);
    final cell = cellOf(context);
    final weekday = type.overline.copyWith(letterSpacing: 0.8);
    return ConstrainedBox(
      constraints: BoxConstraints(
        // On a phone as wide as the page.
        maxWidth: MediaQuery.sizeOf(context).width < 480
            ? double.infinity
            : stacked
            ? cell * _columns
            : months * cell * _columns + (months - 1) * _between,
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        minDayWidth: math.min(cell, _narrowest),
        firstWeekday: firstWeekday,
        showWeekNumbers: _columns == 8,
        // Two months side by side would each print the other's days. A week is
        // chosen whole.
        showOutsideDays: months == 1 || controller.unit == RawCalendarUnit.week,
        headerBuilder: (context, header) {
          final i = header.index;
          final name = Text(
            header.label,
            style: enabled
                ? type.heading
                : type.heading.copyWith(color: m.colors.inkSoft),
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: switch (header.zoomOut) {
                    final zoomOut? when enabled => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StreamlineButton.text(
                        small: true,
                        onPressed: zoomOut,
                        // In its own case, not in a button's capitals.
                        child: DefaultTextStyle.merge(child: name),
                      ),
                    ),
                    _ => Padding(
                      padding: const EdgeInsetsDirectional.only(start: 10),
                      child: name,
                    ),
                  },
                ),
                // Months side by side share one pair of keys: back on the
                // first, on on the last. One between them keeps a key's
                // height, so the weeks stand level. Stacked, the first has
                // both.
                if (!stacked && i > 0 && i < months - 1)
                  const Visibility(
                    visible: false,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: Align(
                      widthFactor: 0,
                      heightFactor: 1,
                      child: StreamlineIconButton(
                        small: true,
                        onPressed: null,
                        semanticLabel: '',
                        icon: StreamlineIcon(StreamlineIcons.chevronEnd),
                      ),
                    ),
                  ),
                if (i <= 0)
                  StreamlineIconButton(
                    small: true,
                    onPressed: enabled ? header.previous : null,
                    semanticLabel: header.previousLabel,
                    icon: const StreamlineIcon(StreamlineIcons.chevronStart),
                  ),
                if (stacked ? i <= 0 : i >= months - 1)
                  StreamlineIconButton(
                    small: true,
                    onPressed: enabled ? header.next : null,
                    semanticLabel: header.nextLabel,
                    icon: const StreamlineIcon(StreamlineIcons.chevronEnd),
                  ),
              ],
            ),
          );
        },
        weekdayBuilder: (context, day, label) {
          final shown = type.caps(label, locale);
          return SizedBox(
            height: 30,
            child: StreamlinePaint(
              painter: _WeekRule(m),
              child: Center(
                child: Text(
                  shown,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  // Some languages' weekdays fill their column already.
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: streamlineScriptStyle(weekday, shown),
                ),
              ),
            ),
          );
        },
        monthsBuilder: (context, list) => stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: list,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _between,
                children: [for (final month in list) Expanded(child: month)],
              ),
        weekNumberBuilder: (context, number, label) => SizedBox(
          height: cell,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: type.label.copyWith(
                color: m.colors.inkSoft,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        weekBuilder: (context, week, states, days) => _Key(
          day: week,
          states: states,
          height: cell,
          rod: cell - 4,
          isLong: true,
          children: [days],
          builder: (context, _) => const SizedBox.expand(),
        ),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.week => SizedBox(
            height: cell,
            child: Center(
              child: SizedBox.square(
                dimension: cell - 4,
                child: _Figure(day: day, on: day.isChosen ? 1 : 0),
              ),
            ),
          ),
          RawCalendarUnit.day => _Key(
            day: day,
            states: states,
            height: cell,
            rod: cell - 4,
            builder: (context, on) => _Figure(day: day, on: on),
          ),
          // Where the page is as high as that of the days, it keeps its own
          // height.
          _ => Center(
            heightFactor: 1,
            child: _Key(
              day: day,
              states: states,
              height: cell + 12,
              rod: cell + 4,
              isLong: true,
              builder: (context, on) => _Figure(day: day, on: on),
            ),
          ),
        },
      ),
    );
  }
}

/// The line below the weekdays.
class _WeekRule extends CustomPainter {
  _WeekRule(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.groove(c, Offset(0, s.height - 3), s.width);

  @override
  bool shouldRepaint(_WeekRule old) => old.m != m;
}

/// The key of a day, a week, a month, a quarter or a year. It stays down when
/// chosen.
class _Key extends StatelessWidget {
  const _Key({
    required this.day,
    required this.states,
    required this.height,
    required this.rod,
    required this.builder,
    this.isLong = false,
    this.children = const [],
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;

  /// The height of its row.
  final double height;

  /// The height of the key.
  final double rod;

  /// Whether the key fills its cell; otherwise it is round.
  final bool isLong;

  /// What the key has on it, by how far it is down, 0 to 1.
  final Widget Function(BuildContext context, double on) builder;

  /// What lies over the key.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final isWeek = day.unit == RawCalendarUnit.week;
    final run = day.inBand && day.inRange;
    final preview = day.inPreview && !day.inRange;
    final base = _Figure.baseOf(m, day);
    final key = MetalPart(
      // A day that cannot be chosen still shows the keyboard on it.
      states: day.enabled
          ? states
          : {if (states.contains(WidgetState.focused)) WidgetState.focused},
      reactive: day.enabled,
      on: day.isChosen ? 1 : 0,
      onDuration: const Duration(milliseconds: 200),
      onCurve: Curves.easeOutCubic,
      travel: (v) => 1.2 * v.press + 1.4 * v.on.clamp(0.0, 1.0),
      paint: (cv, s, v) {
        final face = m.end(Offset.zero & s);
        final t = v.on.clamp(0.0, 1.0);
        if (t < 1) {
          m.flush(cv, face, v, ground: run ? m.colors.neutral : null);
        }
        if (t <= 0) return;
        if (t < 1) {
          cv.saveLayer(
            face.outerRect.inflate(14),
            Paint()..color = Color.fromRGBO(0, 0, 0, t),
          );
        }
        final seat = m.frame(cv, face, 3, true, focus: v.focus);
        m.catalin(cv, seat, base, v, latch: 1.8 * t);
        if (t < 1) cv.restore();
      },
      builder: (context, v) => builder(context, v.on.clamp(0.0, 1.0)),
    );
    // The space on both sides of a long key.
    final inset = isWeek ? 2.0 : 4.0;
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (run || preview)
            Positioned.fill(
              child: StreamlinePaint(
                painter: _Run(
                  m: m,
                  // It begins and ends at the middle of the span's end keys,
                  // and rounds off at each end of a week.
                  start: day.isRangeStart
                      ? _RunEdge.middle
                      : day.isRowStart || isWeek
                      ? _RunEdge.round
                      : _RunEdge.on,
                  end: day.isRangeEnd || day.isPreviewEnd
                      ? _RunEdge.middle
                      : day.isRowEnd || isWeek
                      ? _RunEdge.round
                      : _RunEdge.on,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                  size: rod,
                  inset: isLong ? inset : null,
                  preview: preview,
                ),
              ),
            ),
          if (isLong)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: SizedBox(width: double.infinity, height: rod, child: key),
            )
          else
            // Round, and as wide as its column where that is narrower.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: rod, maxHeight: rod),
              child: AspectRatio(aspectRatio: 1, child: key),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// The number or the name of a day, a month, a quarter or a year. Today has a
/// light under it.
class _Figure extends StatelessWidget {
  const _Figure({required this.day, required this.on});

  final RawCalendarDayDetails day;

  /// How far its key is down, 0 to 1.
  final double on;

  /// The colour of the key of [day] when it is chosen. Off, it is drained as any
  /// part is, but the keyboard's lamp round it is not.
  static Color baseOf(Metal m, RawCalendarDayDetails day) => day.enabled
      ? m.colors.accent
      : m.night
      ? _drained(m.colors.accent, true)
      : Color.lerp(_drained(m.colors.accent, false), m.enamel, 0.2)!;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final run = day.inBand && day.inRange;
    final ink = !day.enabled
        ? withA(c.inkSoft, 0.62)
        : run
        ? c.onNeutral
        : day.inMonth
        ? c.ink
        : c.inkSoft;
    final base = baseOf(m, day);
    final onKey = day.enabled
        ? c.onAccent
        : m.night
        ? Color.lerp(c.ink, base, 0.1)!
        : Color.lerp(c.onAccent, base, 0.1)!;
    return Stack(
      alignment: Alignment.center,
      children: [
        // Over its lamp, inside the key's rim once the key is there.
        Transform.translate(
          offset: Offset(0, day.isToday ? -3 * on : 0),
          child: Text(
            day.label,
            maxLines: 1,
            softWrap: false,
            style: m.theme.textTheme.body.copyWith(
              fontSize: 15,
              height: 1.2,
              fontWeight: day.isChosen || day.isToday
                  ? FontWeight.w600
                  : FontWeight.w400,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: RawPalette.lerpForeground(
                ink,
                onKey,
                on,
                onA: run ? c.neutral : base.withValues(alpha: 0),
                onB: base,
                page: m.enamel,
              ),
            ),
          ),
        ),
        if (day.isToday)
          Positioned.fill(
            child: StreamlinePaint(painter: _TodayLamp(m, day.enabled, on)),
          ),
      ],
    );
  }
}

// [c] as a part that takes no input shows it.
Color _drained(Color c, bool night) {
  final k = unlit(night ? 0.58 : 0.84);
  double channel(int row) =>
      (c.r * k[row] + c.g * k[row + 1] + c.b * k[row + 2]).clamp(0.0, 1.0);
  return Color.from(
    alpha: 1,
    red: channel(0),
    green: channel(5),
    blue: channel(10),
  );
}

/// The light under today's number.
class _TodayLamp extends CustomPainter {
  _TodayLamp(this.m, this.enabled, this.chosen);

  final Metal m;
  final bool enabled;

  /// How far the day is chosen, 0 to 1.
  final double chosen;

  @override
  void paint(Canvas c, Size s) => m.jewel(
    c,
    Offset(s.width / 2, s.height * (0.83 - 0.07 * chosen)),
    2.3,
    enabled ? 1 : 0,
    color: m.night ? m.colors.lit : m.colors.lamp,
  );

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_TodayLamp old) =>
      old.m != m || old.enabled != enabled || old.chosen != chosen;
}

enum _RunEdge {
  /// The range goes on into the next day.
  on,

  /// It has a round end at the end of a week.
  round,

  /// It ends behind the chosen day.
  middle,
}

/// The background of a range behind one day. While the end isn't chosen yet, it
/// shows which days the range would take.
class _Run extends CustomPainter {
  _Run({
    required this.m,
    required this.start,
    required this.end,
    required this.rtl,
    required this.size,
    this.inset,
    required this.preview,
  });

  final Metal m;
  final _RunEdge start;
  final _RunEdge end;
  final bool rtl;
  final double size;

  /// The space on both sides of a long key; null for a round one.
  final double? inset;
  final bool preview;

  double _edge(_RunEdge e, double width, double size) => switch (e) {
    // Past the day, out of sight.
    _RunEdge.on => -size,
    _RunEdge.round => inset ?? math.max(0, (width - size) / 2),
    _RunEdge.middle => inset ?? width / 2 - size / 2,
  };

  @override
  void paint(Canvas c, Size s) {
    final size = inset == null ? math.min(this.size, s.width) : this.size;
    final (left, right) = rtl ? (end, start) : (start, end);
    final r = m.end(
      Rect.fromLTRB(
        _edge(left, s.width, size),
        (s.height - size) / 2,
        s.width - _edge(right, s.width, size),
        (s.height + size) / 2,
      ),
    );
    c
      ..save()
      // Neighbours meet at the same pixel: no seam, no gap.
      ..clipRect(Offset.zero & s, doAntiAlias: false);
    if (preview) {
      final ground = m.enamel;
      final dark = ground.computeLuminance() < 0.2;
      c.rrect(r, Ink(darken(ground, dark ? 0.24 : 0.1)));
      innerShadowAll(
        c,
        r,
        2,
        Color.fromRGBO(0, 0, 0, dark ? 0.6 : 0.26),
        dy: 1.6,
      );
    } else {
      final face = m.seat(c, r);
      final base = m.neutral;
      c.rrect(
        face,
        vgrad(
          face.outerRect,
          [lighten(base, 0.06), darken(base, 0.05), darken(base, 0.15)],
          const [0, 0.55, 1],
        ),
      );
      innerShadowTop(c, face, 4.5, const Color(0x52000000));
    }
    c.restore();
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Run old) =>
      old.m != m ||
      old.start != start ||
      old.end != end ||
      old.rtl != rtl ||
      old.size != size ||
      old.inset != inset ||
      old.preview != preview;
}
