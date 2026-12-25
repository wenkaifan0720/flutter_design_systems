/// A span of days chosen on Ledger's month grid, over ui_core's
/// [RawCalendarDatePicker].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../localizations.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../icon-button/icon_button.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/rules.dart';
import '../../parts/styled.dart';

/// A span of days, its end null while half chosen: ui_core's
/// [RawDateRange].
typedef LedgerDateRange = RawDateRange;

/// A span of days (a statement's period, a trip's nights) chosen on the
/// month grid: over it the span read as a ledger heads a period, FROM and
/// TO in the small capitals over each date in the serif, the nights between
/// in the mono; then the month in the bar's title with its two ways on the
/// reading end, the weekdays in the mono's capitals and the days in cells
/// at the minimum tap target. The first press sets the start, the next the end: each end a
/// disc of the text colour, the days between on a band of the darker paper running
/// from one to the other, today ringed; a pointer over a day draws where
/// the span would end in the band's lighter tint. The keyboard walks the
/// days (arrows, Page Up and Down for months, Home and End for the week),
/// Enter takes one. [months] shows two side by side on a desk. A screen
/// reader hears each day whole, chosen or in the span.
///
/// ```dart
/// LedgerDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2027), value: LedgerDateRange(DateTime(2026, 10, 12), DateTime(2026, 10, 19)), onChanged: (r) {})
/// ```
class LedgerDateRangePicker extends StatefulWidget {
  /// A span picker between [firstDate] and [lastDate].
  const LedgerDateRangePicker({
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.value,
    this.currentDate,
    this.months = 1,
    this.unit = 'nights',
    this.spanLabel,
    this.style,
    this.errorText,
    super.key,
  }) : assert(months >= 1);

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The span chosen; its end null while half chosen.
  final LedgerDateRange? value;

  /// Called with the span as each end is chosen.
  final ValueChanged<LedgerDateRange>? onChanged;

  /// The day ringed as today; null: the clock's.
  final DateTime? currentDate;

  /// How many months show at once.
  final int months;

  /// What the days between are counted as ("nights", "days").
  final String unit;

  /// How the span is written from the nights between its ends ("4 days",
  /// "٤ أيام"), in place of [unit]'s English count; null: [unit].
  final String Function(int nights)? spanLabel;

  /// Its look, over `components.calendar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  /// What is wrong, under the months in the danger ink, as a field writes
  /// its error: the months close on the accountant's rule in the danger red,
  /// and the picker is heard as invalid, the error as its hint. A picker in a
  /// [LedgerField] in error shows it too.
  final String? errorText;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<LedgerDateRange>(
          'value',
          value,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerDateRange>>.has(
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
      ..add(IntProperty('months', months))
      ..add(StringProperty('unit', unit))
      ..add(
        ObjectFlagProperty<String Function(int)?>.has('spanLabel', spanLabel),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerDateRangePicker> createState() => _LedgerDateRangePickerState();
}

class _LedgerDateRangePickerState extends State<LedgerDateRangePicker> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    selectedRange: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(LedgerDateRangePicker old) {
    super.didUpdateWidget(old);
    final held = _controller.selectedRange;
    final same =
        held?.start == widget.value?.start && held?.end == widget.value?.end;
    if (!same ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _chosen(DateTime _) {
    final range = _controller.selectedRange;
    if (range != null) widget.onChanged?.call(range);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final room = LedgerStyleOf([
      widget.style,
      context.ledgerTheme.components.calendar,
    ], const {}).padding(Directionality.of(context));
    var picker = _picker(context);
    // Its own error, or the error of a field round it: the months close on
    // the danger rule, the error's words under it; heard as invalid.
    final errorText = widget.errorText;
    if (errorText != null || RawInputDecorator.isErrorOf(context)) {
      final t = context.ledgerTheme;
      picker = Semantics(
        container: true,
        explicitChildNodes: true,
        hint: errorText,
        validationResult: SemanticsValidationResult.invalid,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            picker,
            const SizedBox(height: LedgerSpacing.s8),
            ledgerTotalRule(t, color: t.danger),
            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: LedgerSpacing.s6),
                child: ExcludeSemantics(
                  child: Text(
                    errorText,
                    style: t.bodySmall.sized(12).line(16).colored(t.over),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return room == null ? picker : Padding(padding: room, child: picker);
  }

  Widget _picker(BuildContext context) {
    final t = context.ledgerTheme;
    final words = RawWidgetsLocalizations.of(context);
    final range = _controller.selectedRange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Span(range: range, unit: widget.unit, label: widget.spanLabel),
        const SizedBox(height: LedgerSpacing.s16),
        RawCalendarDatePicker(
          controller: _controller,
          months: widget.months,
          minDayWidth: RawTapTargets.of(context).sizeOn().width,
          onChanged: widget.onChanged == null ? null : _chosen,
          monthsBuilder: (context, months) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LedgerSpacing.s24,
            children: [for (final m in months) Expanded(child: m)],
          ),
          headerBuilder: (context, header) => Padding(
            padding: const EdgeInsets.only(bottom: LedgerSpacing.s12),
            child: Row(
              spacing: LedgerSpacing.s8,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: RawWholeLetters(
                      child: Text(
                        header.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.barTitle.colored(t.textPrimary),
                      ),
                    ),
                  ),
                ),
                LedgerIconButton.outlined(
                  const LedgerRoleGlyph(
                    RawGlyph.chevronStart,
                    LucideIcons.chevronLeft,
                  ),
                  semanticLabel: words.previousMonthTooltip,
                  size: LedgerIconButtonSize.small,
                  tapAlignment: AlignmentDirectional.centerEnd,
                  onPressed: header.previous,
                ),
                LedgerIconButton.outlined(
                  const LedgerRoleGlyph(
                    RawGlyph.chevronEnd,
                    LucideIcons.chevronRight,
                  ),
                  semanticLabel: words.nextMonthTooltip,
                  size: LedgerIconButtonSize.small,
                  tapAlignment: AlignmentDirectional.centerEnd,
                  onPressed: header.next,
                ),
              ],
            ),
          ),
          weekdayBuilder: (context, weekday, label) => Padding(
            padding: const EdgeInsets.only(bottom: LedgerSpacing.s4),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  upperCaseFor(label, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: label,
                  maxLines: 1,
                  style: t.tag.colored(t.textTertiary),
                ),
              ),
            ),
          ),
          dayBuilder: (context, day, states) =>
              _Day(day: day, states: states, style: widget.style),
        ),
      ],
    );
  }
}

/// The span read over the grid: FROM and TO over each date, the count.
class _Span extends StatelessWidget {
  const _Span({required this.range, required this.unit, this.label});

  final LedgerDateRange? range;
  final String unit;
  final String Function(int nights)? label;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final r = range;
    Widget end(String label, DateTime? d) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LedgerSpacing.s4,
        children: [
          Text(label.toUpperCase(), style: t.label.colored(t.textSecondary)),
          LedgerSurface(
            style: LedgerSurfaceStyle(
              foregroundColor: d == null ? t.textTertiary : t.textPrimary,
            ),
            builder: (context, s, _) => Text(
              d == null
                  ? '—'
                  : LedgerFormat.date(context, d, showWeekday: true),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.figureSmall.colored(s.foregroundColor),
            ),
          ),
        ],
      ),
    );
    final nights = r?.end?.difference(r.start).inDays;
    final words = LedgerLocalizations.of(context);
    // The app's own words for the span first; a unit left at its default
    // reads the app's words for the nights.
    String span(int nights) =>
        label?.call(nights) ??
        (unit == 'nights' ? words.nightsLabel(nights) : '$nights $unit');
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.only(bottom: LedgerSpacing.s12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.hairline)),
        ),
        // The span keeps to a third of the row, its words wrapping there
        // in large text: at its natural width it ran past the row's end.
        child: LayoutBuilder(
          builder: (context, box) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: LedgerSpacing.s16,
            children: [
              end(words.rangeFrom, r?.start),
              end(words.rangeTo, r?.end),
              if (nights != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 3),
                  child: Text(
                    upperCaseFor(
                      span(nights),
                      Localizations.maybeLocaleOf(context),
                    ),
                    semanticsLabel: span(nights),
                    textAlign: TextAlign.end,
                    style: t.meta.colored(t.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day: its figure in the mono in a 36 mark, the span's band behind.
class _Day extends StatelessWidget {
  const _Day({required this.day, required this.states, this.style});

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;

  // The picker's style, over `components.calendar`: each day's mark.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final end = day.isRangeStart || day.isRangeEnd;
    final hovered = states.contains(WidgetState.hovered);
    final held = states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The band runs from the start's middle to the end's: a half band on
    // each end day, the whole cell between.
    final so = LedgerStyleOf(
      [style, t.components.calendar],
      {
        ...states,
        if (end) WidgetState.selected,
        if (!day.enabled) WidgetState.disabled,
      },
    );
    final banded = day.inRange || day.inPreview;
    // The band is the sunken paper, darker than the page's and than the
    // raised paper of a sheet or a dialog, so it shows on each.
    final bandColor = day.inRange ? t.surfaceAlt : t.hairline;
    // A span of one day has no band, chosen or under the pointer: with
    // the start waiting, the pointer on the start draws nothing beside it.
    final single = day.isRangeStart && (day.isRangeEnd || day.isPreviewEnd);
    Widget band(double mark) {
      if (!banded || single || !day.inMonth) return const SizedBox.shrink();
      final startHalf = day.isRangeStart;
      final endHalf = day.isRangeEnd || day.isPreviewEnd;
      return Align(
        alignment: startHalf
            ? (rtl ? Alignment.centerLeft : Alignment.centerRight)
            : endHalf
            ? (rtl ? Alignment.centerRight : Alignment.centerLeft)
            : Alignment.center,
        child: FractionallySizedBox(
          widthFactor: startHalf || endHalf ? .5 : 1,
          child: SizedBox(
            height: mark,
            width: double.infinity,
            child: CustomPaint(painter: _BandPaint(bandColor)),
          ),
        ),
      );
    }

    final ink = !day.enabled
        ? t.textFaint
        : end
        ? t.textInverse
        : day.inMonth
        ? t.textPrimary
        : t.textTertiary;
    return LayoutBuilder(
      builder: (context, box) {
        final cell = so.sized(
          BoxConstraints.tight(
            Size.square(
              LedgerChromeMetrics.calendarDayDiameter(
                box.maxWidth,
                MediaQuery.textScalerOf(context).scale(t.amount.fontSize!),
              ),
            ),
          ),
        );
        final mark = cell.minHeight;
        return SizedBox(
          height: math.max(
            (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn()).height,
            mark + 4,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              band(mark),
              // The keyboard's day wears the double rule under its round, as
              // a focused day does in the calendar; a ring is today's alone.
              LedgerFocusRing(
                borderRadius: BorderRadius.circular(mark / 2),
                color: t.textPrimary,
                shown: focused && day.enabled,
                child: LedgerSurface(
                  style: so.dress(
                    LedgerSurfaceStyle(
                      foregroundColor: ink,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: end
                            ? t.surfaceInverse
                            // Under a pointer the day's round takes the
                            // pointer's wash, and a press's while held.
                            : (hovered || held) && day.enabled
                            ? t.textPrimary.withValues(
                                alpha: held
                                    ? LedgerImpression.pressed +
                                          (hovered
                                              ? LedgerPointerWash.depth
                                              : 0)
                                    : LedgerPointerWash.depth,
                              )
                            : null,
                        border: day.isToday && !end
                            ? Border.all(color: t.textPrimary, width: _ring)
                            : null,
                      ),
                    ),
                  ),
                  builder: (context, s, _) => Container(
                    constraints: cell,
                    alignment: Alignment.center,
                    decoration: s.decoration,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        day.label,
                        maxLines: 1,
                        style: so.textStyleIn(t.amount, s.foregroundColor),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static const double _ring = LedgerChromeMetrics.focusRing;
}

/// One cell's length of the span's band, its edges hard: two cells meeting
/// part way through a pixel leave no pale seam between them.
class _BandPaint extends CustomPainter {
  const _BandPaint(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..color = color
      ..isAntiAlias = false,
  );

  @override
  bool shouldRepaint(_BandPaint oldDelegate) => oldDelegate.color != color;
}
