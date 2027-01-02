/// A calendar that picks a range of days.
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
import '../../parts/calendar_marks.dart';
import '../../parts/face.dart';
import '../../parts/named_ranges.dart';
import '../../parts/pointer_wash.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../icon-button/icon_button.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/rules.dart';
import '../../parts/styled.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// A range of days; its end is null while only its first day is chosen.
/// Ledger's name for ui_core's [RawDateRange].
typedef LedgerDateRange = RawDateRange;

/// A calendar that picks a range of days: first its start, then its end. With
/// [calendarUnit] it is for whole weeks, months, quarters or years.
///
/// In a form, use a [LedgerDateRangeField].
///
/// ```dart
/// LedgerDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2030), value: LedgerDateRange(DateTime(2026, 10, 12), DateTime(2026, 10, 19)), onChanged: (r) {})
/// ```
class LedgerDateRangePicker extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate].
  const LedgerDateRangePicker({
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.value,
    this.currentDate,
    this.calendarUnit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.months = 1,
    this.namedRanges = const [],
    this.unit = 'nights',
    this.spanLabel,
    this.style,
    this.errorText,
    super.key,
  }) : assert(months >= 1);

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The range; its end is null while only its first day is chosen.
  final LedgerDateRange? value;

  /// Called with the range as each of its days is chosen; null disables it.
  final ValueChanged<LedgerDateRange>? onChanged;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit calendarUnit;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are shown.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// The word after the number of nights, such as "nights"; it isn't
  /// translated. See [spanLabel]. The number shows only where days are chosen.
  final String unit;

  /// Writes the number of nights in the range, in place of [unit].
  final String Function(int nights)? spanLabel;

  /// Its style, over [LedgerComponentThemes.calendar].
  ///
  /// Doesn't use `iconSize`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  /// The error text under it.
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
      ..add(
        EnumProperty<RawCalendarUnit>(
          'calendarUnit',
          calendarUnit,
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
      ..add(IntProperty('months', months))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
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
  // The months keep their focus as an error comes and goes.
  final GlobalKey _months = GlobalKey();
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    unit: widget.calendarUnit,
    selectedRange: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(LedgerDateRangePicker old) {
    super.didUpdateWidget(old);
    // A range of months may come as any two days in them, which the calendar
    // rounds to whole months.
    final isStale =
        widget.value != _controller.selectedRange &&
        (widget.value != old.value ||
            widget.calendarUnit == RawCalendarUnit.day);
    if (isStale ||
        old.calendarUnit != widget.calendarUnit ||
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
    Widget picker = KeyedSubtree(key: _months, child: _picker(context));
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
    return RawErrorAnnouncer(
      errorText: errorText,
      child: room == null ? picker : Padding(padding: room, child: picker),
    );
  }

  Widget _picker(BuildContext context) {
    final t = context.ledgerTheme;
    final held = _controller.selectedRange;
    // The calendar rounds weeks to the language's first day, once it is built.
    final range =
        widget.calendarUnit == RawCalendarUnit.week && held?.end != null
        ? widget.value ?? held
        : held;
    final calendar = RawCalendarDatePicker(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: ledgerNumbersWeeks(
        widget.calendarUnit,
        widget.showWeekNumbers,
      ),
      minDayWidth: RawTapTargets.of(context).sizeOn().width,
      onChanged: widget.onChanged == null ? null : _chosen,
      monthsBuilder: (context, months) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LedgerSpacing.s24,
        children: [for (final m in months) Expanded(child: m)],
      ),
      headerBuilder: (context, header) {
        final place = header.index;
        return Padding(
          padding: const EdgeInsets.only(bottom: LedgerSpacing.s12),
          child: Row(
            spacing: LedgerSpacing.s8,
            children: [
              Expanded(
                child: RawWholeLetters(
                  child: LedgerCalendarName(header, maxLines: 1),
                ),
              ),
              // Months side by side share a pair of arrows: back over the first,
              // on over the last. The month's name alone is the line that a list
              // beside it stands on.
              if (place == 0)
                IgnoreBaseline(
                  child: LedgerIconButton.outlined(
                    const LedgerRoleGlyph(
                      RawGlyph.chevronStart,
                      LucideIcons.chevronLeft,
                    ),
                    semanticLabel: header.previousLabel,
                    size: LedgerIconButtonSize.small,
                    tapAlignment: AlignmentDirectional.centerEnd,
                    onPressed: header.previous,
                  ),
                ),
              // A middle one keeps the room of one, so that the weeks stand level.
              if (place > 0 || widget.months == 1)
                Visibility(
                  visible: place == widget.months - 1,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: IgnoreBaseline(
                    child: LedgerIconButton.outlined(
                      const LedgerRoleGlyph(
                        RawGlyph.chevronEnd,
                        LucideIcons.chevronRight,
                      ),
                      semanticLabel: header.nextLabel,
                      size: LedgerIconButtonSize.small,
                      tapAlignment: AlignmentDirectional.centerEnd,
                      onPressed: header.next,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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
      weekNumberBuilder: (context, number, label) => LedgerWeekNumber(label),
      weekBuilder: (context, week, states, days) => LedgerPeriodMark(
        day: week,
        states: states,
        style: widget.style,
        child: days,
      ),
      dayBuilder: (context, day, states) => switch (day.unit) {
        RawCalendarUnit.day => _Day(
          day: day,
          states: states,
          style: widget.style,
        ),
        RawCalendarUnit.week => LedgerWeekDay(day: day, isRinged: day.isToday),
        // Where the page is as high as that of the days, it keeps its own height.
        _ => Center(
          heightFactor: 1,
          child: LedgerPeriodMark(
            day: day,
            states: states,
            style: widget.style,
            isRinged: day.isToday,
          ),
        ),
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Span(
          range: range,
          unit: widget.unit,
          label: widget.spanLabel,
          dateLabel: widget.calendarUnit == RawCalendarUnit.day
              ? null
              : (date) => RawPeriodWords.of(context).dateLabel(
                  date,
                  unit: widget.calendarUnit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                ),
        ),
        const SizedBox(height: LedgerSpacing.s16),
        if (widget.namedRanges.isEmpty)
          calendar
        else
          LedgerNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width:
                widget.months * 280 + (widget.months - 1) * LedgerSpacing.s24,
            onChanged: (range) => _chosen(range.end!),
            calendar: calendar,
          ),
      ],
    );
  }
}

/// The first and the last day above the calendar.
class _Span extends StatelessWidget {
  const _Span({
    required this.range,
    required this.unit,
    this.label,
    this.dateLabel,
  });

  final LedgerDateRange? range;
  final String unit;
  final String Function(int nights)? label;

  /// Writes the week, the month, the quarter or the year of a date; null writes
  /// days and counts the nights.
  final String Function(DateTime date)? dateLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final r = range;
    String dateOf(DateTime d, {required bool hasWeekday}) =>
        dateLabel?.call(d) ??
        LedgerFormat.date(context, d, showWeekday: hasWeekday);
    Widget end(String label, DateTime? d, {required bool hasWeekday}) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LedgerSpacing.s4,
            children: [
              Text(
                label.toUpperCase(),
                style: t.label.colored(t.textSecondary),
              ),
              LedgerSurface(
                style: LedgerSurfaceStyle(
                  foregroundColor: d == null ? t.textTertiary : t.textPrimary,
                ),
                builder: (context, s, _) => Text(
                  // Words without room go on in a second line: a date is never
                  // cut.
                  d == null ? '—' : dateOf(d, hasWeekday: hasWeekday),
                  style: t.figureSmall.colored(s.foregroundColor),
                ),
              ),
            ],
          ),
        );
    final nights = dateLabel == null
        ? r?.end?.difference(r.start).inDays
        : null;
    final words = LedgerLocalizations.of(context);
    // The app's own words for the span first; a unit left at its default
    // reads the app's words for the nights.
    String span(int nights) =>
        label?.call(nights) ??
        (unit == 'nights'
            ? words.nightsLabel(nights)
            : '${RawWidgetsLocalizations.of(context).formatDecimal(nights)} $unit');
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.only(bottom: LedgerSpacing.s12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.hairline)),
        ),
        // The span keeps to a third of the row, its words wrapping there
        // in large text: at its natural width it ran past the row's end.
        child: LayoutBuilder(
          builder: (context, box) {
            String noteOf(int nights) => upperCaseFor(
              span(nights),
              Localizations.maybeLocaleOf(context),
            );
            final third = box.maxWidth / 3;
            // The dates go without their weekday where the two don't fit side by
            // side with it. Before the last day is chosen, a late one and the
            // count have their room already, so that the first stays as it is.
            bool fits() {
              final start = r?.start;
              if (start == null || dateLabel != null) return true;
              final note = _widthOf(context, noteOf(nights ?? 10), t.meta);
              final room =
                  (box.maxWidth - math.min(third, note)) / 2 -
                  LedgerSpacing.s16;
              return [
                start,
                r?.end ?? DateTime(start.year, start.month, 28),
              ].every(
                (d) =>
                    _widthOf(
                      context,
                      dateOf(d, hasWeekday: true),
                      t.figureSmall,
                    ) <=
                    room,
              );
            }

            final hasWeekday = fits();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: LedgerSpacing.s16,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LedgerSpacing.s16,
                    children: [
                      end(words.rangeFrom, r?.start, hasWeekday: hasWeekday),
                      end(words.rangeTo, r?.end, hasWeekday: hasWeekday),
                    ],
                  ),
                ),
                if (nights != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: third),
                    child: Text(
                      noteOf(nights),
                      semanticsLabel: span(nights),
                      textAlign: TextAlign.end,
                      style: t.meta.colored(t.textSecondary),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// The width of [text] in one line, as the Text of [context] draws it.
double _widthOf(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// A day of the calendar.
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
    final so = LedgerStyleOf(
      [style, t.components.calendar],
      {
        ...states,
        if (end) WidgetState.selected,
        if (!day.enabled) WidgetState.disabled,
      },
    );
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
              LedgerSpanBand(day: day, height: mark),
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
