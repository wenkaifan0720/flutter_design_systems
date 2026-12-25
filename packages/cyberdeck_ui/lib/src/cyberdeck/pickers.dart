/// Cyberdeck's date, time, wheel, and color pickers built on ui_core's
/// headless behaviours: [CyberdeckCalendar], [CyberdeckDatePicker],
/// [CyberdeckDateRangePicker], [CyberdeckTimePicker], [CyberdeckWheelPicker],
/// and [CyberdeckColorPicker].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'day_scroll.dart';
import 'error_cap.dart';
import 'error_field.dart';
import 'label.dart';
import 'text_field.dart';
import 'theme.dart';
import 'touched.dart';

/// An inline cut-grid calendar built on ui_core's [RawCalendarDatePicker].
/// Chosen days invert into the fill text colour; keyboard focus draws corner pips.
///
/// ```dart
/// CyberdeckCalendar(firstDate: DateTime(2025), lastDate: DateTime(2027), selectedDate: DateTime(2026, 11, 23), onChanged: (_) {})
/// ```
class CyberdeckCalendar extends StatefulWidget {
  /// A single-date or range calendar.
  const CyberdeckCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.selectedDate,
    this.selectedRange,
    this.mode = RawCalendarMode.single,
    this.controller,
    this.onChanged,
    this.onRangeChanged,
    this.style,
  });

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Initially selected single date.
  final DateTime? selectedDate;

  /// Initially selected date range (when [mode] is [RawCalendarMode.range]).
  final RawDateRange? selectedRange;

  /// Selection mode (`single`, `range`, or `multi`).
  final RawCalendarMode mode;

  /// Optional external calendar controller.
  final RawCalendarController? controller;

  /// Called when a single day is selected.
  final ValueChanged<DateTime>? onChanged;

  /// Called when the selected range updates.
  final ValueChanged<RawDateRange?>? onRangeChanged;

  /// Overrides, over [CyberdeckThemeData.calendarStyle] and
  /// [CyberdeckThemeData.cardStyle]: the frame's `fill`, `edge` or `side`,
  /// `shape`, `corners` and `padding`; a day's `overlay` by state,
  /// `minimumSize` height (36 by default) and `textStyle`. Chosen days are
  /// marked as [CyberdeckThemeData.selection] says.
  ///
  /// Reads only `fill`, `edge`, `overlay`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
        selectedDate: widget.selectedDate,
        selectedRange: widget.selectedRange,
      ));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
  }

  @override
  void didUpdateWidget(CyberdeckCalendar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onController);
      _controller.addListener(_onController);
    }
  }

  void _onController() {
    if (widget.mode == RawCalendarMode.range) {
      widget.onRangeChanged?.call(_controller.selectedRange);
    }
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
    final frameBorder = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final dayBorder = cyberdeckBorder(theme, RawCorner.extraSmall);
    final words = RawWidgetsLocalizations.of(context);
    final side = cyberdeckStateSide(layered, c.edge, theme.stroke);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.backgroundColor ?? c.surface,
        shape: frameBorder.copyWith(side: side),
      ),
      child: _CalendarRoom.scrolling(
        context,
        frame: frameBorder,
        rule: side.width,
        padding:
            layered.padding(dir) ??
            const EdgeInsets.all(CyberdeckSpacing.regular),
        child: RawCalendarDatePicker(
          controller: _controller,
          onChanged: widget.onChanged,
          headerBuilder: (context, header) => Padding(
            padding: const EdgeInsets.only(bottom: CyberdeckSpacing.small),
            child: Row(
              children: [
                CyberdeckIconButton(
                  icon: cyberdeckGlyph(context, RawGlyph.chevronStart),
                  semanticLabel: words.previousMonthTooltip,
                  onPressed: header.previous,
                ),
                Expanded(
                  child: Center(
                    child: DefaultTextStyle(
                      style: cyberdeckLabelStyle(
                        context,
                        theme.textTheme.label,
                      ),
                      child: cyberdeckCaps(context, Text(header.label)),
                    ),
                  ),
                ),
                CyberdeckIconButton(
                  icon: cyberdeckGlyph(context, RawGlyph.chevronEnd),
                  semanticLabel: words.nextMonthTooltip,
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
          dayBuilder: (context, day, states) {
            final own = RawStyleOf([widget.style, theme.calendarStyle], states);
            final picked = day.selected || day.isRangeStart || day.isRangeEnd;
            final mark = cyberdeckMarkOf(theme, picked);
            final chosen = picked && mark == null;
            final inSpan = day.inRange && !picked;
            final rest = cyberdeckMarkedFill(
              theme,
              mark != null,
              layered.backgroundColor ?? c.surface,
            );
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
            // Under the pointer or a press a day's box is outlined, as a
            // button's; a chosen day keeps its block.
            final touched = !chosen && day.enabled && cyberdeckTouched(states);
            final ink = !day.enabled
                ? c.textFaint
                : chosen
                ? c.onFill
                : day.inMonth
                ? c.text
                : c.textFaint;
            final cell = RawTapTargetPadding(
              child: CyberdeckPips(
                // While the grid holds the keyboard: the day it would move
                // from is not marked at rest.
                shown: states.contains(WidgetState.focused),
                color: c.focus,
                border: dayBorder,
                spec: const CyberdeckPipSpec.cut(4),
                child: CyberdeckSurface(
                  style: layered,
                  fill: fill,
                  edge: chosen
                      ? c.fillEdge
                      : day.isToday || touched
                      ? c.line
                      : rest,
                  width: theme.stroke * (chosen || day.isToday ? 1.5 : 1),
                  foreground: ink,
                  border: dayBorder,
                  builder: (context, fg) => CustomPaint(
                    foregroundPainter: mark,
                    child: SizedBox(
                      height: cyberdeckIndicatorSize(
                        own,
                        Size(0, own.minimumSize?.height ?? 36),
                      ).height,
                      child: Center(
                        child: Text(
                          '${day.date.day}',
                          style: cyberdeckTextOf(
                            theme.textTheme.mono.copyWith(
                              fontSize: 13,
                              fontWeight: picked || day.isToday
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: fg,
                            ),
                            own.textStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final opens =
                _controller.selectedDate == null &&
                    _controller.selectedRange == null
                ? day.isToday
                : _controller.mode == RawCalendarMode.range
                ? day.isRangeStart
                : day.selected;
            return opens && day.inMonth
                ? CyberdeckOpeningDay(child: cell)
                : cell;
          },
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

/// A cut date-picker field displaying the chosen day in the app's locale
/// (`RawWidgetsLocalizations.formatMediumDate`, e.g. `"Nov 23, 2026"` in
/// English) and opening a [CyberdeckCalendar] popover.
///
/// ```dart
/// CyberdeckDatePicker(labelText: 'Date started', value: DateTime(2026, 11, 23), firstDate: DateTime(2020), lastDate: DateTime(2030), onChanged: (_) {})
/// ```
class CyberdeckDatePicker extends StatelessWidget {
  /// A date picker field for [value].
  const CyberdeckDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.errorText,
    this.label,
    this.hint,
    this.error,
    this.style,
    this.calendarStyle,
  });

  /// Currently chosen date, or null.
  final DateTime? value;

  /// Called when a date is chosen; null disables the picker.
  final ValueChanged<DateTime?>? onChanged;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Optional label above the field.
  final String? labelText;

  /// The text shown while [value] is null.
  ///
  /// Null: the reader's word for it ([RawPickerWords.datePickerHelpText]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? hintText;

  /// Optional validation error message.
  final String? errorText;

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// What shows while [value] is null, any widget, in place of [hintText].
  final Widget? hint;

  /// What is wrong, any widget, in place of [errorText].
  final Widget? error;

  /// Overrides for the field, over [CyberdeckThemeData.selectStyle], as
  /// [CyberdeckSelect.style].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Overrides for the month it opens, as [CyberdeckCalendar.style].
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
    final formatted = value == null ? null : words.formatMediumDate(value!);
    final picker = RawPopover(
      semanticLabel: named,
      // The month takes the side that holds it whole, above the field near
      // the screen's foot; where neither does (a phone on its side), the
      // roomier one, and scrolls there.
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: 340,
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
                                    const EdgeInsets.symmetric(
                                      horizontal: CyberdeckSpacing.medium,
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
            width: 312,
            child: CyberdeckCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: value,
              style: calendarStyle,
              onChanged: (d) {
                info.close();
                onChanged?.call(d);
              },
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        picker,
        if (isError) CyberdeckFieldMessage(errorText: errorText, error: error),
      ],
    );
  }
}

/// A cut date-range picker field displaying start and end dates in the app's
/// locale (`RawWidgetsLocalizations.formatMediumDate`) and opening a range
/// [CyberdeckCalendar].
///
/// ```dart
/// CyberdeckDateRangePicker(labelText: 'Reading sprint', value: RawDateRange(DateTime(2026, 11, 20), DateTime(2026, 11, 27)), firstDate: DateTime(2025), lastDate: DateTime(2027), onChanged: (_) {})
/// ```
class CyberdeckDateRangePicker extends StatelessWidget {
  /// A date range picker field.
  const CyberdeckDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.label,
    this.hint,
    this.errorText,
    this.style,
    this.calendarStyle,
  });

  /// Selected range, or null.
  final RawDateRange? value;

  /// Called when the range changes; null disables the field.
  final ValueChanged<RawDateRange?>? onChanged;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Optional label above the field.
  final String? labelText;

  /// The text shown while [value] is null; null for none.
  final String? hintText;

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// What shows while [value] is null, any widget, in place of [hintText].
  final Widget? hint;

  /// What is wrong, under the field; it draws the field in error and says
  /// it is invalid. A [CyberdeckFormField] in error round it does the same.
  final String? errorText;

  /// Overrides for the field, over [CyberdeckThemeData.selectStyle], as
  /// [CyberdeckSelect.style].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Overrides for the month it opens, as [CyberdeckCalendar.style].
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
    final formatted = value == null
        ? null
        : value!.end == null
        ? words.formatMediumDate(value!.start)
        : '${words.formatMediumDate(value!.start)} – '
              '${words.formatMediumDate(value!.end!)}';
    final picker = RawPopover(
      semanticLabel: named,
      // The month takes the side that holds it whole, above the field near
      // the screen's foot; where neither does (a phone on its side), the
      // roomier one, and scrolls there.
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: 340,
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
                                    const EdgeInsets.symmetric(
                                      horizontal: CyberdeckSpacing.medium,
                                    ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: cyberdeckText(
                                        context,
                                        formatted == null
                                            ? shownHint ?? const Text('')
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
            width: 312,
            child: CyberdeckCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              mode: RawCalendarMode.range,
              selectedRange: value,
              style: calendarStyle,
              onRangeChanged: (r) {
                onChanged?.call(r);
                if (r != null && r.isComplete) info.close();
              },
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        picker,
        if (isError) CyberdeckFieldMessage(errorText: errorText),
      ],
    );
  }
}

/// A segmented locale-aware time input built on ui_core's [RawTimeField].
///
/// ```dart
/// CyberdeckTimePicker(labelText: 'Reminder', value: const RawTimeOfDay(hour: 20, minute: 30), onChanged: (_) {})
/// ```
class CyberdeckTimePicker extends StatelessWidget {
  /// A time input for [value].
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

  /// Current time of day, or null.
  final RawTimeOfDay? value;

  /// Called when the time updates; null disables input.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// Optional label above the field.
  final String? labelText;

  /// Overrides 12/24-hour clock display.
  final bool? alwaysUse24HourFormat;

  /// What is wrong, under the field; it draws the field in error and says
  /// it is invalid. A [CyberdeckFormField] in error round it does the same.
  final String? errorText;

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// Overrides, over [CyberdeckThemeData.timePickerStyle] and
  /// [CyberdeckThemeData.textFieldStyle]: the frame's `fill`, `edge` or
  /// `side`, `shape`, `corners`, `padding` and `iconSize`; the
  /// segments' `foreground` and `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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

/// A flat chamfered drum wheel selector built on ui_core's [RawPicker].
///
/// ```dart
/// CyberdeckWheelPicker(items: const [Text('12 books'), Text('24 books'), Text('36 books')], selectedIndex: 1, onChanged: (_) {})
/// ```
class CyberdeckWheelPicker extends StatelessWidget {
  /// A single-column wheel picker over [items].
  const CyberdeckWheelPicker({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// Each wheel row: any widget, set in the read-out surface; a screen reader
  /// hears a [Text]'s words.
  final List<Widget> items;

  /// Currently selected index.
  final int selectedIndex;

  /// Called when the selection settles; null disables interaction.
  final ValueChanged<int>? onChanged;

  /// Screen-reader name.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.wheelPickerStyle] and
  /// [CyberdeckThemeData.cardStyle]: `fill`, `edge` or `side`, `shape`,
  /// `corners`, `minimumSize` height (168 by default), `foreground` for the
  /// chosen row and `textStyle` for the rows.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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
                  cyberdeckSemanticLabelOf(items[i]) ?? '${i + 1}',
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

/// A flat cut color picker built on ui_core's [RawColorPicker] with a
/// saturation-value area, hue bar, and live mono hex readout.
///
/// ```dart
/// CyberdeckColorPicker(value: const Color(0xFFF3EE00), onChanged: (_) {})
/// ```
class CyberdeckColorPicker extends StatefulWidget {
  /// A color picker editing [value].
  const CyberdeckColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour shown; the picker follows a new one.
  final Color value;

  /// Called as the colour changes; null turns the picker off.
  final ValueChanged<Color>? onChanged;

  /// Whether to include an alpha channel slider.
  final bool showAlpha;

  /// Overrides, over [CyberdeckThemeData.colorPickerStyle] and
  /// [CyberdeckThemeData.cardStyle]: `fill`, `edge` or `side`, `shape`,
  /// `corners`, `padding`, `textStyle` for the hex read-out.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `depth`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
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
                              gradient: LinearGradient(
                                colors: [const Color(0xFFFFFFFF), pure],
                              ),
                            ),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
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
                                  ? const LinearGradient(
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
                                  : LinearGradient(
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
