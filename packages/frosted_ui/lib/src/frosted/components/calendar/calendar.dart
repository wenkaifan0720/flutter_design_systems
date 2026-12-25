import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/error_field.dart';
import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/ink_on.dart';
import '../../parts/picker_sides.dart';
import '../../parts/shared_words.dart';
import '../../parts/today_ring.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';

export 'package:ui_core/ui_core.dart' show RawDateRange;

/// A month (or [months] side by side) laid open on the page (shadcn's
/// Calendar, Material's CalendarDatePicker): the month's name with its
/// steps back and on, the weekdays, then the days, the chosen one on the
/// ink act and today ringed. One Tab stop for the grid; the arrows walk
/// the days (Page Up and Down the months, Home and End the week), Return
/// or Space chooses. Days outside [firstDate] to [lastDate], or that
/// [selectableDayPredicate] refuses, fade and take no press. ui_core's
/// [RawCalendarDatePicker] is the behaviour.
///
/// ```dart
/// FrostedCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027, 12, 31), value: due, onChanged: (d) => setState(() => due = d))
/// ```
class FrostedCalendar extends StatefulWidget {
  /// A calendar between [firstDate] and [lastDate], [value] chosen.
  const FrostedCalendar({
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.currentDate,
    this.months = 1,
    this.selectableDayPredicate,
    this.style,
    super.key,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? value;

  /// Called with the day chosen.
  final ValueChanged<DateTime>? onChanged;

  /// Today (the clock's, when null).
  final DateTime? currentDate;

  /// How many months stand side by side.
  final int months;

  /// Whether a day can be chosen, beyond the range.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// This part's style, over the theme's `components.calendar`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
        old.currentDate != widget.currentDate ||
        old.selectableDayPredicate != widget.selectableDayPredicate) {
      final previous = _controller;
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      return;
    }
    final value = widget.value;
    if (value != null && !_same(value, _controller.selectedDate)) {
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

  Widget _buildPart(BuildContext context) => _FrostedMonths(
    controller: _controller,
    months: widget.months,
    onChanged: widget.onChanged == null
        ? null
        : (c) {
            final day = c.selectedDate;
            if (day != null) widget.onChanged!(day);
          },
  );
}

/// A range of days chosen on an open calendar (shadcn's Calendar in range
/// mode, Material's date range picker): the first press sets the start,
/// the second the end (an earlier day starts over); between the two a band
/// of the accent's tint joins the ends, each on the ink act, and before
/// the second press the band follows the pointer or the keyboard as a
/// paler preview. Two months stand side by side by default. ui_core's
/// [RawCalendarDatePicker] (range mode) is the behaviour.
///
/// ```dart
/// FrostedDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2027, 12, 31), value: trip, onChanged: (r) => setState(() => trip = r))
/// ```
class FrostedDateRangePicker extends StatefulWidget {
  /// A range picker between [firstDate] and [lastDate], [value] chosen.
  const FrostedDateRangePicker({
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.currentDate,
    this.months = 2,
    this.style,
    this.errorText,
    super.key,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen range.
  final RawDateRange? value;

  /// Called with the range as it is chosen: first with its start alone,
  /// then whole.
  final ValueChanged<RawDateRange>? onChanged;

  /// Today (the clock's, when null).
  final DateTime? currentDate;

  /// How many months stand side by side (one on a narrow page).
  final int months;

  /// What is wrong with the dates chosen, said and drawn under it in the over text
  /// colour; null when nothing is. A FrostedFormField round it in error
  /// marks it as well.
  final String? errorText;

  /// This part's style, over the theme's `components.calendar`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
      ..add(IntProperty('months', months, defaultValue: 2));
  }
}

class _FrostedDateRangePickerState extends State<FrostedDateRangePicker> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    selectedRange: widget.value,
    initialMonth: widget.value?.start ?? widget.currentDate,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(FrostedDateRangePicker old) {
    super.didUpdateWidget(old);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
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
    builder: (context, box) => _FrostedMonths(
      controller: _controller,
      months: box.maxWidth < 560 ? 1 : widget.months,
      onChanged: widget.onChanged == null
          ? null
          : (c) {
              final range = c.selectedRange;
              if (range != null) widget.onChanged!(range);
            },
    ),
  );
}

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

/// The height of a [FrostedDateRangePicker] of one month: its head, and the
/// weekdays over six weeks. Plumbing of the pickers.
({double head, double body}) frostedRangeHeight(BuildContext context) {
  final (:row, :gap) = _headRow(context);
  return (head: row + gap, body: _weekdayRow + 6 * _weekRow(context));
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

/// The months a calendar shows, painted: the head with its steps, the
/// weekdays, the day cells for their states.
class _FrostedMonths extends StatelessWidget {
  const _FrostedMonths({
    required this.controller,
    required this.months,
    required this.onChanged,
  });

  /// The days, the chosen ones and the month shown.
  final RawCalendarController controller;

  /// How many months stand side by side.
  final int months;

  /// Called as the choice changes.
  final ValueChanged<RawCalendarController>? onChanged;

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
    Widget header(String label, VoidCallback? previous, VoidCallback? next) =>
        SizedBox(
          height: head,
          child: Row(
            children: [
              if (previous != null || months == 1)
                step(
                  RawGlyph.chevronStart,
                  RawWidgetsLocalizations.of(context).previousMonthTooltip,
                  previous,
                  AlignmentDirectional.centerStart,
                )
              else
                SizedBox(width: head),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: t.textTheme.labelLarge.c(t.colorScheme.textPrimary),
                ),
              ),
              if (next != null || months == 1)
                step(
                  RawGlyph.chevronEnd,
                  RawWidgetsLocalizations.of(context).nextMonthTooltip,
                  next,
                  AlignmentDirectional.centerEnd,
                )
              else
                SizedBox(width: head),
            ],
          ),
        );
    // A month stands at most 400 wide, at the start of a wider field: on a
    // desktop column its days keep together rather than spread 100 apart.
    const monthMax = 400.0;
    final calendar = RawCalendarDatePicker(
      controller: controller,
      months: months,
      firstWeekday: RawWidgetsLocalizations.of(context).firstDayOfWeek,
      showOutsideDays: false,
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
                      builder: (context, box) =>
                          _BandWidth(width: box.maxWidth / 7, child: g),
                    )
                  : g,
            ),
        ],
      ),
      headerBuilder: (context, shown) => sides != null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(bottom: headGap),
              child: header(shown.label, shown.previous, shown.next),
            ),
      weekdayBuilder: (context, weekday, label) => SizedBox(
        height: _weekdayRow,
        child: Center(child: Text(label, style: t.textTheme.labelMedium)),
      ),
      dayBuilder: (context, day, states) {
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
        // marking it (as Material's today): in the ink it read bolder by
        // night than the chosen day's dark word on its pill.
        final ink = ends ? t.colorScheme.onButton : t.colorScheme.textSecondary;
        Widget face = SizedBox.square(
          dimension: cell,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(cell / 2),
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
            radius: cell / 2,
            onChosen: t.colorScheme.onButton,
            child: face,
          );
        }
        face = FrostedFocusRing(
          shown: states.contains(WidgetState.focused),
          radius: cell / 2,
          child: face,
        );
        face = FrostedDim(off: !day.enabled, child: face);
        // The band joining a range's ends, under the days: whole between
        // them, half under each end, paler while it is only a preview. A
        // preview's end has no face of its own to cover the band's end, so
        // the band itself ends round there, at the day's edge.
        final inPreview = previewing && day.inPreview;
        // By night the accent's wash is laid twice: once, on the night
        // glass, it read 1.13:1 and a range's run barely showed (Material's
        // band reads 2:1 by night). By day as it is.
        final subtle = t.isDark
            ? Color.alphaBlend(
                t.colorScheme.accentSubtle,
                t.colorScheme.accentSubtle,
              )
            : t.colorScheme.accentSubtle;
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
                                      const BorderRadiusDirectional.horizontal(
                                        end: Radius.circular(cell / 2),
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
    if (sides != null) {
      return sides.lay(
        context,
        head: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Semantics(
            header: true,
            liveRegion: true,
            child: header(
              FrostedSharedLocalizations.of(context)
                  .monthYear(controller.month),
              controller.canGoBack ? () => controller.turn(-1) : null,
              controller.canGoForward() ? () => controller.turn(1) : null,
            ),
          ),
        ),
        days: calendar,
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: months * monthMax + (months - 1) * FrostedSpacing.s24,
        ),
        child: calendar,
      ),
    );
  }
}
