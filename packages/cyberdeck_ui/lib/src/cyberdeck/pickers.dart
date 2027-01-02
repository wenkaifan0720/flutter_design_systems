/// Date, time, wheel and colour pickers, such as [CyberdeckCalendar],
/// [CyberdeckDatePicker] and [CyberdeckTimePicker].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'day_scroll.dart';
import 'error_cap.dart';
import 'field_inset.dart';
import 'error_field.dart';
import 'label.dart';
import 'named_ranges.dart';
import 'text_field.dart';
import 'theme.dart';
import 'touched.dart';

// What a calendar's caller hands it and reads from it.
export 'package:ui_core/ui_core.dart'
    show
        RawCalendarController,
        RawCalendarMode,
        RawCalendarUnit,
        RawDateRange,
        RawNamedDateRange,
        RawTimeRange;

/// A month for choosing a day, a range or several days, or with [unit] whole
/// weeks, months, quarters or years. For a field that opens one, use a
/// [CyberdeckDatePicker].
///
/// ```dart
/// CyberdeckCalendar(firstDate: DateTime(2025), lastDate: DateTime(2030), selectedDate: DateTime(2026, 11, 23), onChanged: (_) {})
/// ```
class CyberdeckCalendar extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate].
  const CyberdeckCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.selectedDate,
    this.selectedRange,
    this.mode = RawCalendarMode.single,
    this.unit = RawCalendarUnit.day,
    this.controller,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.onChanged,
    this.onRangeChanged,
    this.style,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The day that is chosen at first.
  final DateTime? selectedDate;

  /// The range that is chosen at first, with [RawCalendarMode.range].
  final RawDateRange? selectedRange;

  /// Whether one day, a range or several days can be chosen.
  final RawCalendarMode mode;

  /// What is chosen, without a [controller]: days, or whole weeks, months,
  /// quarters or years.
  final RawCalendarUnit unit;

  /// Reads and sets the chosen days and the month from outside.
  final RawCalendarController? controller;

  /// The day that is marked as today, without a [controller]; null takes the
  /// device's.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// takes that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, such as "Last 7 days", for [RawCalendarMode.range].
  final List<RawNamedDateRange> namedRanges;

  /// Called with the chosen day.
  final ValueChanged<DateTime>? onChanged;

  /// Called with the chosen range.
  final ValueChanged<RawDateRange?>? onRangeChanged;

  /// Its style, over [CyberdeckThemeData.calendarStyle] and
  /// [CyberdeckThemeData.cardStyle]. `minimumSize` is the height of a day, 36
  /// by default; `overlayColor` and `textStyle` are for the days. Doesn't use
  /// `foregroundColor`. Also uses `overlayColor`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  State<CyberdeckCalendar> createState() => _CyberdeckCalendarState();
}

class _CyberdeckCalendarState extends State<CyberdeckCalendar> {
  RawCalendarController? _own;

  RawCalendarController get _controller =>
      widget.controller ??
      (_own ??= RawCalendarController(
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        mode: widget.mode,
        unit: widget.unit,
        selectedDate: widget.selectedDate,
        selectedRange: widget.selectedRange,
        currentDate: widget.currentDate,
      ));

  // The range last told: the controller changes with the month, the keyboard's
  // day and the pointer too.
  RawDateRange? _told;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _told = _controller.selectedRange;
    _controller.addListener(_onController);
    // Once the calendar stands, a week begins where the language has it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _told = _controller.selectedRange;
    });
  }

  @override
  void didUpdateWidget(CyberdeckCalendar old) {
    super.didUpdateWidget(old);
    final isOfNewUnit = widget.controller == null && old.unit != widget.unit;
    if (old.controller != widget.controller || isOfNewUnit) {
      (old.controller ?? _own)?.removeListener(_onController);
      if (isOfNewUnit) {
        _own?.dispose();
        _own = null;
      }
      _listen();
    }
  }

  void _onController() {
    final range = _controller.selectedRange;
    if (widget.mode == RawCalendarMode.range && range != _told) _tell(range);
  }

  void _tell(RawDateRange? range) {
    _told = range;
    widget.onRangeChanged?.call(range);
  }

  // A name pressed again is told again, as an option of a select is.
  void _named(RawDateRange _) {
    final range = _controller.selectedRange;
    if (!identical(range, _told)) _tell(range);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      widget.style,
      theme.calendarStyle,
      theme.cardStyle,
    ], const {});
    final frame = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    // Opened over a page it is raised with a dark edge, as a menu and a popover
    // are: a card's colour and line don't part it from the card it covers.
    final over = _CalendarRoom.over(context);
    final frameBorder = over ? cyberdeckWholeEdge(theme, frame) : frame;
    final ground = layered.backgroundColor ?? (over ? c.raised : c.surface);
    final side = cyberdeckStateSide(
      layered,
      over ? c.fillEdge : c.edge,
      theme.stroke * (over ? 1.5 : 1),
    );
    Widget cell(
      RawCalendarDayDetails day,
      Set<WidgetState> states, {
      Widget? days,
    }) {
      final cell = _DayCell(
        day: day,
        states: states,
        style: widget.style,
        layered: layered,
        ground: ground,
        days: days,
      );
      final opens =
          _controller.selectedDate == null && _controller.selectedRange == null
          ? day.isToday
          : _controller.mode == RawCalendarMode.range
          ? day.isRangeStart
          : day.selected;
      return opens && day.inMonth ? CyberdeckOpeningDay(child: cell) : cell;
    }

    final calendar = RawCalendarDatePicker(
      controller: _controller,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: _hasNumbers(_controller.unit, widget.showWeekNumbers),
      onChanged: widget.onChanged,
      headerBuilder: (context, header) => Padding(
        padding: const EdgeInsets.only(bottom: CyberdeckSpacing.small),
        child: Row(
          children: [
            CyberdeckIconButton(
              icon: cyberdeckGlyph(context, RawGlyph.chevronStart),
              semanticLabel: header.previousLabel,
              onPressed: header.previous,
            ),
            Expanded(
              child: Center(
                heightFactor: 1,
                child: _MonthName(header, ground: ground),
              ),
            ),
            CyberdeckIconButton(
              icon: cyberdeckGlyph(context, RawGlyph.chevronEnd),
              semanticLabel: header.nextLabel,
              onPressed: header.next,
            ),
          ],
        ),
      ),
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.only(bottom: CyberdeckSpacing.tight),
        child: Center(
          child: Text(
            upperCaseFor(label, Localizations.maybeLocaleOf(context)),
            semanticsLabel: label,
            style: theme.textTheme.mono.copyWith(
              fontSize: 11,
              color: c.textMuted,
            ),
          ),
        ),
      ),
      weekNumberBuilder: (context, number, label) => Center(
        heightFactor: 1,
        child: Text(
          label,
          maxLines: 1,
          style: theme.textTheme.mono.copyWith(
            fontSize: 11,
            color: c.textMuted,
          ),
        ),
      ),
      weekBuilder: (context, week, states, days) =>
          cell(week, states, days: days),
      dayBuilder: (context, day, states) => switch (day.unit) {
        RawCalendarUnit.day => cell(day, states),
        RawCalendarUnit.week => Center(
          child: _DayOfWeek(day: day, style: widget.style),
        ),
        // Where the page is as high as that of the days, it keeps its own
        // height.
        _ => Center(
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: cell(day, states),
          ),
        ),
      },
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ground,
        shape: frameBorder.copyWith(side: side),
      ),
      child: _CalendarRoom.scrolling(
        context,
        frame: frameBorder,
        rule: side.width,
        padding:
            layered.padding(dir) ??
            const EdgeInsets.all(CyberdeckSpacing.regular),
        child: widget.namedRanges.isEmpty
            ? calendar
            : CyberdeckNamedRanges(
                controller: _controller,
                ranges: widget.namedRanges,
                months: 1,
                width:
                    40.0 *
                    (_hasNumbers(_controller.unit, widget.showWeekNumbers)
                        ? 8
                        : 7),
                onChanged: _named,
                calendar: calendar,
              ),
      ),
    );
  }
}

// Whether a calendar for [unit] shows the numbers of the weeks.
bool _hasNumbers(RawCalendarUnit unit, bool? showWeekNumbers) => switch (unit) {
  RawCalendarUnit.day => showWeekNumbers ?? false,
  RawCalendarUnit.week => showWeekNumbers ?? true,
  _ => false,
};

// The name over the days. A press shows the months of the year, and another the
// years.
class _MonthName extends StatelessWidget {
  const _MonthName(this.header, {required this.ground});

  final RawCalendarHeaderDetails header;

  // The colour of the calendar.
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final name = DefaultTextStyle(
      style: cyberdeckLabelStyle(context, theme.textTheme.label),
      textAlign: TextAlign.center,
      child: cyberdeckCaps(context, Text(header.label)),
    );
    if (header.zoomOut == null) return name;
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    return RawButton(
      onPressed: header.zoomOut,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => CyberdeckPips(
        shown: states.contains(WidgetState.focused),
        color: c.focus,
        border: border,
        spec: const CyberdeckPipSpec.cut(4),
        child: CyberdeckSurface(
          style: const RawStyleOf([], {}),
          fill: cyberdeckTouchedFill(c, states, ground),
          edge: cyberdeckTouched(states) ? c.line : ground,
          width: theme.stroke,
          foreground: c.text,
          border: border,
          builder: (context, _) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.small,
              ),
              child: Center(widthFactor: 1, heightFactor: 1, child: name),
            ),
          ),
        ),
      ),
    );
  }
}

// Whether [day] is a block in the fill colour: it is chosen, or the first or the
// last of a range. All days of a chosen week are.
bool _isPicked(RawCalendarDayDetails day) => day.unit == RawCalendarUnit.day
    ? day.selected || day.isRangeStart || day.isRangeEnd
    : day.isChosen;

// The number of [day], or the name of a month, a quarter or a year.
Widget _figure(
  BuildContext context,
  RawCalendarDayDetails day,
  RawStyleOf own,
  Color ink,
) => Text(
  day.label,
  maxLines: 1,
  softWrap: false,
  style: cyberdeckTextOf(
    CyberdeckTheme.of(context).textTheme.mono.copyWith(
      fontSize: 13,
      fontWeight: _isPicked(day) || day.isToday
          ? FontWeight.w700
          : FontWeight.w400,
      color: ink,
    ),
    own.textStyle,
  ),
);

Color _inkOf(
  CyberdeckColors c,
  RawCalendarDayDetails day, {
  required bool isOnFill,
}) => !day.enabled
    ? c.textFaint
    : isOnFill
    ? c.onFill
    : day.inMonth
    ? c.text
    : c.textFaint;

// A day of a week that is one button. Today is outlined.
class _DayOfWeek extends StatelessWidget {
  const _DayOfWeek({required this.day, required this.style});

  final RawCalendarDayDetails day;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final isOnFill = _isPicked(day) && cyberdeckMarkOf(theme, true) == null;
    return SizedBox(
      width: 30,
      height: 26,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: cyberdeckBorder(theme, RawCorner.extraSmall).copyWith(
            side: day.isToday
                ? BorderSide(
                    color: isOnFill ? c.onFill : c.line,
                    width: theme.stroke * 1.5,
                  )
                : BorderSide.none,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _figure(
              context,
              day,
              RawStyleOf([style, theme.calendarStyle], const {}),
              _inkOf(c, day, isOnFill: isOnFill),
            ),
          ),
        ),
      ),
    );
  }
}

// A day, or a week with its [days], or a month, a quarter or a year, which is a
// longer block.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.states,
    required this.style,
    required this.layered,
    required this.ground,
    required this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final CyberdeckStyle? style;

  // The style of the calendar, and its colour.
  final RawStyleOf layered;
  final Color ground;

  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    final picked = _isPicked(day);
    final own = RawStyleOf(
      [style, theme.calendarStyle],
      day.unit == RawCalendarUnit.day || picked
          ? states
          : states.difference(const {WidgetState.selected}),
    );
    final mark = cyberdeckMarkOf(theme, picked);
    final chosen = picked && mark == null;
    final inSpan = day.inRange && !picked;
    final rest = cyberdeckMarkedFill(theme, mark != null, ground);
    final fill = chosen
        ? c.fill
        : inSpan
        ? c.fill.withValues(alpha: 0.22)
        : cyberdeckStateFill(
            own,
            states,
            rest: rest,
            stated: cyberdeckTouchedFill(c, states, rest),
          );
    // Under the pointer or a press a day's box is outlined, as a button's; a
    // chosen day keeps its block.
    final touched = !chosen && day.enabled && cyberdeckTouched(states);
    final isToday = day.isToday && days == null;
    return RawTapTargetPadding(
      child: CyberdeckPips(
        // While the grid holds the keyboard: the day it would move from is not
        // marked at rest.
        shown: states.contains(WidgetState.focused),
        color: c.focus,
        border: border,
        spec: const CyberdeckPipSpec.cut(4),
        child: CyberdeckSurface(
          style: layered,
          fill: fill,
          edge: chosen
              ? c.fillEdge
              : isToday || touched
              ? c.line
              : rest,
          width: theme.stroke * (chosen || isToday ? 1.5 : 1),
          foreground: _inkOf(c, day, isOnFill: chosen),
          border: border,
          builder: (context, ink) => CustomPaint(
            foregroundPainter: mark,
            child: SizedBox(
              height: cyberdeckIndicatorSize(
                own,
                Size(0, own.minimumSize?.height ?? 36),
              ).height,
              child: switch (days) {
                final days? => days,
                _ when day.unit == RawCalendarUnit.day => Center(
                  child: _figure(context, day, own, ink),
                ),
                _ => Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.tight,
                      ),
                      child: _figure(context, day, own, ink),
                    ),
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

// The height a calendar opened from a field has beside it. The month scrolls
// inside its frame where it is taller; one on a page stands at its own height.
class _CalendarRoom extends InheritedWidget {
  const _CalendarRoom({required this.height, required super.child});

  final double height;

  // Whether [context]'s calendar opened over the page.
  static bool over(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CalendarRoom>() != null;

  // [child] in [padding], scrolling between the [rule]s of its [frame] round
  // [context]'s calendar.
  static Widget scrolling(
    BuildContext context, {
    required ShapeBorder frame,
    required double rule,
    required EdgeInsets padding,
    required Widget child,
  }) {
    final room = context.dependOnInheritedWidgetOfExactType<_CalendarRoom>();
    if (room == null) return Padding(padding: padding, child: child);
    final inside = EdgeInsets.symmetric(
      vertical: math.min(rule, math.min(padding.top, padding.bottom)),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: room.height),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: frame,
          textDirection: Directionality.of(context),
        ),
        child: Padding(
          padding: inside,
          child: CyberdeckDayScroll(padding: padding - inside, child: child),
        ),
      ),
    );
  }

  @override
  bool updateShouldNotify(_CalendarRoom old) => height != old.height;
}

/// A field for a day, which opens a [CyberdeckCalendar].
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// ```dart
/// CyberdeckDatePicker(labelText: 'Date started', value: DateTime(2026, 11, 23), firstDate: DateTime(2020), lastDate: DateTime(2030), onChanged: (_) {})
/// ```
class CyberdeckDatePicker extends StatelessWidget {
  /// A field with the day [value].
  const CyberdeckDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.labelText,
    this.hintText,
    this.errorText,
    this.label,
    this.hint,
    this.error,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the new day; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// takes that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// The label above it.
  final String? labelText;

  /// Shown while there is no [value]; null takes
  /// [RawPickerWords.datePickerHelpText], in the app's language.
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while there is no [value], in place of [hintText].
  final Widget? hint;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// The style of the field, over [CyberdeckThemeData.selectStyle], as
  /// [CyberdeckSelect.style]. Also uses `overlayColor`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The style of its calendar, as [CyberdeckCalendar.style].
  final CyberdeckStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final isError =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final hintWords =
        hintText ?? cyberdeckSemanticLabelOf(hint) ?? words.datePickerHelpText;
    final named = labelText ?? cyberdeckSemanticLabelOf(label) ?? hintWords;
    final shownLabel = label ?? (labelText == null ? null : Text(labelText!));
    final formatted = value == null
        ? null
        : RawPeriodWords.of(context).dateLabel(
            value!,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    final numbers = _hasNumbers(unit, showWeekNumbers);
    final picker = RawPopover(
      motion: RawMotion.none,
      semanticLabel: named,
      // The month takes the side that holds it whole, above the field near
      // the screen's foot; where neither does (a phone on its side), the
      // roomier one, and scrolls there.
      placement: RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: 340 + (numbers ? _numbersWidth : 0),
        fit: RawPopoverFit.whole,
      ),
      // The label stands in the anchor, so a month that opens above the
      // field opens above its label too, never over it.
      anchorBuilder: (context, anchor) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shownLabel != null)
            // The picker's button says the label; the drawn one is silent.
            ExcludeSemantics(
              child: CyberdeckFieldLabel(
                shownLabel,
                enabled: enabled,
                isError: isError,
              ),
            ),
          RawButton(
            mouseCursor: cyberdeckCursor([style, theme.selectStyle]),
            onPressed: enabled ? anchor.toggle : null,
            semanticLabel: named,
            semanticValue: formatted ?? hintWords,
            expanded: enabled ? anchor.isOpen : null,
            // The field's words are its value: heard once, from the value.
            excludeSemantics: true,
            isError: isError,
            builder: (context, states, _) {
              final focused = states.contains(WidgetState.focused);
              final layered = RawStyleOf(
                [style, theme.selectStyle],
                {...states, if (isError) WidgetState.error},
              );
              final (:border, :defaultCut) = cyberdeckCut(
                theme,
                RawCorner.medium,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
              );
              final edge = !enabled
                  ? c.rule
                  : isError
                  ? c.danger
                  : (anchor.isOpen || focused || cyberdeckTouched(states))
                  ? c.line
                  : c.edge;
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  // The pips keep the focus colour in error, so focus reads
                  // against the danger rim.
                  color: c.focus,
                  border: border,
                  isField: true,
                  isError: isError,
                  spec: CyberdeckPipSpec.cut(defaultCut),
                  child: CyberdeckSurface(
                    style: layered,
                    fill:
                        layered.backgroundColor ??
                        (enabled
                            ? cyberdeckStateFill(
                                layered,
                                states,
                                rest: c.well,
                                stated: cyberdeckTouchedFill(c, states, c.well),
                              )
                            : c.disabled),
                    edge: cyberdeckStateEdge(
                      layered,
                      edge,
                      errorColor: c.danger,
                    ),
                    width:
                        layered.side?.width ??
                        theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                    foreground: !enabled || formatted == null
                        ? c.textFaint
                        : layered.foregroundColor ?? c.text,
                    border: border,
                    builder: (context, fg) => CustomPaint(
                      foregroundPainter: cyberdeckFieldClamps(
                        theme,
                        states,
                        border: border,
                        direction: Directionality.of(context),
                        isError: isError,
                        enabled: enabled,
                      ),
                      child: cyberdeckSized(
                        layered,
                        RawControlBox(
                          minHeight: cyberdeckGrownHeight(
                            context,
                            layered.minimumSize?.height ?? theme.controlHeight,
                          ),
                          child: Stack(
                            fit: StackFit.passthrough,
                            children: [
                              if (isError) cyberdeckErrorCap(context, border),
                              Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    EdgeInsets.symmetric(
                                      horizontal: cyberdeckFieldInset(theme),
                                    ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: cyberdeckText(
                                        context,
                                        formatted == null
                                            ? hint ?? Text(hintWords)
                                            : Text(formatted),
                                        overflow: TextOverflow.ellipsis,
                                        style: cyberdeckTextOf(
                                          theme.textTheme.body.copyWith(
                                            color: fg,
                                          ),
                                          layered.textStyle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: CyberdeckSpacing.small,
                                    ),
                                    cyberdeckGlyph(
                                      context,
                                      RawGlyph.calendar,
                                      size: layered.iconSize ?? 16,
                                      color: enabled
                                          ? c.textMuted
                                          : c.textFaint,
                                    ),
                                    if (isError)
                                      const SizedBox(
                                        width: cyberdeckErrorCapWidth,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: _CalendarRoom(
          height: info.maxSize.height,
          child: SizedBox(
            width: _monthWidth(info, hasNumbers: numbers),
            child: CyberdeckCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: value,
              unit: unit,
              currentDate: currentDate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              style: _openedMonth(theme, calendarStyle),
              onChanged: (d) {
                info.close();
                onChanged?.call(d);
              },
            ),
          ),
        ),
      ),
    );
    return cyberdeckErrorField(
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: picker,
    );
  }
}

// How much wider a month is with the numbers of its weeks.
const double _numbersWidth = 32;

// A month opened over a page is as wide as a field of about its width, as a
// phone's is.
double _monthWidth(RawPopoverInfo info, {required bool hasNumbers}) {
  final field = info.anchorRect.width;
  final own = 312.0 + (hasNumbers ? _numbersWidth : 0);
  return field > own && field <= own + 28 ? field : own;
}

// A month opened over a page has its whole edge. A card's may be its corners
// alone; over other parts one couldn't tell where such a panel ends. What the
// app gives a calendar itself stays.
CyberdeckStyle? _openedMonth(CyberdeckThemeData theme, CyberdeckStyle? style) {
  final own = RawStyleOf([style, theme.calendarStyle], const {}).shape;
  final card = RawStyleOf([theme.cardStyle], const {}).shape;
  if (own != null ||
      card is! CyberdeckCutBorder ||
      card.line != CyberdeckLineStyle.brackets) {
    return style;
  }
  return (style ?? const CyberdeckStyle()).copyWith(
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder.from(card.corner, line: theme.lineStyle),
    ),
  );
}

/// A field for a range of days, which opens a [CyberdeckCalendar].
/// With [unit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// CyberdeckDateRangePicker(labelText: 'Reading sprint', value: RawDateRange(DateTime(2026, 11, 20), DateTime(2026, 11, 27)), firstDate: DateTime(2025), lastDate: DateTime(2030), onChanged: (_) {})
/// ```
class CyberdeckDateRangePicker extends StatelessWidget {
  /// A field with the range [value].
  const CyberdeckDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.labelText,
    this.hintText,
    this.label,
    this.hint,
    this.errorText,
    this.style,
    this.calendarStyle,
  });

  /// The chosen range; null for none.
  final RawDateRange? value;

  /// Called with the new range; null disables it.
  final ValueChanged<RawDateRange?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// takes that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// The label above it.
  final String? labelText;

  /// Shown while there is no [value].
  final String? hintText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while there is no [value], in place of [hintText].
  final Widget? hint;

  /// The error text under it.
  final String? errorText;

  /// The style of the field, over [CyberdeckThemeData.selectStyle], as
  /// [CyberdeckSelect.style]. Also uses `overlayColor`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The style of its calendar, as [CyberdeckCalendar.style].
  final CyberdeckStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final isError = errorText != null || RawInputDecorator.isErrorOf(context);
    final hintWords = hintText ?? cyberdeckSemanticLabelOf(hint);
    final named = labelText ?? cyberdeckSemanticLabelOf(label) ?? hintWords;
    final shownLabel = label ?? (labelText == null ? null : Text(labelText!));
    final shownHint = hint ?? (hintText == null ? null : Text(hintText!));
    final end = value?.end;
    final date = words.formatMediumDate;
    final formatted = value == null
        ? null
        : unit != RawCalendarUnit.day
        ? RawPeriodWords.of(context).rangeLabel(
            value!,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          )
        : end == null
        ? date(value!.start)
        : '${date(value!.start)} – ${date(end)}';
    final numbers = _hasNumbers(unit, showWeekNumbers);
    final beside = namedRanges.isEmpty ? 0.0 : CyberdeckNamedRanges.room;
    final month = 312 + (numbers ? _numbersWidth : 0);
    final picker = RawPopover(
      motion: RawMotion.none,
      semanticLabel: named,
      // The month takes the side that holds it whole, above the field near
      // the screen's foot; where neither does (a phone on its side), the
      // roomier one, and scrolls there.
      placement: RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: month + 28 + beside,
        fit: RawPopoverFit.whole,
      ),
      // The label stands in the anchor, so a month that opens above the
      // field opens above its label too, never over it.
      anchorBuilder: (context, anchor) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shownLabel != null)
            // The picker's button says the label; the drawn one is silent.
            ExcludeSemantics(
              child: CyberdeckFieldLabel(
                shownLabel,
                enabled: enabled,
                isError: isError,
              ),
            ),
          RawButton(
            mouseCursor: cyberdeckCursor([style, theme.selectStyle]),
            onPressed: enabled ? anchor.toggle : null,
            semanticLabel: named,
            semanticValue: formatted ?? hintWords,
            expanded: enabled ? anchor.isOpen : null,
            // The field's words are its value: heard once, from the value.
            excludeSemantics: true,
            isError: isError,
            builder: (context, states, _) {
              final focused = states.contains(WidgetState.focused);
              final layered = RawStyleOf(
                [style, theme.selectStyle],
                {...states, if (isError) WidgetState.error},
              );
              final (:border, :defaultCut) = cyberdeckCut(
                theme,
                RawCorner.medium,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
              );
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: c.focus,
                  border: border,
                  isField: true,
                  isError: isError,
                  spec: CyberdeckPipSpec.cut(defaultCut),
                  child: CyberdeckSurface(
                    style: layered,
                    fill:
                        layered.backgroundColor ??
                        (enabled
                            ? cyberdeckStateFill(
                                layered,
                                states,
                                rest: c.well,
                                stated: cyberdeckTouchedFill(c, states, c.well),
                              )
                            : c.disabled),
                    edge: cyberdeckStateEdge(
                      layered,
                      isError
                          ? c.danger
                          : (anchor.isOpen ||
                                    focused ||
                                    cyberdeckTouched(states)
                                ? c.line
                                : c.edge),
                      errorColor: c.danger,
                    ),
                    width:
                        layered.side?.width ??
                        theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                    foreground: !enabled || formatted == null
                        ? c.textFaint
                        : layered.foregroundColor ?? c.text,
                    border: border,
                    builder: (context, fg) => CustomPaint(
                      foregroundPainter: cyberdeckFieldClamps(
                        theme,
                        states,
                        border: border,
                        direction: Directionality.of(context),
                        isError: isError,
                        enabled: enabled,
                      ),
                      child: cyberdeckSized(
                        layered,
                        RawControlBox(
                          minHeight: cyberdeckGrownHeight(
                            context,
                            layered.minimumSize?.height ?? theme.controlHeight,
                          ),
                          child: Stack(
                            fit: StackFit.passthrough,
                            children: [
                              if (isError) cyberdeckErrorCap(context, border),
                              Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    EdgeInsets.symmetric(
                                      horizontal: cyberdeckFieldInset(theme),
                                      // Two lines keep clear of its edges.
                                      vertical: end == null
                                          ? 0
                                          : MediaQuery.textScalerOf(context)
                                                .scale(4),
                                    ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: cyberdeckText(
                                        context,
                                        formatted == null
                                            ? shownHint ?? const Text('')
                                            : Text(
                                                end == null ||
                                                        unit !=
                                                            RawCalendarUnit.day
                                                    ? formatted
                                                    : rangeWords(
                                                        context,
                                                        date(value!.start),
                                                        date(end),
                                                      ),
                                              ),
                                        // A range is shown whole.
                                        maxLines: end == null ? 1 : 4,
                                        overflow: TextOverflow.ellipsis,
                                        style: cyberdeckTextOf(
                                          theme.textTheme.body.copyWith(
                                            color: fg,
                                          ),
                                          layered.textStyle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: CyberdeckSpacing.small,
                                    ),
                                    cyberdeckGlyph(
                                      context,
                                      CyberdeckGlyph.dateRange,
                                      size: layered.iconSize ?? 16,
                                      color: enabled
                                          ? c.textMuted
                                          : c.textFaint,
                                    ),
                                    if (isError)
                                      const SizedBox(
                                        width: cyberdeckErrorCapWidth,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: _CalendarRoom(
          height: info.maxSize.height,
          child: SizedBox(
            // A month, and what stands beside it where the window has the room.
            width: info.maxSize.width >= month + beside
                ? month + beside
                : _monthWidth(info, hasNumbers: numbers),
            child: CyberdeckCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              mode: RawCalendarMode.range,
              selectedRange: value,
              unit: unit,
              currentDate: currentDate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              namedRanges: namedRanges,
              style: _openedMonth(theme, calendarStyle),
              onRangeChanged: (r) {
                onChanged?.call(r);
                if (r != null && r.isComplete) info.close();
              },
            ),
          ),
        ),
      ),
    );
    return cyberdeckErrorField(
      errorText: errorText,
      enabled: enabled,
      child: picker,
    );
  }
}

/// A field for a time, which is typed or changed with the arrow keys.
///
/// ```dart
/// CyberdeckTimePicker(labelText: 'Reminder', value: const RawTimeOfDay(hour: 20, minute: 30), onChanged: (_) {})
/// ```
class CyberdeckTimePicker extends StatelessWidget {
  /// A field with the time [value].
  const CyberdeckTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.alwaysUse24HourFormat,
    this.errorText,
    this.style,
  });

  /// The time; null for none.
  final RawTimeOfDay? value;

  /// Called with the new time; null disables it.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Whether it has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The error text under it.
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// Its style, over [CyberdeckThemeData.timePickerStyle] and
  /// [CyberdeckThemeData.textFieldStyle]. Also uses `iconSize`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final layered = RawStyleOf(
      [style, theme.timePickerStyle, theme.textFieldStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final segBorder = cyberdeckBorder(theme, RawCorner.extraSmall);
    final digits = cyberdeckTextOf(theme.textTheme.mono, layered.textStyle);
    final field = RawTimeField(
      value: value,
      onChanged: onChanged,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      semanticLabel:
          labelText ??
          cyberdeckSemanticLabelOf(label) ??
          RawWidgetsLocalizations.of(context).timePickerDialHelpText,
      frameBuilder: (context, states, segments) {
        final focused = states.contains(WidgetState.focused);
        // Its own error or a field's round it, as the text field reads it.
        final wrong = RawInputDecorator.isErrorOf(context);
        return CyberdeckPips(
          shown: focused,
          color: c.focus,
          border: border,
          isField: true,
          isError: wrong,
          spec: const CyberdeckPipSpec.cut(10),
          child: CyberdeckSurface(
            style: layered,
            fill: enabled ? layered.backgroundColor ?? c.well : c.disabled,
            edge: cyberdeckStateEdge(
              layered.at(states),
              !enabled
                  ? c.rule
                  : wrong
                  ? c.danger
                  : focused
                  ? c.line
                  : c.edge,
              errorColor: c.danger,
            ),
            width:
                layered.side?.width ??
                theme.stroke * (focused || wrong ? 1.5 : 1),
            foreground: enabled ? c.text : c.textFaint,
            border: border,
            builder: (context, _) => CustomPaint(
              foregroundPainter: cyberdeckFieldClamps(
                theme,
                states,
                border: border,
                direction: Directionality.of(context),
                isError: wrong,
                enabled: enabled,
              ),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  if (wrong) cyberdeckErrorCap(context, border),
                  Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.small,
                        ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        segments,
                        const SizedBox(width: CyberdeckSpacing.small),
                        cyberdeckGlyph(
                          context,
                          RawGlyph.clock,
                          size: layered.iconSize ?? 16,
                          color: enabled ? c.textMuted : c.textFaint,
                        ),
                        if (wrong)
                          const SizedBox(width: cyberdeckErrorCapWidth),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      literalBuilder: (context, literal) =>
          Text(literal, style: digits.copyWith(color: c.textMuted)),
      segmentBuilder: (context, seg) {
        final focused = seg.states.contains(WidgetState.focused);
        return RawTapTargetPadding(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: focused ? c.fill : c.well.withValues(alpha: 0),
              shape: segBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.tight,
                vertical: CyberdeckSpacing.tight,
              ),
              child: Text(
                seg.text,
                style: digits.copyWith(
                  fontWeight: FontWeight.w700,
                  color: focused
                      ? c.onFill
                      : seg.isPlaceholder
                      ? c.textFaint
                      : layered.foregroundColor ?? c.text,
                ),
              ),
            ),
          ),
        );
      },
    );
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    final isError = errorText != null || RawInputDecorator.isErrorOf(context);
    return cyberdeckErrorField(
      errorText: errorText,
      enabled: enabled,
      child: shown == null
          ? field
          : cyberdeckSized(
              layered,
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The field's group says the label; the drawn one is silent.
                  ExcludeSemantics(
                    child: CyberdeckFieldLabel(
                      shown,
                      enabled: enabled,
                      isError: isError,
                    ),
                  ),
                  field,
                ],
              ),
            ),
    );
  }
}

/// A wheel that turns to choose one of a few values.
///
/// ```dart
/// CyberdeckWheelPicker(items: const [Text('12 books'), Text('24 books'), Text('36 books')], selectedIndex: 1, onChanged: (_) {})
/// ```
class CyberdeckWheelPicker extends StatelessWidget {
  /// A wheel with [items].
  const CyberdeckWheelPicker({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The rows in their order.
  final List<Widget> items;

  /// The index of the chosen row.
  final int selectedIndex;

  /// Called with the index when the wheel stops; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.wheelPickerStyle] and
  /// [CyberdeckThemeData.cardStyle]. `foregroundColor` is for the chosen row;
  /// the height of `minimumSize` is 168 by default. Doesn't use `padding`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.wheelPickerStyle, theme.cardStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.backgroundColor ?? c.surface,
        shape: border.copyWith(
          side: cyberdeckStateSide(layered, c.edge, theme.stroke),
        ),
      ),
      child: SizedBox(
        height: cyberdeckIndicatorSize(
          layered,
          Size(0, layered.minimumSize?.height ?? 168),
        ).height,
        child: RawPicker(
          itemExtent: 36,
          visibleItemCount: 5,
          semanticLabel: semanticLabel,
          selection: [selectedIndex.clamp(0, items.length - 1)],
          columns: (_) => [
            RawPickerColumn(
              itemCount: items.length,
              itemLabel: (i) =>
                  cyberdeckSemanticLabelOf(items[i]) ??
                  RawWidgetsLocalizations.of(context).formatDecimal(i + 1),
            ),
          ],
          onChanged: onChanged == null ? null : (sel) => onChanged!(sel.first),
          columnBuilder: (context, details, wheel) => Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: SizedBox(
                  height: details.itemExtent,
                  width: double.infinity,
                  // The keyboard on the wheel pips the band its choice
                  // stands in.
                  child: CyberdeckPips(
                    shown: details.states.contains(WidgetState.focused),
                    color: c.focus,
                    border: const RoundedRectangleBorder(),
                    spec: const CyberdeckPipSpec.cut(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.fill.withValues(alpha: 0.16),
                        border: Border.symmetric(
                          horizontal: BorderSide(
                            color: c.fillEdge,
                            width: theme.stroke * 1.5,
                          ),
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              wheel,
            ],
          ),
          itemBuilder: (context, item) => Center(
            child: cyberdeckText(
              context,
              items[item.index],
              style: cyberdeckTextOf(
                theme.textTheme.mono.copyWith(
                  fontWeight: item.selected ? FontWeight.w700 : FontWeight.w400,
                  color: item.selected
                      ? layered.foregroundColor ?? c.text
                      : c.textMuted,
                ),
                layered.textStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An area for choosing a colour, with a bar for the hue and the colour's hex
/// code.
///
/// ```dart
/// CyberdeckColorPicker(value: const Color(0xFFF3EE00), onChanged: (_) {})
/// ```
class CyberdeckColorPicker extends StatefulWidget {
  /// A colour picker with [value].
  const CyberdeckColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour; null disables it.
  final ValueChanged<Color>? onChanged;

  /// Whether there is a bar for the opacity.
  final bool showAlpha;

  /// Its style, over [CyberdeckThemeData.colorPickerStyle] and
  /// [CyberdeckThemeData.cardStyle]. `textStyle` is for the hex code. Doesn't
  /// use `foregroundColor`. Also uses `depth`, `shadows`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  State<CyberdeckColorPicker> createState() => _CyberdeckColorPickerState();
}

class _CyberdeckColorPickerState extends State<CyberdeckColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_notify);
  }

  @override
  void didUpdateWidget(CyberdeckColorPicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && _controller.color != widget.value) {
      _controller.color = widget.value;
    }
  }

  void _notify() => widget.onChanged?.call(_controller.color);

  @override
  void dispose() {
    _controller.removeListener(_notify);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [widget.style, theme.colorPickerStyle, theme.cardStyle],
      {if (widget.onChanged == null) WidgetState.disabled},
    );
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: border.copyWith(
            side: cyberdeckStateSide(layered, c.edge, theme.stroke),
          ),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(CyberdeckSpacing.regular),
          child: ValueListenableBuilder<HSVColor>(
            valueListenable: _controller,
            builder: (context, hsv, _) {
              final col = hsv.toColor();
              final hex =
                  '#${col.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IgnorePointer(
                    ignoring: widget.onChanged == null,
                    child: ExcludeFocus(
                      excluding: widget.onChanged == null,
                      child: RawColorPicker(
                        controller: _controller,
                        showAlpha: widget.showAlpha,
                        areaHeight: 140,
                        layoutBuilder: (context, parts) => Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, p) in parts.indexed) ...[
                              if (i > 0)
                                const SizedBox(height: CyberdeckSpacing.small),
                              p,
                            ],
                          ],
                        ),
                        areaBuilder: (context, area) {
                          final pure = HSVColor.fromAHSV(
                            1,
                            area.color.hue,
                            1,
                            1,
                          ).toColor();
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: c.edge),
                              gradient: RawLinearGradient(
                                colors: [const Color(0xFFFFFFFF), pure],
                              ),
                            ),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RawLinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x00000000),
                                    Color(0xFF000000),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        areaThumbBuilder: (context, area) => SizedBox.square(
                          dimension: 18,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: area.color.toColor(),
                              border: Border.all(
                                color: area.states.contains(WidgetState.focused)
                                    ? c.focus
                                    : const Color(0xFFFFFFFF),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        trackBuilder: (context, channel, color) => SizedBox(
                          height: 16,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: c.edge),
                              gradient: channel == RawColorChannel.hue
                                  ? const RawLinearGradient(
                                      colors: [
                                        Color(0xFFFF0000),
                                        Color(0xFFFFFF00),
                                        Color(0xFF00FF00),
                                        Color(0xFF00FFFF),
                                        Color(0xFF0000FF),
                                        Color(0xFFFF00FF),
                                        Color(0xFFFF0000),
                                      ],
                                    )
                                  : RawLinearGradient(
                                      colors: [
                                        color.toColor().withValues(alpha: 0),
                                        color.toColor().withValues(alpha: 1),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                        thumbBuilder: (context, states) => CyberdeckSurface(
                          style: layered,
                          fill: c.raised,
                          edge: states.contains(WidgetState.focused)
                              ? c.focus
                              : c.fillEdge,
                          width: 2,
                          foreground: c.text,
                          border: cyberdeckBorder(theme, RawCorner.extraSmall),
                          builder: (context, _) =>
                              const SizedBox(width: 14, height: 22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: CyberdeckSpacing.medium),
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: col,
                          border: Border.all(color: c.edge),
                        ),
                      ),
                      const SizedBox(width: CyberdeckSpacing.small),
                      Text(
                        hex,
                        style: cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          layered.textStyle,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
