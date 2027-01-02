import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glyph_slot.dart';
import '../../parts/named_ranges.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';

// A calendar's caller builds its controller and reads the day it holds.
export 'package:ui_core/ui_core.dart'
    show
        RawCalendarController,
        RawCalendarUnit,
        RawDateRange,
        RawNamedDateRange;

/// A calendar to choose a day, several days or a range.
///
/// The [controller] decides what can be chosen and keeps it: with another
/// `unit`, whole weeks, months, quarters or years. For a date that
/// people know, such as a date of birth, use a [CivicDateInput]; for a field
/// that opens a calendar, a [CivicDatePicker].
///
/// Keep a `RawCalendarController(firstDate: DateTime(2026), lastDate:
/// DateTime(2030))` in the page's state, here `dates`:
///
/// ```dart
/// CivicCalendar(
///   controller: dates,
///   onChanged: (day) => setState(() => chosen = day),
/// )
/// ```
class CivicCalendar extends StatefulWidget {
  /// The calendar of [controller].
  const CivicCalendar({
    super.key,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(months > 0);

  /// The shown month, the selected days and the days that can be chosen.
  /// Dispose it yourself.
  final RawCalendarController controller;

  /// Called with the day that was pressed, or the last day of a named range.
  /// The [controller] already has it.
  final ValueChanged<DateTime>? onChanged;

  /// How many months are shown. They are side by side, or one below the other
  /// when they don't fit. Where months, quarters or years are chosen, how many
  /// pages of them.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that
  /// of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months. Only for a [controller] that selects a range.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// The style of the days, over [CivicThemeData.calendarStyle].
  ///
  /// Doesn't use `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `shadows`.
  final CivicStyle? style;

  /// The greatest width of a month at the normal text size.
  static const double monthWidth = 7 * 56;

  /// The space between two months.
  static const double monthGap = CivicSpacing.s32;

  /// How much the user's text size can enlarge the texts.
  static const double textScaleMost = 2;

  /// The greatest width of a month at the user's text size.
  static double monthWidthOf(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: textScaleMost),
      maxLines: 1,
    );
    var day = 0.0;
    for (var d = 1; d <= 31; d++) {
      painter
        ..text = TextSpan(
          text: words.formatDecimal(d),
          style: context.civicText.label.copyWith(height: 1.2),
        )
        ..layout();
      day = math.max(day, painter.width);
    }
    painter.dispose();
    return math.max(monthWidth, 7 * (day + 2 * CivicSpacing.s8)).ceilToDouble();
  }

  @override
  State<CivicCalendar> createState() => _CivicCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicCalendarState extends State<CivicCalendar> {
  FocusNode? _own;
  FocusNode get _grid => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The month buttons stand inside the grid's focus: the keyboard's day
    // shows only while the grid itself holds the focus, not a button.
    return ListenableBuilder(
      listenable: _grid,
      builder: (context, _) {
        final calendar = _calendar(context, _grid.hasPrimaryFocus);
        final months = widget.months;
        return widget.namedRanges.isEmpty
            ? calendar
            : CivicNamedRanges(
                controller: widget.controller,
                ranges: widget.namedRanges,
                months: months,
                width:
                    months *
                        (_hasNumbers ? 8 : 7) *
                        RawTapTargets.of(context).touch.width +
                    (months - 1) * CivicCalendar.monthGap,
                onChanged: (range) => widget.onChanged?.call(range.end!),
                calendar: calendar,
              );
      },
    );
  }

  bool get _hasNumbers => switch (widget.controller.unit) {
    RawCalendarUnit.day => widget.showWeekNumbers ?? false,
    RawCalendarUnit.week => widget.showWeekNumbers ?? true,
    _ => false,
  };

  Widget _calendar(BuildContext context, bool gridHasFocus) {
    final controller = widget.controller;
    final style = widget.style;
    final t = context.civicTheme;
    final text = context.civicText;
    // On a phone a month is as wide as the page.
    final widest = MediaQuery.sizeOf(context).width < 480
        ? double.infinity
        : CivicCalendar.monthWidthOf(context);
    final so = RawStyleOf([style, t.calendarStyle], const {});
    final months = widget.months;
    final dayWidth = RawTapTargets.of(context).touch.width;
    final columns = _hasNumbers ? 8 : 7;
    Set<WidgetState> shown(Set<WidgetState> states) =>
        gridHasFocus ? states : states.difference(const {WidgetState.focused});
    Widget laid(List<Widget> list, double width) => Wrap(
      spacing: CivicCalendar.monthGap,
      runSpacing: CivicSpacing.s24,
      children: [
        for (final month in list)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: month,
          ),
      ],
    );
    final calendar = RawCalendarDatePicker(
      controller: controller,
      onChanged: widget.onChanged,
      months: months,
      focusNode: _grid,
      autofocus: widget.autofocus,
      // A week is chosen whole, also where it is in two months.
      showOutsideDays: controller.unit == RawCalendarUnit.week,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: _hasNumbers,
      // A day is a finger's target at least, under a pointer too.
      minDayWidth: dayWidth,
      // Several months stand side by side where each has room for its days,
      // no wider than its share; else one under the other.
      monthsBuilder: (context, list) => months == 1
          ? laid(list, widest)
          : LayoutBuilder(
              builder: (context, box) {
                final share =
                    (box.maxWidth - (months - 1) * CivicCalendar.monthGap) /
                    months;
                return laid(
                  list,
                  share >= columns * dayWidth
                      ? math.min(widest, share)
                      : widest,
                );
              },
            ),
      // The month's name centred between the ways to the month before (at
      // the start, over the first weekday) and after (at the end, over the
      // last): the header stands as even as the grid under it.
      headerBuilder: (context, header) {
        final arrows = controller.canGoBack || controller.canGoForward(months);
        final name = text.headingS
            .merge(so.textStyle)
            .copyWith(color: t.textPrimary);
        // Several months turn from their outer arrows; an inner one is left
        // out, its room kept, so the names and the weeks stand level.
        Widget arrow({
          required bool shown,
          required RawGlyph glyph,
          required String label,
          required VoidCallback? onPressed,
        }) => Visibility(
          visible: shown,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: CivicIconButton(
            icon: CivicGlyph(glyph),
            semanticLabel: label,
            tooltip: label,
            onPressed: onPressed,
          ),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
          child: IconTheme.merge(
            data: IconThemeData(color: t.textPrimary, size: so.iconSize),
            child: Row(
              children: [
                if (arrows)
                  arrow(
                    shown: header.index == 0,
                    glyph: RawGlyph.chevronStart,
                    label: header.previousLabel,
                    onPressed: header.previous,
                  ),
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: switch (header.zoomOut) {
                      null => Text(
                        header.label,
                        textAlign: TextAlign.center,
                        style: name,
                      ),
                      final zoomOut => Center(
                        child: _NameButton(
                          name: header.label,
                          style: name,
                          onPressed: zoomOut,
                        ),
                      ),
                    },
                  ),
                ),
                if (arrows)
                  arrow(
                    shown: header.index == months - 1,
                    glyph: RawGlyph.chevronEnd,
                    label: header.nextLabel,
                    onPressed: header.next,
                  ),
              ],
            ),
          ),
        );
      },
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.only(bottom: CivicSpacing.s4),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: text.bodySmall.copyWith(
            color: t.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      weekNumberBuilder: (context, number, label) => SizedBox(
        height: dayWidth,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: text.bodySmall.copyWith(color: t.textSecondary),
          ),
        ),
      ),
      // The colour, the press and the focus of a week are one block.
      weekBuilder: (context, week, states, days) => _Cell(
        day: week,
        states: shown(states),
        styles: [style, t.calendarStyle],
        builder: (context, _, _) => days,
      ),
      dayBuilder: (context, day, states) {
        final isPeriod = day.unit.index > RawCalendarUnit.week.index;
        final cell = _Cell(
          day: day,
          states: shown(states),
          styles: [style, t.calendarStyle],
          isInBlock: day.unit == RawCalendarUnit.week,
          builder: (context, ink, focus) => _Words(
            day: day,
            ink: ink,
            focus: focus,
            styles: [style, t.calendarStyle],
            states: states,
            height: isPeriod ? _periodHeight : 0,
          ),
        );
        // Where the page is as high as that of the days, it keeps its own height.
        return isPeriod
            ? Align(
                heightFactor: 1,
                child: SizedBox(width: double.infinity, child: cell),
              )
            : cell;
      },
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: CivicCalendar.textScaleMost,
      child: civicSized(so, calendar),
    );
  }
}

/// The height of a month, a quarter or a year.
const double _periodHeight = 56;

/// The name over the days as a button that leads to the months, or to the years.
class _NameButton extends StatelessWidget {
  const _NameButton({
    required this.name,
    required this.style,
    required this.onPressed,
  });

  final String name;
  final TextStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final ink = style.color!;
    return RawButton(
      onPressed: onPressed,
      builder: (context, states, _) => CivicSpringValue(
        value: states.contains(WidgetState.pressed)
            ? 1
            : states.contains(WidgetState.hovered)
            ? 0.5
            : 0,
        role: CivicMotionRole.press,
        effects: true,
        builder: (context, press, _) => CivicSpringValue(
          value: states.contains(WidgetState.focused) ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) => CustomPaint(
            painter: CivicSurfacePainter(
              fill: ink.withValues(alpha: 0.16 * press.clamp(0.0, 1.0)),
              edgeColor: t.onFocus,
              edgeHeight: 0,
              press: 0,
              focus: focus,
              focusColor: t.focus,
              barColor: t.focusBar,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: RawTapTargets.of(context).touch.height,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CivicSpacing.s12,
                  vertical: CivicSpacing.s4,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: style.copyWith(
                      color: Color.lerp(ink, t.onFocus, focus),
                      decoration: press > 0 && focus == 0
                          ? TextDecoration.underline
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The background of a day, a week, a month, a quarter or a year.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.day,
    required this.states,
    required this.styles,
    required this.builder,
    this.isInBlock = false,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<RawStyle?> styles;

  /// What stands on it, in the given colour; `focus` is from 0 to 1.
  final Widget Function(BuildContext context, Color ink, double focus) builder;

  /// Whether it is a day on the background of its week.
  final bool isInBlock;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(styles, states);
    final enabled = day.enabled;
    final end = day.isChosen;
    final between = !end && (day.inRange || day.inPreview);
    final focused = states.contains(WidgetState.focused);
    final hovered = enabled && states.contains(WidgetState.hovered);
    final pressed = enabled && states.contains(WidgetState.pressed);
    final (fill, ink) = !enabled
        ? (t.background, t.textDisabled)
        : end
        ? (so.backgroundColor ?? t.action, so.foregroundColor ?? t.onAction)
        : between
        ? (
            day.inPreview && !day.inRange
                ? Color.lerp(t.background, t.secondaryFill, 0.6)!
                : t.secondaryFill,
            t.onSecondary,
          )
        : (
            so.backgroundColor ?? t.background,
            so.foregroundColor ??
                (day.inMonth ? t.textPrimary : t.textSecondary),
          );
    final touched = end
        ? (t.isDark
              ? Color.lerp(fill, const Color(0xFFFFFFFF), 0.2)!
              : Color.lerp(fill, const Color(0xFF000000), 0.3)!)
        : Color.lerp(fill, t.rule, pressed ? 0.75 : 0.45)!;
    return CivicSpringValue(
      value: pressed ? 1 : (hovered ? 0.7 : 0),
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, touch, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) {
          final content = builder(
            context,
            Color.lerp(ink, t.onFocus, focus)!,
            focus,
          );
          if (isInBlock) return content;
          // A range's days stand on their colour with its edges on whole pixels:
          // a week's band is one piece.
          return ColoredBox(
            color: enabled && (end || between) ? fill : const Color(0x00000000),
            isAntiAlias: false,
            child: CustomPaint(
              painter: CivicSurfacePainter(
                fill: Color.lerp(fill, touched, touch)!,
                edgeColor: t.onFocus,
                edgeHeight: 0,
                press: 0,
                focus: focus,
                focusColor: t.focus,
                barColor: t.focusBar,
              ),
              child: content,
            ),
          );
        },
      ),
    );
  }
}

/// The number or the name of a [day], with a rule under today's.
class _Words extends StatelessWidget {
  const _Words({
    required this.day,
    required this.ink,
    required this.focus,
    required this.styles,
    required this.states,
    required this.height,
  });

  final RawCalendarDayDetails day;
  final Color ink;
  final double focus;
  final List<RawStyle?> styles;
  final Set<WidgetState> states;

  /// The least height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf(styles, states);
    final end = day.isChosen;
    // At least a finger's floor (40), under a pointer too, so each day's face
    // fills the target its calendar gives it; taller as the text grows; every
    // day keeps room for today's rule, so a week's days stand level.
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: [
          height,
          RawTapTargets.of(context).touch.height,
          RawTapTargets.of(context).sizeOn().height,
        ].reduce(math.max),
      ),
      child: Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: CivicSpacing.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.label,
              textAlign: TextAlign.center,
              style: (day.isToday || end ? text.label : text.body)
                  .merge(so.textStyle)
                  .copyWith(
                    height: 1.2,
                    color: ink,
                    decoration: day.enabled ? null : TextDecoration.lineThrough,
                    decorationColor: t.textDisabled,
                  ),
            ),
            SizedBox(
              width: 16,
              height: 3,
              child: day.isToday
                  ? ColoredBox(
                      color: end
                          ? ink
                          : Color.lerp(t.action, t.onFocus, focus)!,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
