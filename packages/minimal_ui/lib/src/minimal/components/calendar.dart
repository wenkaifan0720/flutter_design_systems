/// A calendar in the page, and a field for a range of days.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/today_mark.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import 'button.dart';
import 'chip.dart';
import 'form_field.dart';
import 'icon_button.dart';
import 'pressable.dart';

// A range of days is ui_core's, exported with the picker so a screen names
// it without a Material import.
export 'package:ui_core/ui_core.dart' show RawDateRange, RawNamedDateRange;

const double _mark = MinimalChromeMetrics.control;

/// The height of a day.
double _slotOf(BuildContext context) =>
    math.max(minimalTapTargetHeight(context), _mark + MinimalSpacing.s8);

/// The width of a month.
double _monthWidthOf(BuildContext context) => 7 * _slotOf(context);

/// The gap between two months.
const double _monthGap = MinimalSpacing.s32;

// The list of ranges with a name beside the months.
const double _namedWidth = 152;

/// Makes the month of a calendar below it as wide as its box, as in a sheet on a
/// phone. Not exported.
class MinimalWideMonth extends InheritedWidget {
  /// Widens the month in [child].
  const MinimalWideMonth({super.key, required super.child});

  static bool _isAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalWideMonth>() != null;

  @override
  bool updateShouldNotify(MinimalWideMonth oldWidget) => false;
}

/// The months as grids of days.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.controller,
    required this.months,
    required this.firstWeekday,
    required this.onChanged,
    this.autofocus = false,
    this.styles = const <MinimalStyle?>[],
  });

  final RawCalendarController controller;
  final int months;

  /// The first day of a week; null uses the language's.
  final int? firstWeekday;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime> onChanged;
  final bool autofocus;

  /// The styles of a day; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    String month(DateTime m) => words.monthYear(m);

    Widget day(RawCalendarDayDetails d, Set<WidgetState> states) {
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
      final mark = ds.boxSize(const Size.square(_mark));
      final wash = ds.resolvedOverlayColor;
      // The band's two halves, so a range's start and end hold it on one
      // side only, mirrored right to left.
      final towardStart = banded && !d.isRangeStart;
      final towardEnd = banded && !d.isRangeEnd && !d.isPreviewEnd;
      // The whole cell, so the band runs on between two days' marks (the
      // pressable around it hands its child loose constraints).
      return SizedBox(
        width: double.infinity,
        height: _slotOf(context),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (banded)
              Positioned.fill(
                top: (_slotOf(context) - mark.height) / 2,
                bottom: (_slotOf(context) - mark.height) / 2,
                // Stretched: a childless box is only as tall as it must be.
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ColoredBox(
                        color: towardStart ? band : const Color(0x00000000),
                        // On whole pixels, so that a week's band is one piece.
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
            Container(
              width: mark.width,
              height: mark.height,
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
                today: d.isToday,
                color: ink,
                figure: minimalCapLabel(
                  Text(
                    d.label,
                    style: ds.text(
                      marked ? t.monoValue.medium : t.monoValue,
                      ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) => _calendar(
        context,
        day,
        month,
        words,
        t,
        stacked:
            months > 1 &&
            box.maxWidth <
                months * _monthWidthOf(context) + (months - 1) * _monthGap,
      ),
    );
  }

  Widget _calendar(
    BuildContext context,
    Widget Function(RawCalendarDayDetails, Set<WidgetState>) day,
    String Function(DateTime) month,
    MinimalLocalizations words,
    MinimalThemeData t, {
    required bool stacked,
  }) {
    return RawCalendarDatePicker(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      controller: controller,
      months: months,
      firstWeekday: firstWeekday ?? words.firstDayOfWeek,
      autofocus: autofocus,
      showOutsideDays: false,
      onChanged: onChanged,
      dayLabel: words.fullDate,
      monthLabel: month,
      weekdayLabel: (w) => words.weekdaysShort[w - 1],
      dayBuilder: (context, d, states) => day(d, states),
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
        child: Text(
          words.weekdaysShort[weekday - 1],
          textAlign: TextAlign.center,
          style: t.mono.copyWith(fontSize: 11).c(t.mutedForeground),
        ),
      ),
      headerBuilder: (context, h) {
        final index =
            (h.month.year - controller.month.year) * 12 +
            h.month.month -
            controller.month.month;
        // Every month's name stands on its grid's edge, as one month's
        // does. Both chevrons stand together after one name: the first
        // month's when the months are stacked in a narrow column (where
        // the reader starts), the last one's when they stand side by side
        // (at the row's end, as one month's chevrons do).
        final chevrons = months == 1 || stacked
            ? index == 0
            : index == months - 1;
        // At large text a long month takes a second line rather than lose its
        // year.
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: _slotOf(context)),
          child: Row(
            children: [
              Expanded(child: Text(h.label, style: t.body.semibold)),
              if (chevrons) ...[
                // The grid hands the month before to the first header and
                // the month after to the last; the header that carries both
                // turns the other way itself.
                MinimalTapAlignment(
                  // On the end keyline: the target grows toward the start.
                  alignment: AlignmentDirectional.centerEnd,
                  child: MinimalIconButton(
                    const MinimalGlyph(RawGlyph.chevronStart),
                    semanticLabel: words.previousMonth,
                    size: MinimalButtonSize.small,
                    onPressed:
                        h.previous ??
                        (controller.canGoBack
                            ? () => controller.turn(-1)
                            : null),
                  ),
                ),
                SizedBox.square(dimension: minimalArrowGap(context)),
                MinimalTapAlignment(
                  // On the end keyline: the target grows toward the start.
                  alignment: AlignmentDirectional.centerEnd,
                  child: MinimalIconButton(
                    const MinimalGlyph(RawGlyph.chevronEnd),
                    semanticLabel: words.nextMonth,
                    size: MinimalButtonSize.small,
                    onPressed:
                        h.next ??
                        (controller.canGoForward(months)
                            ? () => controller.turn(1)
                            : null),
                  ),
                ),
              ],
            ],
          ),
        );
      },
      // Side by side where they fit, a gutter between; a narrow column
      // stacks them.
      monthsBuilder: (context, grids) => Wrap(
        spacing: _monthGap,
        runSpacing: MinimalSpacing.s16,
        children: [
          for (final g in grids)
            SizedBox(
              width: MinimalWideMonth._isAround(context)
                  ? double.infinity
                  : _monthWidthOf(context),
              child: g,
            ),
        ],
      ),
    );
  }

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// A calendar in the page for choosing a day. For a form row that opens one,
/// use a [MinimalDatePicker]; for a range of days, a [MinimalDateRangePicker].
///
/// It is one Tab stop; the arrow keys move by a day or a week, Page Up and Page
/// Down by a month.
///
/// ```dart
/// MinimalCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), value: day, onChanged: setDay)
/// ```
class MinimalCalendar extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate].
  const MinimalCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.currentDate,
    this.months = 1,
    this.firstWeekday,
    this.selectable,
    this.style,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? value;

  /// Called with the day that is chosen; null only shows the days.
  final ValueChanged<DateTime>? onChanged;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// How many months it shows, side by side where there is room.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses the language's.
  final int? firstWeekday;

  /// Which days between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// The style of its days, over [MinimalComponentThemes.calendar];
  /// [WidgetState.selected] is the chosen one. `padding` is the space around
  /// the grid.
  ///
  /// Doesn't use `iconSize` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalCalendar> createState() => _MinimalCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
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
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalCalendarState extends State<MinimalCalendar> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectedDate: widget.value,
    currentDate: widget.currentDate,
    selectable: widget.onChanged == null ? (_) => false : widget.selectable,
  );

  @override
  void didUpdateWidget(MinimalCalendar old) {
    super.didUpdateWidget(old);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.selectable != widget.selectable ||
        (old.onChanged == null) != (widget.onChanged == null)) {
      _controller.dispose();
      _controller = _make();
      return;
    }
    final v = widget.value;
    if (v == null) {
      if (_controller.selectedDate != null) _controller.clear();
    } else if (_controller.selectedDate == null ||
        !_Grid._same(_controller.selectedDate!, v)) {
      _controller.select(v);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final styles = [widget.style, context.minimalTheme.components.calendar];
    final room = RawStyleOf(styles, const {}).paddingIn(context);
    final grid = _Grid(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      styles: styles,
      onChanged: (_) {
        final day = _controller.selectedDate;
        if (day != null) widget.onChanged?.call(day);
      },
    );
    return room == null ? grid : Padding(padding: room, child: grid);
  }
}

/// A field that shows a range of days, such as a stay, and opens a calendar to
/// choose it: the first press is the start, the second the end.
///
/// ```dart
/// MinimalDateRangePicker(labelText: 'Stay', firstDate: DateTime(2026), lastDate: DateTime(2030), value: stay, onChanged: setStay)
/// ```
class MinimalDateRangePicker extends StatefulWidget {
  /// A field for a range from [firstDate] to [lastDate].
  const MinimalDateRangePicker({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.currentDate,
    this.firstWeekday,
    this.selectable,
    this.namedRanges = const [],
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen range; null shows [hintText].
  final RawDateRange? value;

  /// Called with the range when its end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The label above it, also the name for a screen reader.
  final String? labelText;

  /// Shown while [value] is null; [MinimalLocalizations.choose] when null.
  final String? hintText;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses the language's.
  final int? firstWeekday;

  /// Which days between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// Ranges that can be chosen by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// Its style, over [MinimalComponentThemes.dateRangePicker]. The calendar
  /// uses [MinimalComponentThemes.calendar] instead.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the range is wrong: the border is red, without an error text.
  final bool invalid;

  @override
  State<MinimalDateRangePicker> createState() => _MinimalDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _MinimalDateRangePickerState extends State<MinimalDateRangePicker> {
  RawCalendarController _make() {
    final v = widget.value;
    return RawCalendarController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      mode: RawCalendarMode.range,
      selectedRange: v,
      currentDate: widget.currentDate,
      selectable: widget.selectable,
    );
  }

  RawCalendarController? _open;

  @override
  void dispose() {
    _open?.dispose();
    super.dispose();
  }

  // Both days as a [MinimalDatePicker]'s field writes one, in the language's
  // own order; a year they share is written once, with the last day.
  static String _range(RawWidgetsLocalizations words, RawDateRange r) {
    final end = r.end ?? r.start;
    final first = r.start.year == end.year
        ? words.formatShortMonthDay(r.start)
        : words.formatMediumDate(r.start);
    return '$first – ${words.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final enabled = widget.onChanged != null;
    final value = widget.value;
    final label = widget.labelText;
    final text = value == null
        ? (widget.hintText ?? words.choose)
        : _range(RawWidgetsLocalizations.of(context), value);
    final wrong =
        widget.invalid ||
        widget.errorText != null ||
        MinimalFieldErrorScope.of(context);

    final overlay = RawPopover(
      semanticLabel: label,
      // The calendar keeps its own width under a wide field, and opens where
      // its whole month fits: below while below holds it, else above; it
      // shrinks and scrolls only where neither side does.
      placement: const RawPopoverPlacement(
        gap: MinimalSpacing.s4,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      onOpenChanged: (open) {
        if (!open) {
          final c = _open;
          WidgetsBinding.instance.addPostFrameCallback((_) => c?.dispose());
          _open = null;
        }
      },
      anchorBuilder: (context, anchor) {
        final so = RawStyleOf(
          [widget.style, t.components.dateRangePicker],
          minimalStates(enabled: enabled, focused: anchor.isOpen, error: wrong),
        );
        final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
        return RawOpener(
          isOpen: anchor.isOpen,
          child: MinimalPressable(
            onPressed: enabled ? anchor.toggle : null,
            enabled: enabled,
            shape: shape,
            style: so.press,
            invalid: wrong,
            semanticLabel: label == null ? text : '$label, $text',
            child: Container(
              // As tall as every field, grown with its words.
              height: so
                  .boxSize(
                    Size(
                      0,
                      minimalGrownHeight(
                        context,
                        t.density.height(MinimalChromeMetrics.control),
                      ),
                    ),
                  )
                  .height,
              padding:
                  so.paddingIn(context) ??
                  const EdgeInsets.symmetric(
                    horizontal: MinimalFieldMetrics.inset,
                  ),
              decoration: minimalFrame(
                shape,
                fill: so.backgroundColor ?? (enabled ? t.card : t.sunken),
                // In error the border keeps the destructive colour, open
                // or not, as a text field's does while it is focused.
                side: so.borderSide(
                  wrong
                      ? t.destructive
                      : anchor.isOpen
                      ? t.ring
                      : t.border,
                  t.borderWidth,
                ),
                shadows: so.lift(t, null),
              ),
              child: Row(
                children: [
                  MinimalIcon(
                    LucideIcons.calendarRange,
                    size: so.iconSize ?? MinimalIconSize.i16,
                    color: so.iconColor ?? t.textTertiary,
                  ),
                  const SizedBox.square(dimension: MinimalSpacing.s8),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        text,
                        // The dates are figures, in mono; the prompt is words,
                        // in every field's placeholder face.
                        style: so.text(
                          value == null ? t.body : t.monoValue,
                          so.foregroundColor ??
                              (value == null
                                  ? t.mutedForeground
                                  : t.foreground),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  MinimalGlyph(
                    RawGlyph.dropdown,
                    size: so.iconSize ?? MinimalIconSize.i16,
                    color: so.iconColor ?? t.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      overlayBuilder: (context, info) {
        final controller = _open ??= _make();
        void take() {
          final r = controller.selectedRange;
          if (r != null && r.isComplete) {
            widget.onChanged?.call(r);
            info.close();
          }
        }

        final ranges = widget.namedRanges;
        final room = info.maxSize.width - 2 * MinimalSpacing.s16;
        final month = _monthWidthOf(context);
        final list = ranges.isEmpty ? 0.0 : _namedWidth + MinimalSpacing.s16;
        final months = room >= 2 * month + _monthGap + list ? 2 : 1;
        final grid = _Grid(
          controller: controller,
          months: months,
          firstWeekday: widget.firstWeekday,
          autofocus: true,
          styles: [t.components.calendar],
          onChanged: (_) => take(),
        );
        return minimalKitPresence(
          context,
          info,
          MinimalKitPanel(
            padding: const EdgeInsets.all(MinimalSpacing.s8),
            maxHeight: info.maxSize.height,
            child: SingleChildScrollView(
              primary: false,
              child: ranges.isEmpty
                  ? grid
                  : _NamedRanges(
                      controller: controller,
                      ranges: ranges,
                      months: months,
                      width: months * month + (months - 1) * _monthGap,
                      beside: room >= month + list,
                      firstWeekday: widget.firstWeekday,
                      onChanged: take,
                      grid: grid,
                    ),
            ),
          ),
        );
      },
    );

    final field = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          ExcludeSemantics(
            child: Text(label, style: t.caption.medium.c(t.foreground)),
          ),
          const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
        ],
        // At a finger the field stands in a band as tall as the floor.
        MinimalTapBand(child: overlay),
      ],
    );
    final errorText = widget.errorText;
    if (errorText == null) return field;
    // The message under the field, as a form field prints it.
    return MinimalFormField(
      errorText: errorText,
      enabled: enabled,
      child: field,
    );
  }
}

/// The named ranges, beside the calendar or above it.
class _NamedRanges extends StatelessWidget {
  const _NamedRanges({
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.beside,
    required this.firstWeekday,
    required this.onChanged,
    required this.grid,
  });

  final RawCalendarController controller;
  final List<RawNamedDateRange> ranges;
  final int months;

  /// The width of the months.
  final double width;
  final bool beside;
  final int? firstWeekday;
  final VoidCallback onChanged;
  final Widget grid;

  @override
  Widget build(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    final list = RawNamedDateRanges(
      controller: controller,
      months: months,
      ranges: ranges,
      firstWeekday: firstWeekday ?? words.firstDayOfWeek,
      dayLabel: words.fullDate,
      onChanged: (_) => onChanged(),
      direction: beside ? Axis.vertical : Axis.horizontal,
      spacing: beside ? 0 : MinimalSpacing.s8,
      rangeBuilder: beside ? _row : _chip,
    );
    return beside
        ? Row(
            mainAxisSize: MainAxisSize.min,
            // The first name on the line of the month's.
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: MinimalSpacing.s16,
            children: [
              // Long names, or large ones, take some of the months' room.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: _namedWidth,
                  maxWidth: 1.5 * _namedWidth,
                ),
                child: list,
              ),
              Flexible(
                child: SizedBox(width: width, child: grid),
              ),
            ],
          )
        : SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s4,
              children: [list, grid],
            ),
          );
  }

  Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawTapTargetPadding(
        child: RawButton(
          focusNode: range.focusNode,
          onPressed: range.onPressed,
          selected: range.selected,
          semanticSelected: range.selected,
          mouseCursor: SystemMouseCursors.basic,
          builder: (context, states, _) => MinimalKitRow(
            states: states,
            label: Text(range.label),
            checked: range.selected,
            choosing: controller.selectedRange != null,
            ring: true,
          ),
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      MinimalChip(
        Text(range.label),
        selected: range.selected,
        onPressed: range.onPressed,
        focusNode: range.focusNode,
      );
}
