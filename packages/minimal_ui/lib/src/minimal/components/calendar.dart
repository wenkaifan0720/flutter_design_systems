/// A month grid in the page, and a row that opens one to choose a range of
/// days, painted on ui_core's calendar.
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
import 'form_field.dart';
import 'icon_button.dart';
import 'pressable.dart';

// A range of days is ui_core's, exported with the picker so a screen names
// it without a Material import.
export 'package:ui_core/ui_core.dart' show RawDateRange;

const double _mark = MinimalChromeMetrics.control;

/// A day's slot round its 32 px mark: the minimum tap target in force (a day is a
/// finger's target), and never less than the mark with 4 px of space each
/// side, so two marks stand apart.
double _slotOf(BuildContext context) =>
    math.max(minimalTapTargetHeight(context), _mark + MinimalSpacing.s8);

/// One month's width: seven slots.
double _monthWidthOf(BuildContext context) => 7 * _slotOf(context);

/// The gutter between months side by side: wider than a column step, so
/// two months read as two grids, not one of fourteen columns.
const double _monthGap = MinimalSpacing.s32;

/// The look of every Minimal calendar grid: a month's name over its
/// weekdays in mono, days as 32 px marks in slots at the minimum tap target. The chosen day is
/// the accent; today a short bar under its figure; a range is a quiet band from its start
/// to its end, the ends on the accent; the band a resting pointer
/// previews while the end is still to choose is fainter.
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

  /// Null: the locale's ([MinimalLocalizations.firstDayOfWeek]).
  final int? firstWeekday;

  /// The day a press or Enter chose; [controller] holds what it made of it.
  final ValueChanged<DateTime> onChanged;
  final bool autofocus;

  /// The days' styles, the first set slot winning: the part's, then its
  /// theme's.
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
                      ),
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: towardEnd ? band : const Color(0x00000000),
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
        return SizedBox(
          height: _slotOf(context),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  h.label,
                  style: t.body.semibold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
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
            SizedBox(width: _monthWidthOf(context), child: g),
        ],
      ),
    );
  }

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// A month in the page to choose a day on: a booking's date, a journal's
/// day. Minimal's month grid (the chosen day on the accent, today a bar under its figure)
/// under the month's name and two small chevrons; [months] above 1 sets
/// that many side by side.
///
/// One tab stop for the grid; the arrows move a day or a week, Page Up and
/// Down a month, Home and End to the week's ends, Enter or Space chooses;
/// the keyboard's day wears the focus ring and a screen reader hears each
/// day by its full date. The behaviour is ui_core's ([RawCalendarDatePicker]);
/// Minimal paints it. A form row that opens a calendar is
/// [MinimalDatePicker]; a range, [MinimalDateRangePicker].
///
/// ```dart
/// MinimalCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), value: day, onChanged: setDay)
/// ```
class MinimalCalendar extends StatefulWidget {
  /// A calendar between [firstDate] and [lastDate].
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

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? value;

  /// Called with the day chosen; null shows the month without choosing.
  final ValueChanged<DateTime>? onChanged;

  /// The day marked as today (a bar under its figure); the device's unstated.
  final DateTime? currentDate;

  /// How many months it shows: side by side where they fit, a 32 px gutter
  /// between them, stacked in a narrow column.
  final int months;

  /// The weekday a week starts on ([DateTime.monday] … [DateTime.sunday]);
  /// null takes the locale's ([MinimalLocalizations.firstDayOfWeek]: Sunday
  /// in English). Pass it only to override the locale.
  final int? firstWeekday;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// The days' style, over `components.calendar`, for each day's state
  /// (`selected` for the chosen day and a range's ends, `disabled` outside
  /// the bounds, `hovered`, `pressed` and `focused` as the pointer and the
  /// keyboard reach it): `fill` a day's mark, `foreground` and `textStyle`
  /// its figure, `side` (or `edge`) its border, `shape`, `borderRadius` and
  /// `corners` its outline, `shadows` and `depth` a lift, `overlay` its
  /// overlay, `minimumSize`, `maximumSize` and `fixedSize` the mark's size,
  /// and `padding` space round the grid. The month's name, the weekdays and a
  /// range's band keep the look's own. The days take their taps from
  /// ui_core's calendar and carry no glyph: `tapTargetSize`, `iconColor` and
  /// `iconSize` do not apply.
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

/// A range of days from a form row: a stay, a report's period, a leave. A
/// boxed row like a [MinimalDatePicker]'s, the range in mono (`12 Mar – 18
/// Mar 2026`) or the hint; a press opens Minimal's panel under it with two
/// months side by side (one where the window is narrow). The first press
/// chooses the start, the next the end, a band previewing the range
/// between; the panel closes on the end, and the row reports the range.
///
/// The grid takes the keyboard as a [MinimalCalendar]'s; Escape closes the
/// panel and focus goes back to the row. The behaviour is ui_core's
/// ([RawCalendarDatePicker] in range mode, in a [RawPopover]); Minimal
/// paints it.
///
/// ```dart
/// MinimalDateRangePicker(labelText: 'Stay', firstDate: DateTime(2026), lastDate: DateTime(2027), value: stay, onChanged: setStay)
/// ```
class MinimalDateRangePicker extends StatefulWidget {
  /// A range picker between [firstDate] and [lastDate].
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
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// The chosen range: ui_core's [RawDateRange], its first and last day.
  final RawDateRange? value;

  /// Called with the range once its end is chosen; null disables the row.
  final ValueChanged<RawDateRange>? onChanged;

  /// The row's name, over the box; also its name for a screen reader.
  final String? labelText;

  /// What the row shows with no range.
  final String? hintText;

  /// The day marked as today (a bar under its figure); the device's unstated.
  final DateTime? currentDate;

  /// The weekday a week starts on; null takes the locale's
  /// ([MinimalLocalizations.firstDayOfWeek]: Sunday in English).
  final int? firstWeekday;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// The field's style, over `components.dateRangePicker`, for its state
  /// (`focused` while its panel is open, `disabled` without [onChanged]):
  /// `fill` its surface, `side` (or `edge`) its border, `shape`, `borderRadius`
  /// and `corners` its outline, `shadows` and `depth` a lift, `padding` its
  /// space, `minimumSize`, `maximumSize` and `fixedSize` its height,
  /// `foreground` and `textStyle` the range's colour and text style, `iconColor` and
  /// `iconSize` its glyphs, and `overlay` and `tapTargetSize` its press. The
  /// panel's days take `components.calendar`.
  final MinimalStyle? style;

  /// What is wrong, under the field in the destructive colour, as a
  /// [MinimalFormField] prints it; the field's border and focus ring turn
  /// destructive and it is heard as invalid. Inside a [MinimalFormField],
  /// leave it null and give the field the error.
  final String? errorText;

  /// Whether the range is wrong with no message of its own (shadcn/ui's
  /// `aria-invalid`): the border and the focus ring in the destructive
  /// colour, heard as invalid.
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

  String _range(MinimalLocalizations words, RawDateRange r) {
    String day(DateTime d, {required bool year}) =>
        '${words.digits(d.day)} ${words.monthsShort[d.month - 1]}'
        '${year ? ' ${words.digits(d.year)}' : ''}';
    final end = r.end ?? r.start;
    final sameYear = r.start.year == end.year;
    return '${day(r.start, year: !sameYear)} – ${day(end, year: true)}';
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
        : _range(words, value);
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
        return MinimalPressable(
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
                            (value == null ? t.mutedForeground : t.foreground),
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
        );
      },
      overlayBuilder: (context, info) {
        final controller = _open ??= _make();
        final months =
            info.maxSize.width >=
                2 * _monthWidthOf(context) + _monthGap + 2 * MinimalSpacing.s16
            ? 2
            : 1;
        return minimalKitPresence(
          context,
          info,
          MinimalKitPanel(
            padding: const EdgeInsets.all(MinimalSpacing.s8),
            maxHeight: info.maxSize.height,
            child: SingleChildScrollView(
              primary: false,
              child: _Grid(
                controller: controller,
                months: months,
                firstWeekday: widget.firstWeekday,
                autofocus: true,
                styles: [t.components.calendar],
                onChanged: (_) {
                  final r = controller.selectedRange;
                  if (r != null && r.isComplete) {
                    widget.onChanged?.call(r);
                    info.close();
                  }
                },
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
