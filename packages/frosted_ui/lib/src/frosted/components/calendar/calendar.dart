import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corner.dart';
import '../../parts/error_field.dart';
import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/bleed.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/ink_on.dart';
import '../../parts/picker_sides.dart';
import '../../parts/shared_words.dart';
import '../../parts/cap.dart';
import '../../parts/words.dart';
import '../../parts/today_ring.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawDateRange, RawNamedDateRange;

/// A calendar on the page, with one month or several [months] side by side. The
/// selected day has a dark background, and today a ring. With [unit] it is for
/// whole weeks, months, quarters or years.
///
/// It is one Tab stop. The arrow keys move by a day, Page Up and Page Down by a
/// month, and Home and End go to the ends of the week. Enter or Space selects
/// the day.
///
/// Days outside [firstDate] and [lastDate], or refused by
/// [selectableDayPredicate], can't be selected.
///
/// ```dart
/// FrostedCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), value: due, onChanged: (d) => setState(() => due = d))
/// ```
class FrostedCalendar extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate], with [value] selected.
  const FrostedCalendar({
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.style,
    super.key,
  });

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// The selected day.
  final DateTime? value;

  /// Called with the selected day, or with the first day of the selected week,
  /// month, quarter or year.
  final ValueChanged<DateTime>? onChanged;

  /// What is selected: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// How many months are side by side; with months, quarters or years as [unit]
  /// how many pages of them.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows them where weeks are
  /// selected.
  final bool? showWeekNumbers;

  /// Whether a day between the first and the last can be selected. With another
  /// [unit] it gets the first day of each.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Its style, over [FrostedComponentThemes.calendar], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  State<FrostedCalendar> createState() => _FrostedCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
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
        ObjectFlagProperty<bool Function(DateTime day)>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      );
  }
}

class _FrostedCalendarState extends State<FrostedCalendar> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    selectedDate: widget.value,
    initialMonth: widget.value ?? widget.currentDate,
    currentDate: widget.currentDate,
    selectable: widget.selectableDayPredicate,
  );

  @override
  void didUpdateWidget(FrostedCalendar old) {
    super.didUpdateWidget(old);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.unit != widget.unit ||
        old.currentDate != widget.currentDate ||
        old.selectableDayPredicate != widget.selectableDayPredicate) {
      final previous = _controller;
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      return;
    }
    final value = widget.value;
    if (value != null && !_controller.isSelected(value)) {
      _controller.select(value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedMonths(
    controller: _controller,
    months: widget.months,
    firstWeekday: widget.firstWeekday,
    showWeekNumbers: widget.showWeekNumbers,
    onChanged: widget.onChanged == null
        ? null
        : (c) {
            final day = c.selectedDate;
            if (day != null) widget.onChanged!(day);
          },
  );
}

/// A calendar to select a range of days: the first press sets the start, and
/// the second the end. Before the second press a pale band follows the pointer
/// or the keyboard.
///
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// With [namedRanges] it also has ranges by name, as "Last 7 days", beside the
/// months, or above them where there is less space.
///
/// ```dart
/// FrostedDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2030), value: trip, onChanged: (r) => setState(() => trip = r))
/// ```
///
/// ```dart
/// FrostedDateRangePicker(
///   firstDate: DateTime(2026),
///   lastDate: DateTime.now(),
///   value: span,
///   onChanged: (r) => setState(() => span = r),
///   namedRanges: [
///     const RawNamedDateRange.today('Today'),
///     RawNamedDateRange.lastDays(7, 'Last 7 days'),
///     const RawNamedDateRange.thisMonth('This month'),
///   ],
/// )
/// ```
class FrostedDateRangePicker extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate], with [value] selected.
  const FrostedDateRangePicker({
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.months = 2,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
    this.errorText,
    super.key,
  });

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// The selected range.
  final RawDateRange? value;

  /// Called with the range: first with the start only, then with both ends.
  final ValueChanged<RawDateRange>? onChanged;

  /// What is selected: days, or whole weeks, months, quarters or years. The range
  /// is then from the first day of one to the last day of another.
  final RawCalendarUnit unit;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// How many months are side by side; one where there is less space. With months,
  /// quarters or years as [unit] they are pages of them.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows them where weeks are
  /// selected.
  final bool? showWeekNumbers;

  /// The ranges by name. The one that is the same as the selected range is
  /// marked.
  final List<RawNamedDateRange> namedRanges;

  /// The error message below it; null for none. A FrostedFormField with an
  /// error marks it too.
  final String? errorText;

  /// Its style, over [FrostedComponentThemes.calendar], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  State<FrostedDateRangePicker> createState() => _FrostedDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 2))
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

class _FrostedDateRangePickerState extends State<FrostedDateRangePicker> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    unit: widget.unit,
    selectedRange: widget.value,
    initialMonth: widget.value?.start ?? widget.currentDate,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(FrostedDateRangePicker old) {
    super.didUpdateWidget(old);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.unit != widget.unit ||
        old.currentDate != widget.currentDate ||
        (widget.value != old.value &&
            widget.value != _controller.selectedRange)) {
      final previous = _controller;
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => frostedErrorField(
    errorText: widget.errorText,
    enabled: widget.onChanged != null,
    builder: (context, wrong) =>
        frostedTintBehind(context, shown: wrong, child: _months(context)),
  );

  Widget _months(BuildContext context) => LayoutBuilder(
    builder: (context, box) => FrostedMonths(
      controller: _controller,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      months: box.maxWidth < 560 ? 1 : widget.months,
      namedRanges: widget.namedRanges,
      beside:
          box.maxWidth >=
          frostedNamedRangesRoom +
              (box.maxWidth < 560 || widget.months == 1 ? 300 : 560),
      onChanged: widget.onChanged == null
          ? null
          : (c) {
              final range = c.selectedRange;
              if (range != null) widget.onChanged!(range);
            },
    ),
  );
}

// The named ranges' column beside the months.
const double _namedWidth = 168;

/// The width for the ranges by name beside the months. For Frosted's own
/// pickers.
const double frostedNamedRangesRoom = _namedWidth + FrostedSpacing.s24;

bool _same(DateTime a, DateTime? b) =>
    b != null && a.year == b.year && a.month == b.month && a.day == b.day;

// The weekdays' row, and a week's: the touch target (the floor, 40), never
// under the source's 44 (its visual row).
const double _weekdayRow = 28;
double _weekRow(BuildContext context) =>
    math.max(44.0, FrostedBreakpoints.hitTargetOf(context));

// The header, as tall as the arrows' targets, and the 8 it keeps under the
// arrows' faces.
({double row, double gap}) _headRow(BuildContext context) {
  final row = math.max(36.0, FrostedBreakpoints.hitTargetOf(context));
  return (row: row, gap: math.max(0, FrostedSpacing.s8 - (row - 36) / 2));
}

// The row of a month, a quarter or a year, and its bead in it.
const double _periodRow = 56, _periodBead = 44;

/// The height of a [FrostedDateRangePicker] with one month. For Frosted's own
/// pickers.
({double head, double body}) frostedRangeHeight(
  BuildContext context, {
  RawCalendarUnit unit = RawCalendarUnit.day,
  bool hasNamedRanges = false,
}) {
  final (:row, :gap) = _headRow(context);
  // Their row of chips over the head, in its touch target.
  final named = hasNamedRanges
      ? math.max(
              FrostedBreakpoints.hitTargetOf(context),
              _chipHeight(context),
            ) +
            FrostedSpacing.s8
      : 0.0;
  if (unit.index > RawCalendarUnit.week.index) {
    // Their head stays over them in a low window too.
    final rows = unit == RawCalendarUnit.quarter ? 1 : 4;
    return (head: named, body: row + gap + rows * _periodRow);
  }
  return (head: named + row + gap, body: _weekdayRow + 6 * _weekRow(context));
}

// A named range's chip, as tall as a filter chip.
double _chipHeight(BuildContext context) {
  final t = context.frostedTheme;
  return frostedGrownHeight(
    context,
    t.controlHeights.atDensity(t.density).small,
    t.textTheme.labelSmall,
  );
}

// A seventh of a month's row: a day's piece of a range's band.
class _BandWidth extends InheritedWidget {
  const _BandWidth({required this.width, required super.child});

  final double width;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BandWidth>()?.width;

  @override
  bool updateShouldNotify(_BandWidth old) => old.width != width;
}

/// The months of a calendar, with their arrows, the days of the week and the
/// days. For Frosted's own pickers.
class FrostedMonths extends StatelessWidget {
  /// The months of [controller].
  const FrostedMonths({
    super.key,
    required this.controller,
    this.months = 1,
    required this.onChanged,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.beside = false,
    this.autofocus = false,
    this.headBuilder,
    this.periodRow = _periodRow,
  });

  /// The days, what is selected, and the month shown.
  final RawCalendarController controller;

  /// How many months are side by side.
  final int months;

  /// Called when the selection changes.
  final ValueChanged<RawCalendarController>? onChanged;

  /// The first day of a week; null uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it; null shows them where weeks are
  /// selected.
  final bool? showWeekNumbers;

  /// The ranges by name.
  final List<RawNamedDateRange> namedRanges;

  /// Whether [namedRanges] are beside the months instead of above them.
  final bool beside;

  /// Whether the days take the focus when they first appear.
  final bool autofocus;

  /// Builds another head over the days; null builds that of a calendar.
  final Widget Function(BuildContext context, RawCalendarHeaderDetails shown)?
  headBuilder;

  /// The height of a row of months, quarters or years.
  final double periodRow;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        ObjectFlagProperty<ValueChanged<RawCalendarController>>.has(
          'onChanged',
          onChanged,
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
      ..add(FlagProperty('beside', value: beside, ifTrue: 'beside'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DoubleProperty('periodRow', periodRow));
  }

  // Whether the numbers of the weeks are beside them.
  bool get _hasNumbers => switch (controller.unit) {
    RawCalendarUnit.day => showWeekNumbers ?? false,
    RawCalendarUnit.week => showWeekNumbers ?? true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    // The month stands straight on the page: its words take the page's ink
    // (FrostedPageForeground); the chosen day's word is the button's own.
    final t = FrostedTheme.pageOf(context);
    const cell = 38.0;
    // A day's least width is the touch target: where seven do not fit, a day
    // overhangs its seventh, centred.
    final target = FrostedBreakpoints.hitTargetOf(context);
    // In a card laid sideways six weeks share its height, down to the touch
    // target.
    final sides = FrostedPickerSides.maybeOf(context);
    final beside = this.beside && sides == null;
    final tall = _weekRow(context);
    final row =
        sides?.weekIn(context, weekdays: _weekdayRow, most: tall) ?? tall;
    // An arrow's 36 face stands in its touch target on the header's end,
    // the target growing inward.
    Widget step(
      RawGlyph glyph,
      String label,
      VoidCallback? go,
      AlignmentDirectional side,
    ) => FrostedTargetSide(
      alignment: side,
      child: FrostedPressable(
        onPressed: go,
        semanticLabel: label,
        radius: 18,
        child: SizedBox.square(
          dimension: 36,
          child: FrostedDim(
            off: go == null,
            child: FrostedGlyph(
              glyph,
              size: FrostedChromeMetrics.pickerGlyph + 2,
              color: t.colorScheme.textPrimary,
            ),
          ),
        ),
      ),
    );
    final (row: head, gap: headGap) = _headRow(context);
    // Months side by side carry one arrow each, on the outer side: the side
    // with none keeps an arrow's room empty, so each title stands over its
    // own grid's centre.
    // One that leads nowhere is dim, and stays.
    Widget header(
      String label,
      VoidCallback? previous,
      VoidCallback? next, {
      bool first = true,
      bool last = true,
      String? previousLabel,
      String? nextLabel,
      VoidCallback? zoomOut,
    }) => SizedBox(
      height: head,
      child: Row(
        children: [
          if (first)
            step(
              RawGlyph.chevronStart,
              previousLabel ??
                  RawWidgetsLocalizations.of(context).previousMonthTooltip,
              previous,
              AlignmentDirectional.centerStart,
            )
          else
            SizedBox(width: head),
          Expanded(
            child: Center(child: FrostedMonthName(label, zoomOut: zoomOut)),
          ),
          if (last)
            step(
              RawGlyph.chevronEnd,
              nextLabel ?? RawWidgetsLocalizations.of(context).nextMonthTooltip,
              next,
              AlignmentDirectional.centerEnd,
            )
          else
            SizedBox(width: head),
        ],
      ),
    );
    // In a card laid sideways, the month's name and its steps over the acts.
    Widget aside() => ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Semantics(
        header: true,
        liveRegion: true,
        child: header(
          FrostedSharedLocalizations.of(context).monthYear(controller.month),
          controller.canGoBack ? () => controller.turn(-1) : null,
          controller.canGoForward() ? () => controller.turn(1) : null,
        ),
      ),
    );
    final isPeriod = controller.unit.index > RawCalendarUnit.week.index;
    // A month stands at most 400 wide, at the start of a wider field: on a
    // desktop column its days keep together rather than spread 100 apart. On a
    // phone it is as wide as the page.
    final monthsMax = MediaQuery.sizeOf(context).width < 480
        ? double.infinity
        : months * 400.0 + (months - 1) * FrostedSpacing.s24;
    final calendar = RawCalendarDatePicker(
      controller: controller,
      months: months,
      firstWeekday:
          firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek,
      showWeekNumbers: _hasNumbers,
      autofocus: autofocus,
      // A week is selected whole, also where it is in two months.
      showOutsideDays: controller.unit == RawCalendarUnit.week,
      minDayWidth: target,
      // The behaviour gives the day chosen; the choice (a day, or a range
      // in range mode) is the controller's.
      onChanged: onChanged == null ? null : (_) => onChanged!(controller),
      dayLabel: FrostedSharedLocalizations.of(context).fullDate,
      monthLabel: FrostedSharedLocalizations.of(context).monthYear,
      weekdayLabel: RawWidgetsLocalizations.of(context).formatShortWeekday,
      monthsBuilder: (context, grids) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedSpacing.s24,
        children: [
          for (final g in grids)
            Expanded(
              child: controller.mode == RawCalendarMode.range
                  ? LayoutBuilder(
                      builder: (context, box) => _BandWidth(
                        width: box.maxWidth / (_hasNumbers ? 8 : 7),
                        child: g,
                      ),
                    )
                  : g,
            ),
        ],
      ),
      headerBuilder: (context, shown) => sides != null && !isPeriod
          ? const SizedBox.shrink()
          : headBuilder?.call(context, shown) ??
                Padding(
                  padding: EdgeInsets.only(bottom: headGap),
                  child: header(
                    shown.label,
                    shown.previous,
                    shown.next,
                    first: shown.index == 0,
                    last: shown.index == months - 1,
                    previousLabel: shown.previousLabel,
                    nextLabel: shown.nextLabel,
                    zoomOut: shown.zoomOut,
                  ),
                ),
      weekdayBuilder: (context, weekday, label) => SizedBox(
        height: _weekdayRow,
        child: Center(child: Text(label, style: t.textTheme.labelMedium)),
      ),
      weekNumberBuilder: (context, number, label) => SizedBox(
        height: row,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: t.textTheme.labelMedium.c(t.colorScheme.textTertiary),
          ),
        ),
      ),
      weekBuilder: (context, week, states, days) => Stack(
        children: [
          Positioned.fill(
            top: (row - cell) / 2,
            bottom: (row - cell) / 2,
            child: _bead(
              t,
              states,
              chosen: week.isChosen,
              band: week.inBand ? _bandOf(t, week) : null,
              radius: t.roundEnd(cell / 2),
            ),
          ),
          days,
        ],
      ),
      dayBuilder: (context, day, states) {
        if (day.unit == RawCalendarUnit.week) {
          return SizedBox(
            height: row,
            child: Center(
              child: SizedBox.square(
                dimension: cell,
                child: _figure(t, day, radius: t.roundEnd(cell / 2)),
              ),
            ),
          );
        }
        if (day.unit != RawCalendarUnit.day) {
          return _period(context, t, day, states);
        }
        final ends = day.selected || day.isRangeStart || day.isRangeEnd;
        final between = day.inRange && !ends;
        // A preview runs from the waiting start to the day the pointer (or
        // the keyboard) rests on, and ends there with a finished end's
        // shape; a preview of the start alone draws no band.
        final preview = controller.preview;
        final previewing =
            preview != null && !_same(preview.start, preview.end);
        final previewEnd = previewing && !ends && _same(day.date, preview.end);
        final lit =
            !previewEnd &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));
        // Today's figure is in the days' ink at their weight, its ring
        // marking it (as Material's today): in the ink it read bolder in
        // dark mode than the chosen day's dark word on its pill.
        final ink = ends ? t.colorScheme.onButton : t.colorScheme.textSecondary;
        Widget face = SizedBox.square(
          dimension: cell,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(cell / 2)),
            color: ends ? null : (lit ? t.glass.tint : null),
            gradients: ends ? [t.colorScheme.buttonFill] : const <Gradient>[],
            sheen: ends ? t.colorScheme.buttonSheen : null,
            // In a grid choosing is ink in place, not a raised act (law 6):
            // no drop shadow, which smudged the band beside an end.
            shadows: const <BoxShadow>[],
            child: Center(
              // In the reader's digits (Arabic's ١٨), as its name is read.
              child: Text(
                day.label,
                style: () {
                  final figure =
                      (ends
                              ? t.textTheme.labelLarge.semibold
                              : t.textTheme.labelLarge)
                          .c(ink)
                          .tabular;
                  return ends ? frostedInkWord(t, figure) : figure;
                }(),
              ),
            ),
          ),
        );
        // Today wears the one mark the date picker's days wear too.
        if (day.isToday) {
          face = FrostedTodayRing(
            chosen: ends,
            radius: t.roundEnd(cell / 2),
            onChosen: t.colorScheme.onButton,
            child: face,
          );
        }
        face = FrostedFocusRing(
          shown: states.contains(WidgetState.focused),
          radius: t.roundEnd(cell / 2),
          child: face,
        );
        face = FrostedDim(off: !day.enabled, child: face);
        // The band joining a range's ends, under the days: whole between
        // them, half under each end, paler while it is only a preview. A
        // preview's end has no face of its own to cover the band's end, so
        // the band itself ends round there, at the day's edge.
        final inPreview = previewing && day.inPreview;
        final subtle = _subtleOf(t);
        final band = between || (inPreview && !ends)
            ? (between ? subtle : t.glass.tint)
            : (day.inRange && (day.isRangeStart != day.isRangeEnd))
            ? subtle
            : inPreview
            ? t.glass.tint
            : null;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final half = day.isRangeStart && !day.isRangeEnd
            ? (rtl ? Alignment.centerLeft : Alignment.centerRight)
            : (day.isRangeEnd && !day.isRangeStart) || previewEnd
            ? (rtl ? Alignment.centerRight : Alignment.centerLeft)
            : null;
        // Where a week's row (or the month) breaks, the band runs on to the
        // cell's edge, square, as Material's range band does: one range
        // reads as one across the break. An end at its row's edge keeps its
        // half there, the range going on past it. Only the range's own ends
        // are round: the ink discs, and a preview's end.
        //
        // A day's piece is a seventh of the row, though the day may overhang
        // it, and ends on whole pixels: laid over the next day's, or with a
        // soft edge of its own, it left a darker seam across the band.
        final overhang = math.max<double>(
          0,
          (target - (_BandWidth.of(context) ?? target)) / 2,
        );
        return SizedBox(
          height: row,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (band != null)
                Positioned.fill(
                  left: overhang,
                  right: overhang,
                  top: (row - cell) / 2,
                  bottom: (row - cell) / 2,
                  child: half == null
                      ? ColoredBox(color: band, isAntiAlias: false)
                      : previewEnd
                      ? Align(
                          alignment: half,
                          child: LayoutBuilder(
                            builder: (context, box) => SizedBox(
                              key: const ValueKey('frosted-preview-end'),
                              width: box.maxWidth / 2 + cell / 2,
                              height: cell,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: band,
                                  borderRadius:
                                      BorderRadiusDirectional.horizontal(
                                        end: Radius.circular(
                                          t.roundEnd(cell / 2),
                                        ),
                                      ).resolve(Directionality.of(context)),
                                ),
                              ),
                            ),
                          ),
                        )
                      : Align(
                          alignment: half,
                          child: FractionallySizedBox(
                            widthFactor: .5,
                            heightFactor: 1,
                            child: ColoredBox(color: band, isAntiAlias: false),
                          ),
                        ),
                ),
              face,
            ],
          ),
        );
      },
    );
    final atWidest = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: monthsMax),
      child: calendar,
    );
    final shown = Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: atWidest,
    );
    if (namedRanges.isEmpty) {
      return sides?.lay(
            context,
            head: isPeriod ? null : aside(),
            days: calendar,
          ) ??
          shown;
    }
    final ranges = RawNamedDateRanges(
      controller: controller,
      months: months,
      ranges: namedRanges,
      onChanged: (_) => onChanged?.call(controller),
      dayLabel: FrostedSharedLocalizations.of(context).fullDate,
      rangeBuilder: (context, range) => _NamedRange(range, beside: beside),
      layoutBuilder: (context, ranges) => sides != null
          ? Wrap(
              spacing: FrostedChromeMetrics.filterChipGap,
              runSpacing: FrostedChromeMetrics.filterChipGap,
              children: ranges,
            )
          : _NamedRanges(beside: beside, children: ranges),
    );
    if (sides != null) {
      return sides.lay(
        context,
        head: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s8,
          children: [if (!isPeriod) aside(), ranges],
        ),
        days: calendar,
      );
    }
    return beside
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FrostedSpacing.s24,
            children: [
              SizedBox(width: _namedWidth, child: ranges),
              // At their widest in the middle of a wider panel.
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 1,
                  child: atWidest,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedSpacing.s8,
            children: [ranges, shown],
          );
  }

  // A month, a quarter or a year: a long bead in its cell.
  Widget _period(
    BuildContext context,
    FrostedThemeData t,
    RawCalendarDayDetails day,
    Set<WidgetState> states,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    // The band is half under each end, as under a day.
    final half = day.isRangeStart && !isEnd
        ? (isRtl ? Alignment.centerLeft : Alignment.centerRight)
        : isEnd && !day.isRangeStart
        ? (isRtl ? Alignment.centerRight : Alignment.centerLeft)
        : null;
    final radius = t.roundEnd(_periodBead / 2);
    return Center(
      // Where the page is as high as that of the days, it keeps its own height.
      heightFactor: 1,
      child: SizedBox(
        height: periodRow,
        child: Center(
          child: SizedBox(
            height: _periodBead,
            child: Stack(
              children: [
                if (day.inBand)
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: half ?? Alignment.center,
                      widthFactor: half == null ? 1 : .5,
                      child: ColoredBox(
                        color: _bandOf(t, day),
                        isAntiAlias: false,
                      ),
                    ),
                  ),
                Positioned.fill(
                  left: FrostedSpacing.s4,
                  right: FrostedSpacing.s4,
                  child: _bead(
                    t,
                    states,
                    chosen: day.isChosen,
                    band: day.isPreviewEnd ? _bandOf(t, day) : null,
                    radius: radius,
                    child: _figure(t, day, radius: radius),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The bead of a whole week, a month, a quarter or a year.
  static Widget _bead(
    FrostedThemeData t,
    Set<WidgetState> states, {
    required bool chosen,
    required Color? band,
    required double radius,
    Widget? child,
  }) {
    final lit =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    return FrostedFocusRing(
      shown: states.contains(WidgetState.focused),
      radius: radius,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(radius),
        color: chosen ? null : band ?? (lit ? t.glass.tint : null),
        gradients: chosen ? [t.colorScheme.buttonFill] : const [],
        sheen: chosen ? t.colorScheme.buttonSheen : null,
        shadows: const [],
        child: child ?? const SizedBox.expand(),
      ),
    );
  }

  // The number or the name of [day], with today's ring at [radius].
  static Widget _figure(
    FrostedThemeData t,
    RawCalendarDayDetails day, {
    required double radius,
  }) {
    final chosen = day.isChosen;
    final ink = chosen
        ? t.colorScheme.onButton
        : day.inMonth
        ? t.colorScheme.textSecondary
        : t.colorScheme.textTertiary;
    final style =
        (chosen ? t.textTheme.labelLarge.semibold : t.textTheme.labelLarge)
            .c(ink)
            .tabular;
    final word = Center(
      child: Text(
        day.label,
        maxLines: 1,
        softWrap: false,
        style: chosen ? frostedInkWord(t, style) : style,
      ),
    );
    return FrostedDim(
      off: !day.enabled,
      child: day.isToday
          ? FrostedTodayRing(
              chosen: chosen,
              radius: radius,
              onChosen: t.colorScheme.onButton,
              child: word,
            )
          : word,
    );
  }

  // The band of a range, or a paler one while it isn't set.
  static Color _bandOf(FrostedThemeData t, RawCalendarDayDetails day) =>
      day.inRange ? _subtleOf(t) : t.glass.tint;

  // In dark mode the accent's wash is laid twice: once, on the dark glass, it
  // read 1.13:1 and a range's run barely showed (Material's band reads 2:1 in
  // dark mode). In light mode as it is.
  static Color _subtleOf(FrostedThemeData t) => t.isDark
      ? Color.alphaBlend(t.colorScheme.accentSubtle, t.colorScheme.accentSubtle)
      : t.colorScheme.accentSubtle;
}

/// The name of the month over its days. With [zoomOut] it is a button that leads
/// to the months, or from them to the years. For Frosted's own pickers.
class FrostedMonthName extends StatelessWidget {
  /// The name [label].
  const FrostedMonthName(this.label, {super.key, this.zoomOut, this.focusNode});

  /// The name.
  final String label;

  /// Called when it is pressed; null for a name that leads nowhere.
  final VoidCallback? zoomOut;

  /// The focus of the button.
  final FocusNode? focusNode;

  /// The space on both sides of the name in the button.
  static const double inset = FrostedSpacing.s8;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('zoomOut', zoomOut))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final name = Text(
      label,
      textAlign: TextAlign.center,
      style: t.textTheme.labelLarge.c(t.colorScheme.textPrimary),
    );
    if (zoomOut == null) return name;
    return FrostedPressable(
      onPressed: zoomOut,
      focusNode: focusNode,
      radius: t.roundEnd(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 6),
        child: name,
      ),
    );
  }
}

/// The ranges by name, in a column beside the months or in a row above them
/// that scrolls.
class _NamedRanges extends StatelessWidget {
  const _NamedRanges({required this.beside, required this.children});

  final bool beside;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (beside) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    }
    // As a row of filter chips: a focus ring reaches past the line, and the
    // chips run on to the edge of the card, or a phone's screen, they are in.
    const reach = FrostedSpacing.s4;
    final across =
        FrostedPickerInset.maybeOf(context) ?? FrostedChromeMetrics.stripReach;
    return FrostedBleed(
      reach: reach,
      across: across,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: across, vertical: reach),
          child: Row(
            spacing: FrostedChromeMetrics.filterChipGap,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// A range by name: a chip above the months, or a row beside them. The selected
/// one has a lighter background.
class _NamedRange extends StatelessWidget {
  const _NamedRange(this.range, {required this.beside});

  final RawNamedDateRangeDetails range;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final on = range.selected;
    // A chip's words and the chosen line's stand on their glass, another
    // line's straight on the page.
    final t = beside && !on
        ? FrostedTheme.pageOf(context)
        : context.frostedTheme;
    final words = beside ? t.textTheme.link : t.textTheme.labelSmall;
    final height = beside
        ? frostedGrownHeight(context, 36, words)
        : _chipHeight(context);
    final corner = t.roundEnd(height / 2);
    final round = BorderRadius.circular(corner);
    return FrostedPressable(
      focusNode: range.focusNode,
      onPressed: range.onPressed,
      semanticLabel: range.label,
      selected: on,
      radius: corner,
      child: FrostedDim(
        off: range.onPressed == null,
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (!beside)
                Positioned.fill(
                  child: FrostedFade(
                    opacity: on ? 0 : 1,
                    child: FrostedGlass(
                      material: FrostedMaterial.pane,
                      radius: round,
                      ring: frostedLitEdge(t, t.colorScheme.border),
                    ),
                  ),
                ),
              Positioned.fill(
                child: FrostedFade(
                  opacity: on ? 1 : 0,
                  child: FrostedChosenPlate(radius: round),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: beside
                      ? FrostedChromeMetrics.navLinkInset
                      : FrostedChromeMetrics.filterChipInset + 2,
                ),
                child: Align(
                  alignment: beside
                      ? AlignmentDirectional.centerStart
                      : Alignment.center,
                  widthFactor: 1,
                  child: frostedText(
                    context,
                    Text(range.label),
                    on
                        ? words.semibold.c(t.colorScheme.textPrimary)
                        : words.c(t.colorScheme.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    cap: true,
                    snapped: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
