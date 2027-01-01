/// The grid of a calendar, which the calendar in the page and the pickers share.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../components/button.dart';
import '../components/icon_button.dart';
import '../components/pressable.dart';
import '../glyphs.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'controls.dart';
import 'field.dart';
import 'kit_paint.dart';
import 'period_text.dart';
import 'styled.dart';
import 'tap_band.dart';
import 'today_mark.dart';

const double _mark = MinimalChromeMetrics.control;

// The height of a day.
double _slotOf(BuildContext context) =>
    math.max(minimalTapTargetHeight(context), _mark + MinimalSpacing.s8);

/// Makes the month of a calendar below it as wide as its box, as in a sheet on a
/// phone.
class MinimalWideMonth extends InheritedWidget {
  /// Widens the month in [child].
  const MinimalWideMonth({super.key, required super.child});

  /// Whether one is around [context].
  static bool isAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalWideMonth>() != null;

  @override
  bool updateShouldNotify(MinimalWideMonth oldWidget) => false;
}

/// The days of a month or several as a grid, or the months, quarters or years that
/// [controller] selects.
class MinimalMonthGrid extends StatelessWidget {
  /// A grid that shows [controller].
  const MinimalMonthGrid({
    super.key,
    required this.controller,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    required this.onChanged,
    this.enabled = true,
    this.marksToday = true,
    this.focusNode,
    this.autofocus = false,
    this.styles = const <MinimalStyle?>[],
  });

  /// Holds what is shown and selected.
  final RawCalendarController controller;

  /// How many months, side by side where there is room.
  final int months;

  /// The first day of a week; null uses the language's.
  final int? firstWeekday;

  /// Whether the number of each week stands beside it; null as in
  /// [minimalNumbersWeeks].
  final bool? showWeekNumbers;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime> onChanged;

  /// Whether its buttons can be pressed.
  final bool enabled;

  /// Whether today has its mark.
  final bool marksToday;

  /// The focus node of the days.
  final FocusNode? focusNode;

  /// Whether the days take the focus when they first appear.
  final bool autofocus;

  /// The styles of a day; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  /// The gap between two months.
  static const double monthGap = MinimalSpacing.s32;

  /// The width of a month, with the numbers of its weeks or without.
  static double widthOf(BuildContext context, {bool numbersWeeks = false}) =>
      (numbersWeeks ? 8 : 7) * _slotOf(context);

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);

    Widget day(RawCalendarDayDetails d, Set<WidgetState> states) {
      // A month, a quarter or a year fills its column; a day has a square.
      final isDay =
          d.unit == RawCalendarUnit.day || d.unit == RawCalendarUnit.week;
      final ends = d.isRangeStart || d.isRangeEnd;
      final banded = d.inRange || d.inPreview;
      final band = d.inRange ? t.primarySubtle : t.muted;
      final marked = d.selected || (d.inRange && ends);
      // The day a waiting range's preview runs to (the pointer's or the
      // keyboard's): the band ends on the shape a finished range's end has,
      // in the band's colour, its edge in the accent.
      final previewEnd = !marked && d.isPreviewEnd && d.enabled;
      final ds = RawStyleOf(styles, {
        ...states,
        if (marked) WidgetState.selected,
        if (!d.enabled) WidgetState.disabled,
      });
      final ink =
          ds.foregroundColor ??
          (marked
              ? t.primaryForeground
              : !d.enabled || !d.inMonth
              ? t.textTertiary
              : t.foreground);
      final shape = ds.outlineOr(
        t,
        RawCorner.small,
        MinimalShapes.inset(t.shapes.small, 1),
      );
      final mark = isDay
          ? ds.boxSize(const Size.square(_mark))
          : Size(double.infinity, minimalGrownHeight(context, _mark));
      final wash = ds.resolvedOverlayColor;
      // The band's two halves, so a range's start and end hold it on one
      // side only, mirrored right to left.
      final towardStart = banded && !d.isRangeStart;
      final towardEnd = banded && !d.isRangeEnd && !d.isPreviewEnd;
      // The whole cell, so the band runs on between two days' marks (the
      // pressable around it hands its child loose constraints).
      return SizedBox(
        width: double.infinity,
        height: math.max(_slotOf(context), mark.height + MinimalSpacing.s8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (banded)
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    height: mark.height,
                    // Stretched: a childless box is only as tall as it must be.
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ColoredBox(
                            color: towardStart ? band : const Color(0x00000000),
                            // On whole pixels, so that a week's band is one
                            // piece.
                            isAntiAlias: false,
                          ),
                        ),
                        Expanded(
                          child: ColoredBox(
                            color: towardEnd ? band : const Color(0x00000000),
                            isAntiAlias: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Container(
              width: mark.width,
              height: mark.height,
              margin: isDay
                  ? null
                  : const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4),
              padding: isDay
                  ? null
                  : const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4),
              alignment: Alignment.center,
              decoration: minimalFrame(
                shape,
                fill: previewEnd
                    ? band
                    : ds.backgroundColor ?? (marked ? t.primary : null),
                side: previewEnd
                    ? minimalLineSide(t.primary, t.hairline)
                    : ds.borderSide(null, t.hairline),
                shadows: ds.lift(t, null),
              ),
              foregroundDecoration: wash == null
                  ? minimalStateLayer(
                      t,
                      shape,
                      states,
                      gapColor: minimalBackgroundColor(context),
                    )
                  : minimalFrame(shape, fill: wash),
              // The figure by its capitals, on the day's middle and level
              // along the week; today a short bar under it.
              child: minimalTodayMark(
                today: d.isToday && marksToday,
                color: ink,
                figure: minimalCapLabel(
                  Text(
                    d.label,
                    // Figures in mono, the name of a month in the words' face.
                    style: ds.text(switch (d.unit) {
                      RawCalendarUnit.month when marked => t.body.medium,
                      RawCalendarUnit.month => t.body,
                      _ when marked => t.monoValue.medium,
                      _ => t.monoValue,
                    }, ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final weekStart = firstWeekday ?? words.firstDayOfWeek;
    final numbers = minimalNumbersWeeks(
      show: showWeekNumbers,
      unit: controller.unit,
      firstWeekday: weekStart,
    );
    final width = widthOf(context, numbersWeeks: numbers);
    final small = t.mono.copyWith(fontSize: 11).c(t.mutedForeground);

    return LayoutBuilder(
      builder: (context, box) {
        final stacked =
            months > 1 &&
            box.maxWidth < months * width + (months - 1) * monthGap;
        return RawCalendarDatePicker(
          // The arrow, as over every Minimal control but a link.
          mouseCursor: SystemMouseCursors.basic,
          controller: controller,
          months: months,
          firstWeekday: weekStart,
          showWeekNumbers: numbers,
          focusNode: focusNode,
          autofocus: autofocus,
          showOutsideDays: false,
          onChanged: onChanged,
          dayLabel: (day) =>
              marksToday && _isSameDay(day, controller.currentDate)
              ? '${words.fullDate(day)}, ${words.relativeDay(0)}'
              : words.fullDate(day),
          monthLabel: words.monthYear,
          weekdayLabel: (w) => words.weekdaysShort[w - 1],
          dayBuilder: (context, d, states) => day(d, states),
          weekBuilder: _week,
          weekNumberBuilder: (context, week, label) =>
              Center(child: minimalCapLabel(Text(label, style: small))),
          weekdayBuilder: (context, weekday, label) => Padding(
            padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
            child: Text(
              words.weekdaysShort[weekday - 1],
              textAlign: TextAlign.center,
              style: small,
            ),
          ),
          headerBuilder: (context, h) => _header(
            context,
            h,
            // Every month's name stands on its grid's edge, as one month's
            // does. Both chevrons stand together after one name: the first
            // month's when the months are stacked in a narrow column (where
            // the reader starts), the last one's when they stand side by side
            // (at the row's end, as one month's chevrons do).
            chevrons: months == 1 || stacked
                ? h.index == 0
                : h.index == months - 1,
          ),
          // Side by side where they fit, a gutter between; a narrow column
          // stacks them.
          monthsBuilder: (context, grids) => Wrap(
            spacing: monthGap,
            runSpacing: MinimalSpacing.s16,
            children: [
              for (final g in grids)
                SizedBox(
                  width: MinimalWideMonth.isAround(context)
                      ? double.infinity
                      : width,
                  child: g,
                ),
            ],
          ),
        );
      },
    );
  }

  // A whole week: the highlight and the focus ring go round its seven days.
  static Widget _week(
    BuildContext context,
    RawCalendarDayDetails week,
    Set<WidgetState> states,
    Widget days,
  ) => Stack(
    alignment: Alignment.center,
    children: [
      days,
      Positioned.fill(
        child: IgnorePointer(
          child: Center(
            child: Container(
              height: _mark,
              decoration: minimalStateLayer(
                context.minimalTheme,
                MinimalShapes.inset(context.minimalTheme.shapes.small, 1),
                states,
                gapColor: minimalBackgroundColor(context),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _header(
    BuildContext context,
    RawCalendarHeaderDetails h, {
    required bool chevrons,
  }) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final showsDays =
        h.unit == RawCalendarUnit.day || h.unit == RawCalendarUnit.week;
    final name = Semantics(
      liveRegion: true,
      child: Text(h.label, style: t.body.semibold),
    );
    // At large text a long month takes a second line rather than lose its year.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _slotOf(context)),
      child: Row(
        children: [
          Expanded(
            child: h.zoomOut == null || !enabled
                ? name
                // To the months of the year, and from there to other years. Its
                // words stay on the grid's edge.
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: MinimalPressable(
                      onPressed: h.zoomOut,
                      shape: t.shapes.small,
                      outset: const EdgeInsets.symmetric(
                        horizontal: MinimalChromeMetrics.iconGap,
                        vertical: MinimalSpacing.s4,
                      ),
                      tapAlignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: MinimalSpacing.s4,
                        children: [
                          Flexible(child: name),
                          MinimalGlyph(
                            RawGlyph.dropdown,
                            size: MinimalIconSize.i14,
                            color: t.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          if (chevrons) ...[
            MinimalTapAlignment(
              // On the end keyline: the target grows toward the start.
              alignment: AlignmentDirectional.centerEnd,
              child: MinimalIconButton(
                const MinimalGlyph(RawGlyph.chevronStart),
                semanticLabel: showsDays
                    ? words.previousMonth
                    : h.previousLabel,
                size: MinimalButtonSize.small,
                onPressed: enabled ? h.turnBack : null,
              ),
            ),
            SizedBox.square(dimension: minimalArrowGap(context)),
            MinimalTapAlignment(
              // On the end keyline: the target grows toward the start.
              alignment: AlignmentDirectional.centerEnd,
              child: MinimalIconButton(
                const MinimalGlyph(RawGlyph.chevronEnd),
                semanticLabel: showsDays ? words.nextMonth : h.nextLabel,
                size: MinimalButtonSize.small,
                onPressed: enabled ? h.turnForward : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Whether [day] is what [controller] has selected, or in it.
bool minimalIsSelected(RawCalendarController controller, DateTime day) {
  final details = controller.dayOf(day, inMonth: day);
  return details.selected || details.inRange;
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
