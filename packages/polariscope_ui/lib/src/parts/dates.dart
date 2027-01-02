import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'named_ranges.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// The days from [start] to [end], both included.
@immutable
class PolariscopeDateRange {
  /// The days from [start] to [end].
  const PolariscopeDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is PolariscopeDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PolariscopeDateRange($start, $end)';
}

/// A time of day, with hour, minute and second.
typedef PolariscopeTimeOfDay = RawTimeOfDay;

/// A calendar to choose a day, or a range of days with
/// [PolariscopeCalendar.range].
/// With [unit] it is for whole weeks, months, quarters or years.
///
/// The arrow keys move between the days, and Page Up and Page Down between the
/// months.
///
/// {@category Inputs}
class PolariscopeCalendar extends StatefulWidget {
  /// A calendar to choose one day from [firstDate] to [lastDate].
  const PolariscopeCalendar({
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
  const PolariscopeCalendar.range({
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
  final PolariscopeDateRange? selectedRange;

  /// Called with the range when both days are chosen; null disables the
  /// calendar.
  final ValueChanged<PolariscopeDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  /// It gets the first day of a week, a month, a quarter or a year.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are side by side.
  /// With months, quarters or years as [unit] they are pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  final bool _range;

  /// Its style, over [PolariscopeThemeData.calendarStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the chosen day.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeCalendar> createState() => _CalendarState();
}

class _CalendarState extends State<PolariscopeCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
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
  void didUpdateWidget(PolariscopeCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.unit != widget.unit ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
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
        PolariscopeDateRange(start: r.start, end: r.end!),
      );
    }
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).calendarStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final numbers = _hasNumbers(widget.unit, widget.showWeekNumbers);
    final calendar = _CalendarFace(
      controller: _controller,
      range: widget._range,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      numbers: numbers,
      autofocus: widget.autofocus,
      onChanged: _changed,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : PolariscopeNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: _CalendarFace.widthOf(
              context,
              months: widget.months,
              numbers: numbers,
            ),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

bool _hasNumbers(RawCalendarUnit unit, bool? showWeekNumbers) =>
    showWeekNumbers ?? unit == RawCalendarUnit.week;

/// The calendar of a [PolariscopeCalendar] and of a
/// [PolariscopeDateTimePicker].
class _CalendarFace extends StatelessWidget {
  const _CalendarFace({
    required this.controller,
    required this.range,
    this.months = 1,
    this.firstWeekday,
    this.numbers = false,
    this.autofocus = false,
    this.onChanged,
  });

  /// The calendar's state.
  final RawCalendarController controller;

  /// Whether a range is chosen.
  final bool range;

  /// How many months it shows.
  final int months;

  /// The first day of the week; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it.
  final bool numbers;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called with each chosen day.
  final ValueChanged<DateTime>? onChanged;

  /// The size of a day at the user's text size.
  static double cellOf(BuildContext context) => math.max(
    40,
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(14) + 24,
  );

  /// The width of [months] side by side, of weeks with their [numbers] or
  /// without.
  static double widthOf(
    BuildContext context, {
    required int months,
    required bool numbers,
  }) => months * (numbers ? 8 : 7) * cellOf(context) + (months - 1) * 24;

  @override
  Widget build(BuildContext context) =>
      // A month is seven cells wide whatever the text size: past 130% the
      // figures stop growing, as Material's and Cupertino's do.
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final cell = cellOf(context);
    Widget dayOf(
      RawCalendarDayDetails day,
      Set<WidgetState> states, {
      Widget? days,
    }) => _Day(
      day: day,
      states: states,
      cell: cell,
      finished: switch (controller.selectedRange) {
        final r? => range && r.end != null && r.start != r.end,
        null => false,
      },
      days: days,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        // On a phone as wide as the page.
        maxWidth: MediaQuery.sizeOf(context).width < 480
            ? double.infinity
            : widthOf(context, months: months, numbers: numbers),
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
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _MonthName(header.label, onPressed: header.zoomOut),
                ),
              ),
              // Months side by side share one pair of arrows: back on the
              // first, on on the last.
              if (header.index == 0)
                PolariscopeIconButton(
                  flat: true,
                  small: true,
                  onPressed: header.previous,
                  semanticLabel: header.previousLabel,
                  icon: const PolariscopeIcon(PolariscopeIcons.chevronStart),
                ),
              if (months == 1) const Gap(4),
              // A middle one keeps the room of one, so that the weeks stand level.
              if (months == 1 || header.index > 0)
                Visibility(
                  visible: header.index == months - 1,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: PolariscopeIconButton(
                    flat: true,
                    small: true,
                    onPressed: header.next,
                    semanticLabel: header.nextLabel,
                    icon: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
                  ),
                ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.caption.copyWith(color: c.inkSoft),
            ),
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in list.indexed) ...[
              if (i > 0) const Gap(24),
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
              style: theme.textTheme.caption.copyWith(
                color: c.inkSoft,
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
            height: cell - 4,
            child: _DayFigure(day: day, size: cell - 4),
          ),
          // Where the page of the months is as high as that of the days, each
          // keeps its own height.
          _ => Center(heightFactor: 1, child: dayOf(day, states)),
        },
      ),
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
    final theme = PolariscopeTheme.of(context);
    final name = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ReliefText(
        label,
        style: theme.textTheme.body.copyWith(
          color: theme.colors.ink,
          fontVariations: const [FontVariation.weight(600)],
        ),
      ),
    );
    if (onPressed == null) return name;
    return RawButton(
      onPressed: onPressed,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => MouldedItem(
        states: states,
        inset: 0,
        // As high as the arrows beside it.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Center(widthFactor: 1, heightFactor: 1, child: name),
        ),
      ),
    );
  }
}

/// The figures of [day], or the name of a month, a quarter or a year, with a dot
/// for today.
class _DayFigure extends StatelessWidget {
  const _DayFigure({required this.day, required this.size});

  final RawCalendarDayDetails day;

  /// The height of its piece of plastic.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final printed = day.isChosen;
    return Stack(
      alignment: Alignment.center,
      children: [
        // The number keeps a halo of the day's plastic (of the print's ink
        // when chosen), readable over the rings.
        relieved(
          Text(day.label, maxLines: 1, softWrap: false),
          theme.textTheme.body.copyWith(
            color: !day.enabled
                ? c.inkFaint
                : printed
                ? c.onKey
                : day.inMonth
                ? c.ink
                : c.inkSoft,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontVariations: [FontVariation.weight(printed ? 620 : 480)],
          ),
        ),
        // Today: a dot printed under the number, in the words' ink (on a
        // chosen day, the print's), never a ring round the day. It keeps inside
        // the day's round piece and a range band's flat middle, clear of their
        // stressed edges.
        if (day.isToday)
          Positioned.fill(
            child: Center(
              child: Transform.translate(
                offset: Offset(0, size * 0.31),
                child: _TodayDot(
                  size: (size * 0.12).clamp(4.0, 7.0),
                  color: printed ? c.onKey : (day.enabled ? c.ink : c.inkFaint),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A day, or a week with its [days], or a month, a quarter or a year.
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.cell,
    required this.finished,
    this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final double cell;
  final bool finished;
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final isDay = day.unit == RawCalendarUnit.day;
    final printed = day.isChosen;
    final size = cell - 4;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final band =
        ((day.inRange || day.inPreview) && !(day.isRangeStart && !finished)) ||
        ((day.isRangeStart || day.isRangeEnd) && finished);
    // A whole week fills its row, and a month whose range goes on in the next
    // row has no piece of the band there.
    final showsBand =
        band &&
        (isDay ||
            !printed ||
            days == null &&
                day.isRangeStart != isEnd &&
                !(day.isRangeStart && day.isRowEnd) &&
                !(isEnd && day.isRowStart));
    final plastic = {...states, if (!day.enabled) WidgetState.disabled};
    return SizedBox(
      height: cell,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showsBand)
            Positioned.fill(
              child: _Band(
                // A span's band runs between its ends' centres.
                from: day.isRangeStart ? 0.5 : 0,
                to: isEnd ? 0.5 : 1,
                rtl: Directionality.of(context) == TextDirection.rtl,
                inset: (cell - size) / 2,
                preview: day.inPreview && !day.inRange,
              ),
            ),
          // The day is a round piece of the plastic: loaded under the
          // pointer, harder under a press, tinted while the grid holds the
          // keyboard's focus (the calendar marks the day focused then; the
          // roving day alone is not a focus), printed when chosen. A week and a
          // month are longer pieces with round ends.
          if (isDay)
            SizedBox.square(
              dimension: size,
              child: MouldedItem(
                states: plastic,
                selected: printed,
                circle: true,
                inset: 0,
                child: _DayFigure(day: day, size: size),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: days == null ? 2 : 0),
              child: SizedBox(
                width: double.infinity,
                height: size,
                child: MouldedItem(
                  states: plastic.difference(const {WidgetState.selected}),
                  selected: printed,
                  radius: roundEnd(PolariscopeTheme.of(context), size / 2),
                  nested: false,
                  inset: 0,
                  child:
                      days ??
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: _DayFigure(day: day, size: size),
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The dot below today.
class _TodayDot extends StatelessWidget {
  const _TodayDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _DotPainter(color));
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.shortestSide / 2,
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// A day's share of the strip behind a range. It is fainter while the last day
/// isn't chosen yet.
class _Band extends StatelessWidget {
  const _Band({
    required this.from,
    required this.to,
    required this.rtl,
    required this.inset,
    required this.preview,
  });

  /// Where the strip starts and ends in the day, from 0 to 1 in the reading
  /// direction.
  final double from;
  final double to;
  final bool rtl;
  final double inset;
  final bool preview;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight - 2 * inset;
      final a = rtl ? 1 - to : from;
      final b = rtl ? 1 - from : to;
      return ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: a > 0 ? a * w - h / 2 : -w,
              right: b < 1 ? (1 - b) * w - h / 2 : -w,
              top: inset,
              bottom: inset,
              child: PolariscopeSurface(
                optics: opticsOf(context),
                mould: Mould(
                  ground: groundOf(context),
                  radius: roundEnd(PolariscopeTheme.of(context), h / 2),
                  residual: preview ? 0.5 : 1,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// The field of a picker: its value or a hint, and an icon at its end.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.anchor,
    required this.enabled,
    required this.error,
    required this.glyph,
    this.text,
    this.spoken,
    this.hint,
    this.focusNode,
    this.kind,
  });

  final RawOverlayAnchor anchor;
  final bool enabled;
  final bool error;
  final PolariscopeIconData glyph;
  final String? text;
  final String? spoken;
  final String? hint;
  final FocusNode? focusNode;
  final Object? kind;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final room = fieldRoom(theme.density);
    // Its frame names it by the field's label, with the help or error as
    // its hint; the button says only its value.
    return RawButton(
      focusNode: focusNode,
      onPressed: enabled ? anchor.toggle : null,
      expanded: anchor.isOpen,
      semanticValue: spoken ?? text,
      isError: error,
      builder: (context, states, _) => FieldWindow(
        kind: kind,
        focused: focusedIn(states) || anchor.isOpen,
        enabled: enabled,
        error: error,
        minHeight: oneLineField(context),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            error ? kFieldNotchRoom : 14,
            room,
            12,
            room,
          ),
          child: Row(
            children: [
              Expanded(
                // A value is heard once, in full, as the button's value.
                child: ExcludeSemantics(
                  excluding: text != null,
                  child: ReliefText(
                    text ?? hint ?? '',
                    maxLines: text == null ? 1 : null,
                    overflow: text == null ? TextOverflow.ellipsis : null,
                    style: theme.textTheme.body.copyWith(
                      color: !enabled
                          ? c.annealedInk
                          : text == null
                          ? c.inkSoft
                          : c.ink,
                    ),
                  ),
                ),
              ),
              const Gap(8),
              PolariscopeIcon(
                glyph,
                size: 20,
                color: enabled ? c.inkSoft : c.annealedInk,
              ),
            ],
          ),
        ),
      ),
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

/// The panel that a picker opens at its field. It scrolls when it has too
/// little space.
Widget _pickerPlate(RawPopoverInfo info, Widget child, {double inset = 12}) =>
    AppContent(
      child: PolariscopeMenuSurface(
        animation: info.animation,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _widest(info),
            maxHeight: info.maxSize.height,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(inset),
            child: child,
          ),
        ),
      ),
    );

// A calendar keeps its own width (seven days, or two months of them) and
// its whole height, taking the other side of its field when it must.
const RawPopoverPlacement _placement = RawPopoverPlacement(
  gap: 6,
  align: RawPopoverAlign.start,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// A field that opens a calendar to choose a day.
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// {@category Inputs}
class PolariscopeDatePicker extends StatelessWidget {
  /// A field with [value], a day from [firstDate] to [lastDate].
  const PolariscopeDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.clearable = false,
    this.focusNode,
    this.style,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the chosen day, and with null when it is cleared; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? label;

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

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen.
  /// It gets the first day of a week, a month, a quarter or a year.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the calendar has a button that clears the day.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.datePickerStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    final isOfDays = unit == RawCalendarUnit.day;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      child: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDatePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null
              ? null
              : isOfDays
              ? words.formatMediumDate(v)
              : RawPeriodWords.of(context).dateLabel(
                  v,
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          spoken: v == null || !isOfDays ? null : words.formatFullDate(v),
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PolariscopeCalendar(
                firstDate: firstDate,
                lastDate: lastDate,
                selectedDate: v,
                unit: unit,
                currentDate: currentDate,
                firstWeekday: firstWeekday,
                showWeekNumbers: showWeekNumbers,
                selectableDayPredicate: selectableDayPredicate,
                autofocus: true,
                onDateChanged: (day) {
                  info.close();
                  change?.call(day);
                },
              ),
              if (clearable && v != null)
                PolariscopeButton.text(
                  onPressed: () {
                    info.close();
                    change?.call(null);
                  },
                  child: Text(words.clearButtonTooltip),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field that opens a calendar to choose a range of days, with a press on its
/// first day and one on its last.
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// {@category Inputs}
class PolariscopeDateRangePicker extends StatelessWidget {
  /// A field with [value], a range of days from [firstDate] to [lastDate].
  const PolariscopeDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.style,
  });

  /// The chosen range.
  final PolariscopeDateRange? value;

  /// Called with the chosen range; null disables it.
  final ValueChanged<PolariscopeDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? label;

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

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.datePickerStyle], as in
  /// [PolariscopeDatePicker.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    final isOfDays = unit == RawCalendarUnit.day;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      child: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDateRangePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null
              ? null
              : !isOfDays
              ? RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(v.start, v.end),
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                )
              : '${words.formatMediumDate(v.start)} – '
                    '${words.formatMediumDate(v.end)}',
          spoken: v == null || !isOfDays
              ? null
              : '${words.dateRangeStartLabel} ${words.formatFullDate(v.start)}'
                    '${words.listSeparator}${words.dateRangeEndLabel} '
                    '${words.formatFullDate(v.end)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          PolariscopeCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: v,
            unit: unit,
            currentDate: currentDate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            // Two months side by side where the window has room. Months,
            // quarters and years are a page by themselves.
            months:
                (isOfDays || unit == RawCalendarUnit.week) &&
                    info.maxSize.width >=
                        2 * (_hasNumbers(unit, showWeekNumbers) ? 8 : 7) * 44 +
                            24 +
                            24 +
                            (namedRanges.isEmpty
                                ? 0
                                : 4 + PolariscopeNamedRanges.room)
                ? 2
                : 1,
            namedRanges: namedRanges,
            autofocus: true,
            onRangeChanged: (r) {
              info.close();
              change?.call(r);
            },
          ),
          // As far in as the plate's corners are round, a name keeps its own.
          inset: namedRanges.isEmpty
              ? 12
              : math.max(12, PolariscopeTheme.of(context).shapes.control),
        ),
      ),
    );
  }
}

Widget _segment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required bool enabled,
}) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  final focused = focusedIn(segment.states);
  final highlight = focused
      ? c.selection.withValues(alpha: c.selection.a * 2.4)
      : null;
  final pane = Relief.maybeOf(context);
  final style = theme.textTheme.body.copyWith(
    color: !enabled
        ? c.annealedInk
        : segment.isPlaceholder
        ? c.inkSoft
        : c.ink,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  Widget words = Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
    child: ReliefText(segment.text, style: style),
  );
  if (highlight != null && pane != null) {
    words = Relief(ground: Color.alphaBlend(highlight, pane), child: words);
  }
  // Each segment takes a tap over the height a finger or a pointer needs; the
  // window gives up its own room above and below for it (_segmentWindow).
  return RawTapTargetPadding(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: highlight,
        borderRadius: BorderRadius.circular(cornerOf(theme, 6)),
      ),
      child: words,
    ),
  );
}

Widget _literal(BuildContext context, String literal, bool enabled) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  return ReliefText(
    literal,
    style: theme.textTheme.body.copyWith(
      color: enabled ? c.inkSoft : c.annealedInk,
    ),
  );
}

Widget _segmentWindow(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required bool enabled,
  required bool error,
  required PolariscopeIconData glyph,
  Object? kind,
}) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  // A segment's target reaches into the window's room above and below its
  // line, so the window stays as tall as a text field's.
  final body = theme.textTheme.body;
  final line =
      MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
      (body.height ?? 22 / 15);
  final reach = RawTapTargets.of(context).sizeOn().height;
  // A segment's own box is 2 higher than its line.
  final v = math.max(
    0.0,
    (oneLineField(context) - math.max(reach, line + 2)) / 2,
  );
  return FieldWindow(
    kind: kind,
    focused: focusedIn(states),
    typing: true,
    enabled: enabled,
    error: error,
    minHeight: oneLineField(context),
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        error ? kFieldNotchRoom : 12,
        v,
        12,
        v,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: segments,
            ),
          ),
          const Gap(8),
          PolariscopeIcon(
            glyph,
            size: 20,
            color: enabled ? c.inkSoft : c.annealedInk,
          ),
        ],
      ),
    ),
  );
}

/// A field to type a time in.
///
/// The arrow keys change the hour or the minute that has the focus.
///
/// {@category Inputs}
class PolariscopeTimeField extends StatelessWidget {
  /// A field with [value].
  const PolariscopeTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The time.
  final PolariscopeTimeOfDay? value;

  /// Called with the time when it is complete, and with null when it no longer
  /// is; null disables it.
  final ValueChanged<PolariscopeTimeOfDay?>? onChanged;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.timeFieldStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).timeFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: semanticLabel ?? label,
        frameBuilder: (context, states, segments) => _segmentWindow(
          kind: PolariscopeTimeField,
          context,
          states,
          segments,
          enabled: enabled,
          error: error,
          glyph: PolariscopeIcons.clock,
        ),
        literalBuilder: (context, literal) =>
            _literal(context, literal, enabled),
        segmentBuilder: (context, segment) =>
            _segment(context, segment, enabled: enabled),
      ),
    );
  }
}

/// A field to type a date in.
///
/// Day, month and year are in the order of the app's language.
///
/// {@category Inputs}
class PolariscopeDateField extends StatelessWidget {
  /// A field with [value].
  const PolariscopeDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.label,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The date.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when it no longer
  /// is; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.timeFieldStyle], as in
  /// [PolariscopeTimeField.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).timeFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawDateField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        semanticLabel: semanticLabel ?? label,
        frameBuilder: (context, states, segments) => _segmentWindow(
          kind: PolariscopeDateField,
          context,
          states,
          segments,
          enabled: enabled,
          error: error,
          glyph: PolariscopeIcons.calendar,
        ),
        literalBuilder: (context, literal) =>
            _literal(context, literal, enabled),
        segmentBuilder: (context, segment) =>
            _segment(context, segment, enabled: enabled),
      ),
    );
  }
}

/// A field to type a start and an end into, such as opening hours. It shows how
/// long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// PolariscopeTimeRangePicker(label: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
///
/// {@category Inputs}
class PolariscopeTimeRangePicker extends StatelessWidget {
  /// A field for the range [value].
  const PolariscopeTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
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
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, for a field without a label.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.timeFieldStyle], as
  /// [PolariscopeTimeField.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).timeFieldStyle],
    (context) =>
        RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build),
    ground: DressedGround.window,
  );

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final periods = RawPeriodWords.of(context);
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: error,
      enabled: enabled,
      child: RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: semanticLabel ?? label,
        frameBuilder: (context, states, times) => _segmentWindow(
          kind: PolariscopeTimeRangePicker,
          context,
          states,
          // On one line, or under one another where that is too long.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              times,
              if (range != null && !isWrong)
                // A screen reader hears it with the range.
                ExcludeSemantics(
                  child: Padding(
                    // Where the figures begin, on a line of its own.
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 4,
                    ),
                    child: ReliefText(
                      [
                        periods.durationLabel(range.duration),
                        if (range.endsNextDay) periods.nextDayLabel,
                      ].join(' · '),
                      style: theme.textTheme.caption.copyWith(
                        color: enabled ? c.inkSoft : c.annealedInk,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          enabled: enabled,
          error: error != null,
          glyph: PolariscopeIcons.clock,
        ),
        separatorBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _literal(context, '–', enabled),
        ),
        literalBuilder: (context, literal) =>
            _literal(context, literal, enabled),
        segmentBuilder: (context, segment) =>
            _segment(context, segment, enabled: enabled),
      ),
    );
  }
}

/// A field that opens a calendar and a time, to choose both.
///
/// The choice counts when the user presses OK. Cancel and Escape keep the old
/// one.
///
/// {@category Inputs}
class PolariscopeDateTimePicker extends StatelessWidget {
  /// A field with [value], on a day from [firstDate] to [lastDate].
  const PolariscopeDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.style,
  });

  /// The chosen day and time.
  final DateTime? value;

  /// Called with the chosen day and time; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.datePickerStyle], as in
  /// [PolariscopeDatePicker.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final v = value;
    String time(DateTime t) => words.formatTimeOfDay(
      RawTimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: h24,
    );
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      child: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDateTimePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null ? null : '${words.formatMediumDate(v)}, ${time(v)}',
          spoken: v == null ? null : '${words.formatFullDate(v)}, ${time(v)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          RawDateTimePicker(
            initialValue: v,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            selectable: selectableDayPredicate,
            onCommit: (when) {
              info.close();
              change?.call(when);
            },
            onCancel: info.close,
            // As wide as the month above the time and the keys.
            builder: (context, picker) => SizedBox(
              width: 7 * _CalendarFace.cellOf(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CalendarFace(
                    controller: picker.calendar,
                    range: false,
                    autofocus: true,
                  ),
                  const Gap(12),
                  RawTimeField(
                    value: picker.time,
                    onChanged: picker.onTimeChanged,
                    onEditingComplete: picker.commit,
                    alwaysUse24HourFormat: h24,
                    semanticLabel: words.timePickerInputHelpText,
                    frameBuilder: (context, states, segments) => _segmentWindow(
                      kind: PolariscopeDateTimePicker,
                      context,
                      states,
                      segments,
                      enabled: true,
                      error: false,
                      glyph: PolariscopeIcons.clock,
                    ),
                    literalBuilder: (context, literal) =>
                        _literal(context, literal, true),
                    segmentBuilder: (context, segment) =>
                        _segment(context, segment, enabled: true),
                  ),
                  const Gap(12),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: 8,
                    overflowSpacing: 8,
                    overflowAlignment: OverflowBarAlignment.end,
                    children: [
                      PolariscopeButton.text(
                        onPressed: picker.cancel,
                        child: Text(words.cancelButtonLabel),
                      ),
                      PolariscopeButton.primary(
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
    );
  }
}
