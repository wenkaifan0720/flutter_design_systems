/// Pickers: a month as `cal` prints it, a date and a range of dates chosen
/// from one under a field, a time typed `hh:mm`, and a colour from an area
/// of half-block cells or the palette's sixteen.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/digits.dart';
import '../primitives/field_cursor.dart';
import '../primitives/list_open.dart';
import '../primitives/menu_marks.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/field_frame.dart';
import '../primitives/menu.dart';
import '../primitives/words.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'key_hint.dart';
import 'pane.dart';
import 'text_field.dart';

/// [date] as a terminal writes one, `2026-11-14`: year, month and day in
/// that order, in [localizations]' digits when given (Arabic's
/// `٢٠٢٦-١١-١٤`), else ASCII.
String termDate(DateTime date, {RawWidgetsLocalizations? localizations}) {
  final l = localizations;
  String figure(int n, int width) => l == null
      ? n.toString().padLeft(width, '0')
      : termDigits(l, n, width: width);
  return '${figure(date.year, 4)}-${figure(date.month, 2)}-'
      '${figure(date.day, 2)}';
}

// The date's form in the reader's placeholders: `yyyy-mm-dd`.
String _dateForm(RawWidgetsLocalizations l) =>
    '${l.dateFieldYearPlaceholder}-${l.dateFieldMonthPlaceholder}-'
    '${l.dateFieldDayPlaceholder}';

/// A month as `cal` prints it: the month's name between `‹` and `›`, the
/// weekdays in two letters, each day in its own cells, the chosen one in
/// inverse video, the keyboard's in brackets, today underlined, a range's
/// days on a shaded background. The arrows move by a day, Page Up and Down by
/// a month.
///
/// ```dart
/// TermCalendar(controller: calendar, onChanged: (day) => setState(() {}))
/// ```
class TermCalendar extends StatelessWidget {
  /// A calendar over [controller].
  const TermCalendar({
    super.key,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The shown month, the keyboard's day and the selection; the caller's
  /// to dispose.
  final RawCalendarController controller;

  /// Called with each day chosen.
  final ValueChanged<DateTime>? onChanged;

  /// How many months side by side.
  final int months;

  /// The days' focus; one given is the caller's to dispose.
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermComponentThemes.calendar]: `fill` (a
  /// chosen day), `foreground` (the days) and `edge` (the keyboard's day's
  /// brackets).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.calendar], const {});
    final floor = termMinTapTargetSize(context);
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final l = RawWidgetsLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        // A day holds its two figures and half a cell between it and the
        // next: in a month narrower than that at the reader's text the
        // calendar's text grows only as far as it fits, as Material's does.
        final fit = box.hasBoundedWidth
            ? math.max(1.0, box.maxWidth / months / 7 / theme.grid.cols(2.5))
            : double.infinity;
        final cap = math.min(_dayScaleCap, fit);
        return termSized(
          rest,
          RawCalendarDatePicker(
            mouseCursor: termStateCursor([
              style,
              TermTheme.of(context).components.calendar,
            ]),
            controller: controller,
            onChanged: onChanged,
            months: months,
            focusNode: focusNode,
            autofocus: autofocus,
            // Each day owns one seventh of the month. Its block and hit area
            // must stop at that column even when the user's text grows.
            // At large text in a narrow month the year goes under the month's
            // name, at the reader's size, rather than off the head.
            headerBuilder: (context, header) => _headSized(
              fit,
              (context) => ConstrainedBox(
                constraints: BoxConstraints(minHeight: floor.height),
                child: Row(
                  children: [
                    TermIconButton(
                      glyph: Text(
                        rtl
                            ? context.termGlyphs.chevronEnd
                            : context.termGlyphs.chevronStart,
                      ),
                      semanticLabel: l.previousMonthTooltip.toLowerCase(),
                      onPressed: header.previous,
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          header.label,
                          textAlign: TextAlign.center,
                          style: theme.boldStyle.merge(rest.textStyle),
                        ),
                      ),
                    ),
                    TermIconButton(
                      glyph: Text(
                        rtl
                            ? context.termGlyphs.chevronStart
                            : context.termGlyphs.chevronEnd,
                      ),
                      semanticLabel: l.nextMonthTooltip.toLowerCase(),
                      onPressed: header.next,
                    ),
                  ],
                ),
              ),
            ),
            // The weekdays and the days grow with the reader's text to twice its
            // size, as Material's calendar's do: past that a day's two figures
            // no longer fit its seventh of the month.
            weekdayBuilder: (context, weekday, label) => _daySized(
              cap,
              (context) => SizedBox(
                height: context.termGrid.lineHeight,
                child: Center(
                  child: ExcludeSemantics(
                    child: Text(
                      label.characters.take(2).toString(),
                      style: theme.dimStyle.merge(rest.textStyle),
                    ),
                  ),
                ),
              ),
            ),
            dayBuilder: (context, day, states) => _daySized(cap, (context) {
              final grid = context.termGrid;
              final own = RawStyleOf([
                style,
                theme.components.calendar,
              ], states);
              // The day a waiting range would end on is drawn as a finished
              // range's end is.
              final chosen =
                  states.contains(WidgetState.selected) ||
                  (day.isPreviewEnd && !day.isRangeStart);
              // The keys' day; in a date field's calendar the pointer opened, its
              // brackets wait for a key ([TermMenuMarks]): the chosen day alone
              // reads current.
              final focused =
                  states.contains(WidgetState.focused) &&
                  (TermMenuMarks.shownOf(context) ?? true);
              // The band runs unbroken from the start's middle to the end's,
              // across the gaps between the days.
              final banded = day.inRange || day.inPreview;
              final before = banded && !day.isRangeStart;
              final after = banded && !day.isRangeEnd && !day.isPreviewEnd;
              final band = theme.rule.withValues(alpha: 0.35);
              // The keys' day is the cursor: its block in the accent, a pair of
              // brackets cut out of its end cells; on the chosen day, hollow.
              // Held, a day is in inverse video, as a button's cells are; under
              // the pointer its number takes the accent.
              final held =
                  day.enabled &&
                  !chosen &&
                  !focused &&
                  states.contains(WidgetState.pressed);
              final ink = !day.enabled
                  ? theme.rule
                  : held
                  ? theme.background
                  : focused
                  ? (chosen ? theme.accent : theme.onAccent)
                  : chosen
                  ? theme.onAccent
                  : own.foregroundColor ??
                        termHoverTextColor(
                          theme,
                          day.inMonth ? theme.foreground : theme.dim,
                          states,
                        );
              final ground = held
                  ? theme.foreground
                  : chosen
                  ? own.backgroundColor ?? theme.accent
                  : null;
              return SizedBox(
                height: touch ? grid.lines(2) : grid.lineHeight,
                child: CustomPaint(
                  painter: before || after
                      ? _BandPainter(
                          color: band,
                          height: grid.lineHeight,
                          before: before,
                          after: after,
                          textDirection: Directionality.of(context),
                        )
                      : null,
                  // The day's own block: its number and a cell each side, as a
                  // terminal calendar marks it, however wide the column runs.
                  child: Center(
                    child: SizedBox(
                      width: grid.cols(4),
                      height: grid.lineHeight,
                      child: CustomPaint(
                        painter: focused
                            ? TermBracketPainter(
                                brackets: theme.brackets.cell,
                                glyphStyle: theme.textStyle,
                                cursorShape: theme.cursor.shape,
                                grid: grid,
                                color: theme.onAccent,
                                stroke: termStrokeWidth(theme, grid),
                                fill: ground,
                                cursor: 1,
                                cursorColor: own.sideColor ?? theme.cursorColor,
                                knockout: theme.onAccent,
                                hollow: chosen,
                              )
                            : null,
                        child: ColoredBox(
                          color: focused || ground == null
                              ? const Color(0x00000000)
                              : ground,
                          child: Center(
                            child: Text(
                              day.label.padLeft(2),
                              style:
                                  (day.isToday
                                          ? theme.boldStyle.merge(
                                              rest.textStyle,
                                            )
                                          : theme.textStyle.merge(
                                              rest.textStyle,
                                            ))
                                      .copyWith(
                                        color: ink,
                                        decoration: day.isToday
                                            ? TextDecoration.underline
                                            : null,
                                        decorationColor: ink,
                                      ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('months', months, defaultValue: 1));
  }
}

/// A date chosen under its field: the field in a frame, as a [TermSelect]
/// is, writing the date `2026-11-14`; pressed, a [TermCalendar] opens in
/// place under it, and a day chosen closes it.
///
/// ```dart
/// TermDatePicker(
///   labelText: 'freeze from',
///   value: freeze,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027),
///   onChanged: (d) => setState(() => freeze = d),
/// )
/// ```
class TermDatePicker extends StatefulWidget {
  /// A date field over [value].
  const TermDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.currentDate,
    this.style,
  });

  /// The date chosen, or null.
  final DateTime? value;

  /// Called with the day chosen; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What the date is.
  final String? labelText;

  /// The dim text while none is chosen.
  ///
  /// Null: the date's form in the reader's placeholders (`yyyy-mm-dd` in
  /// English, from [RawWidgetsLocalizations]); a string is shown as given.
  final String? hintText;

  /// Help under the frame.
  final String? helperText;

  /// What is wrong, in place of the help.
  final String? errorText;

  /// The label as a widget, in place of [labelText]'s text (see
  /// [TermTextField.label]).
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: the field is in error
  /// while it is given.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Overrides for the field, over the theme's [TermComponentThemes.select];
  /// the calendar reads [TermComponentThemes.calendar].
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  State<TermDatePicker> createState() => _TermDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _TermDatePickerState extends State<TermDatePicker> {
  late final RawCalendarController _calendar = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectedDate: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final l = RawWidgetsLocalizations.of(context);
    return _DateField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      words: value == null ? null : termDate(value, localizations: l),
      hintText: widget.hintText ?? _dateForm(l),
      enabled: widget.onChanged != null,
      style: widget.style,
      // Each opening starts the keys on the chosen day, wherever they were
      // left the last time.
      onOpen: () {
        final day = _calendar.selectedDate;
        if (day != null) _calendar.focus(day);
      },
      calendar: (close, days) => TermCalendar(
        controller: _calendar,
        focusNode: days,
        autofocus: true,
        onChanged: (day) {
          close();
          widget.onChanged?.call(day);
        },
      ),
    );
  }
}

/// A range of dates chosen under its field, `2026-11-02 → 2026-11-09`: the
/// first day pressed is its start, the next its end, the days between
/// shaded as the pointer moves; the end closes it.
///
/// ```dart
/// TermDateRangePicker(
///   labelText: 'window',
///   value: window,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027),
///   onChanged: (r) => setState(() => window = r),
/// )
/// ```
class TermDateRangePicker extends StatefulWidget {
  /// A range field over [value].
  const TermDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.currentDate,
    this.style,
  });

  /// The range chosen, or null.
  final RawDateRange? value;

  /// Called with the range once its end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What the range is.
  final String? labelText;

  /// The dim text while none is chosen.
  ///
  /// Null: the date's form in the reader's placeholders, twice
  /// (`yyyy-mm-dd → yyyy-mm-dd` in English); a string is shown as given.
  final String? hintText;

  /// Help under the frame.
  final String? helperText;

  /// What is wrong, in place of the help.
  final String? errorText;

  /// The label as a widget, in place of [labelText]'s text (see
  /// [TermTextField.label]).
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: the field is in error
  /// while it is given.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Overrides for the field, over the theme's [TermComponentThemes.select];
  /// the calendar reads [TermComponentThemes.calendar].
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  State<TermDateRangePicker> createState() => _TermDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _TermDateRangePickerState extends State<TermDateRangePicker> {
  late final RawCalendarController _calendar = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    selectedRange: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final l = RawWidgetsLocalizations.of(context);
    final end = value?.end;
    return _DateField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      words: value == null || end == null
          ? null
          : '${termDate(value.start, localizations: l)} → '
                '${termDate(end, localizations: l)}',
      range: value == null || end == null
          ? null
          : (
              termDate(value.start, localizations: l),
              termDate(end, localizations: l),
            ),
      hintText: widget.hintText ?? '${_dateForm(l)} → ${_dateForm(l)}',
      enabled: widget.onChanged != null,
      style: widget.style,
      // Each opening starts the keys on the range's first day.
      onOpen: () {
        final start = _calendar.selectedRange?.start;
        if (start != null) _calendar.focus(start);
      },
      calendar: (close, days) => TermCalendar(
        controller: _calendar,
        focusNode: days,
        autofocus: true,
        onChanged: (_) {
          final range = _calendar.selectedRange;
          if (range != null && range.end != null) {
            close();
            widget.onChanged?.call(range);
          }
        },
      ),
    );
  }
}

// A select-like field that opens [calendar] in place under it.
class _DateField extends StatefulWidget {
  const _DateField({
    required this.labelText,
    required this.helperText,
    required this.errorText,
    this.label,
    this.helper,
    this.error,
    required this.words,
    this.range,
    required this.hintText,
    required this.enabled,
    required this.style,
    required this.calendar,
    this.onOpen,
  });

  final String? labelText;
  final String? helperText;
  final String? errorText;
  final Widget? label;
  final Widget? helper;
  final Widget? error;
  final String? words;
  final (String, String)? range;
  final String hintText;
  final bool enabled;
  final TermStyle? style;
  // The calendar, on [days], its days' focus.
  final Widget Function(VoidCallback close, FocusNode days) calendar;

  // Called as it opens, before the calendar is built.
  final VoidCallback? onOpen;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  final _focus = FocusNode();
  final _days = FocusNode(debugLabel: 'days');
  final _menu = MenuController();

  @override
  void dispose() {
    _focus.dispose();
    _days.dispose();
    super.dispose();
  }

  // Opens the calendar under the field: where the page scrolls and the
  // month would not fit under the field (a field low on a phone), the page
  // first brings the field up to its top, so the calendar never covers the
  // form above it. Where the page can't move far enough it opens above.
  VoidCallback? _opener(BuildContext field, RawOverlayAnchor anchor) {
    final open = termOpener(_focus, anchor);
    if (open == null) return null;
    return () async {
      if (!anchor.controller.isOpen) await _roomUnder(field);
      if (mounted) open();
    };
  }

  Future<void> _roomUnder(BuildContext field) async {
    final box = field.findRenderObject();
    final scrollable = Scrollable.maybeOf(field);
    final view = scrollable?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || view is! RenderBox) return;
    final grid = field.termGrid;
    final floor = termMinTapTargetSize(field);
    // The month: its head and its six weeks at the target floor, the
    // weekdays' line and the frame's two.
    final month = floor.height * 7 + grid.lines(3);
    final under =
        view.size.height -
        box.localToGlobal(Offset(0, box.size.height), ancestor: view).dy;
    if (under >= month) return;
    final still = MediaQuery.maybeDisableAnimationsOf(field) ?? false;
    await scrollable!.position.ensureVisible(
      box,
      duration: still ? Duration.zero : context.termTheme.motion.screen,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    TermMenuMarks.watchInput();
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = widget.enabled;
    final rest = RawStyleOf([widget.style, theme.components.select], const {});
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.reveal.dampingRatio,
        stiffness: context.termTheme.motion.reveal.stiffness,
      ),
      controller: _menu,
      semanticLabel: widget.labelText ?? termTextOf(widget.label),
      onOpenChanged: (open) {
        if (open) widget.onOpen?.call();
      },
      // The calendar wants its whole month before it picks a side: it
      // opens above a field low on a phone rather than running off the
      // screen's foot, and scrolls only when neither side holds the month.
      placement: RawPopoverPlacement(
        gap: 0,
        margin: grid.cellWidth,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => LayoutBuilder(
        builder: (context, constraints) {
          var words = widget.words ?? widget.hintText;
          final room = math.max(1.0, constraints.maxWidth - grid.cols(6));
          final range = widget.range;
          var lines = 1;
          if (range != null && grid.widthOf(words) > room) {
            final (start, end) = range;
            words = grid.widthOf('→ $end') <= room
                ? '$start\n→ $end'
                : '$start\n→\n$end';
            final text = TextPainter(
              text: TextSpan(
                text: words,
                style: theme.textStyle.merge(rest.textStyle),
              ),
              textScaler: MediaQuery.textScalerOf(context),
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: room);
            lines = text.computeLineMetrics().length;
            text.dispose();
          }
          return RawInputDecorator(
            labelText: widget.labelText ?? termTextOf(widget.label),
            helperText: widget.helperText ?? termTextOf(widget.helper),
            errorText: widget.errorText ?? termTextOf(widget.error),
            isError: widget.error != null,
            enabled: enabled,
            focusNode: _focus,
            builder: (context, parts) => MergeSemantics(
              child: RawButton(
                onPressed: enabled ? _opener(context, anchor) : null,
                focusNode: _focus,
                expanded: anchor.isOpen,
                isError: parts.isError,
                semanticValue: widget.words,
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowDown):
                      ActivateIntent(),
                },
                mouseCursor: termMouseCursor([
                  widget.style,
                  TermTheme.of(context).components.select,
                ], enabled: enabled),
                builder: (context, states, _) {
                  final own = RawStyleOf([
                    widget.style,
                    theme.components.select,
                  ], states);
                  // The frame doubles as every field's does; the keys' focus
                  // puts the value line under the cursor, as a select's.
                  return TermStateSprings(
                    pressed: states.contains(WidgetState.pressed),
                    focused: states.contains(WidgetState.focused),
                    builder: (context, press, focus) => TermFieldFrame(
                      parts: parts,
                      active:
                          states.contains(WidgetState.focused) || anchor.isOpen,
                      // Under the pointer or a finger the frame's line takes
                      // the accent.
                      edge:
                          own.sideColor ??
                          ((termHovered(states) ||
                                      states.contains(WidgetState.pressed)) &&
                                  !parts.isError
                              ? theme.accent
                              : null),
                      style: own,
                      lines: lines,
                      label: widget.label,
                      helper: widget.helper,
                      error: widget.error,
                      // Held, the value line fills in as a key's face does,
                      // at once under a finger.
                      child: TermFieldCursor(
                        focus: math.max(press, focus),
                        child: parts.control,
                      ),
                    ),
                  );
                },
              ),
            ),
            child: Builder(
              builder: (context) => Row(
                children: [
                  Expanded(
                    // The button says the value once: the words drawn here,
                    // on one line or folded, aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: widget.words != null,
                      child: Text(
                        words,
                        maxLines: lines,
                        softWrap: lines > 1,
                        overflow: TextOverflow.ellipsis,
                        // A date reads left to right in every app, and stands
                        // at the field's start, as every field's value does.
                        textDirection: TextDirection.ltr,
                        textAlign:
                            Directionality.of(context) == TextDirection.rtl
                            ? TextAlign.right
                            : TextAlign.left,
                        style: widget.words == null
                            ? theme.dimStyle
                                  .merge(rest.textStyle)
                                  .copyWith(
                                    color: TermFieldCursor.textColorOf(
                                      context,
                                      theme.dim,
                                    ),
                                  )
                            : theme.textStyle
                                  .merge(rest.textStyle)
                                  .copyWith(
                                    color: TermFieldCursor.textColorOf(
                                      context,
                                      enabled ? theme.foreground : theme.rule,
                                    ),
                                  ),
                      ),
                    ),
                  ),
                  SizedBox(width: grid.cellWidth),
                  ExcludeSemantics(
                    child: Text(
                      context.termGlyphs.dropdown,
                      style: theme.textStyle
                          .merge(rest.textStyle)
                          .copyWith(
                            color: TermFieldCursor.textColorOf(
                              context,
                              enabled ? theme.accent : theme.rule,
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      overlayBuilder: (context, info) {
        final dayWidth = math.max(
          grid.cols(2),
          RawTapTargets.of(context).sizeOn().width,
        );
        final width = math.min(
          info.maxSize.width,
          math.max(info.anchorRect.width, 7 * dayWidth + grid.cols(2)),
        );
        return TermMenuReveal(
          info: info,
          child: SizedBox(
            width: width,
            child: TermPane(
              padding: width - grid.cols(4) < 7 * dayWidth
                  ? EdgeInsets.zero
                  : null,
              raised: true,
              focused: true,
              // The keys on the chosen day (or today) as it opens: the
              // calendar asks for the focus as it mounts. Opened by the
              // pointer, the chosen day alone reads current until a key.
              child: TermMenuMarks(
                quietFirst: false,
                child: SingleChildScrollView(
                  child: widget.calendar(info.close, _days),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A time typed as a terminal takes one, `14:30`, on a 24-hour clock: the
/// text checked as they are typed, the arrows stepping it by [step]
/// minutes. Its figures are the reader's digits (Arabic's `١٤:٣٠`), and
/// either theirs or ASCII ones type it.
///
/// ```dart
/// TermTimeField(
///   labelText: 'deploy at',
///   value: const TermTime(hour: 14, minute: 30),
///   onChanged: (t) => setState(() => at = t),
/// )
/// ```
class TermTimeField extends StatefulWidget {
  /// A time field over [value].
  const TermTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText = _timeHelp,
    this.label,
    this.helper,
    this.step = 15,
    this.style,
    this.errorText,
  });

  /// The time, or null.
  final TermTime? value;

  /// Called with each valid time typed or stepped; null disables it.
  final ValueChanged<TermTime>? onChanged;

  /// What the time is.
  final String? labelText;

  /// Help under the frame; by default the times it takes and, where keys
  /// are shown ([termKeysShown]), the keys that step it, `00:00–23:59 · ↑↓`,
  /// in the reader's digits. Under touch there are no arrow keys to press.
  final String? helperText;

  /// The label as a widget, in place of [labelText]'s text (see
  /// [TermTextField.label]).
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// How many minutes an arrow steps it.
  final int step;

  /// Overrides for the field, over the theme's
  /// [TermComponentThemes.textField].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `mouseCursor`.
  final TermStyle? style;

  /// What is wrong with the time, in the frame's bottom line after a `✗`, as
  /// [TermTextField.errorText]. Words typed that are no time say so in its
  /// place until they are one.
  final String? errorText;

  @override
  State<TermTimeField> createState() => _TermTimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('step', step, defaultValue: 15))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

const String _timeHelp = '00:00–23:59 · ↑↓';

class _TermTimeFieldState extends State<TermTimeField> {
  final _text = TextEditingController();
  RawWidgetsLocalizations? _words;
  String? _error;

  String _write(TermTime? t) {
    final l = _words ?? const DefaultRawWidgetsLocalizations();
    return t == null
        ? ''
        : '${termDigits(l, t.hour, width: 2)}:'
              '${termDigits(l, t.minute, width: 2)}';
  }

  TermTime? _read(String text) {
    final l = _words ?? const DefaultRawWidgetsLocalizations();
    final m = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(termAsciiDigits(l, text.trim()));
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) return null;
    return TermTime(hour: h, minute: min);
  }

  // The times it takes, in the reader's digits: `00:00–23:59`.
  String get _range =>
      '${_write(const TermTime(hour: 0, minute: 0))}–'
      '${_write(const TermTime(hour: 23, minute: 59))}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = RawWidgetsLocalizations.of(context);
    if (identical(l, _words)) return;
    final shown = _words == null ? widget.value : _read(_text.text);
    _words = l;
    // The same time in the new reader's digits; words that do not read yet
    // stay as typed.
    if (shown != null || _text.text.isEmpty) _text.text = _write(shown);
  }

  @override
  void didUpdateWidget(TermTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _write(widget.value);
    if (widget.value != oldWidget.value && _read(_text.text) != widget.value) {
      _text.text = next;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final t = _read(text);
    setState(() => _error = t == null && text.isNotEmpty ? _range : null);
    if (t != null) widget.onChanged?.call(t);
  }

  void _stepBy(int minutes) {
    final now =
        _read(_text.text) ?? widget.value ?? const TermTime(hour: 0, minute: 0);
    var total = (now.hour * 60 + now.minute + minutes) % (24 * 60);
    if (total < 0) total += 24 * 60;
    final t = TermTime(hour: total ~/ 60, minute: total % 60);
    _text.text = _write(t);
    setState(() => _error = null);
    widget.onChanged?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _stepBy(widget.step),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _stepBy(-widget.step),
      },
      child: TermTextField(
        controller: _text,
        labelText: widget.labelText,
        helperText: widget.helperText == _timeHelp
            ? (termKeysShown(context) ? '$_range · ↑↓' : _range)
            : widget.helperText,
        errorText: _error ?? widget.errorText,
        label: widget.label,
        helper: widget.helper,
        hintText: '--:--',
        enabled: widget.onChanged != null,
        autocorrect: false,
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.datetime,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[${termDigitClass(l)}:]')),
          LengthLimitingTextInputFormatter(5),
        ],
        onChanged: _typed,
        style: widget.style,
      ),
    );
  }
}

/// A day and a time typed as a terminal takes them, `2026-12-14 09:30` in
/// the reader's order, each figure a field the cursor steps through: the
/// one the keys are on in the cursor's block, the arrows stepping it. A
/// `[▾]` at the line's end opens the month (as `cal` prints it) and the
/// time under the field; OK sets both at once, Cancel or Escape leaves the
/// value as it was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the panel offers before one is set
/// (null makes it typed). The clock runs to 24 unless
/// [alwaysUse24HourFormat] is false.
///
/// ```dart
/// TermDateTimePicker(labelText: 'call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class TermDateTimePicker extends StatelessWidget {
  /// A date-time field over [value].
  const TermDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.labelText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.alwaysUse24HourFormat = true,
    this.autofocus = false,
    this.style,
  });

  /// The moment, or null while a figure is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The time the panel offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// What the moment is.
  final String? labelText;

  /// Help in the frame's bottom line.
  final String? helperText;

  /// What is wrong, after the `✗`.
  final String? errorText;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether the clock runs to 24 (a terminal's way); false follows the
  /// platform.
  final bool alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermComponentThemes.textField]: `edge`
  /// (the frame's line), `foreground` (the figures) and `textStyle`.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final TermStyle? style;

  // The figures in the frame every field draws: the one the keys are on in
  // the cursor's block; [trailing] at the line's end.
  ({
    RawDateFieldFrameBuilder frame,
    RawDateLiteralBuilder literal,
    RawDateSegmentBuilder segment,
  })
  _line(
    BuildContext context, {
    required bool enabled,
    required String? label,
    String? helper,
    String? error,
    bool open = false,
    Widget? trailing,
  }) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final rest = RawStyleOf([style, theme.components.textField], const {});
    final figures = theme.textStyle.merge(rest.textStyle);
    return (
      frame: (context, states, segments) => RawInputDecorator(
        labelText: label,
        helperText: helper,
        errorText: error,
        isError: states.contains(WidgetState.error),
        enabled: enabled,
        builder: (context, parts) {
          final own = RawStyleOf([style, theme.components.textField], states);
          return TermFieldFrame(
            parts: parts,
            active: states.contains(WidgetState.focused) || open,
            // At large text or in a narrow field the time goes under the day
            // and the day breaks: the frame takes the lines.
            grows: true,
            // Under the pointer the frame's line takes the accent.
            edge:
                own.sideColor ??
                (termHovered(states) && !parts.isError ? theme.accent : null),
            style: own,
            child: parts.control,
          );
        },
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: segments,
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: grid.cellWidth),
              trailing,
            ],
          ],
        ),
      ),
      literal: (context, literal) => Text(
        literal,
        style: figures.copyWith(color: enabled ? theme.dim : theme.rule),
      ),
      segment: (context, segment) {
        final on = enabled && segment.states.contains(WidgetState.focused);
        return ColoredBox(
          // The keys' figure in the cursor's block, as a terminal's cursor.
          color: on ? theme.accent : const Color(0x00000000),
          child: Text(
            segment.text,
            style: figures.copyWith(
              color: on
                  ? theme.onAccent
                  : !enabled
                  ? theme.rule
                  : segment.isPlaceholder
                  ? theme.dim
                  : rest.foregroundColor ?? theme.foreground,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = onChanged != null;
    Widget field({RawOverlayAnchor? anchor}) {
      final line = _line(
        context,
        enabled: enabled,
        label: labelText,
        helper: helperText,
        error: errorText,
        open: anchor?.isOpen ?? false,
        trailing: TermIconButton(
          glyph: Text(context.termGlyphs.dropdown),
          semanticLabel: words.datePickerHelpText,
          selected: anchor?.isOpen,
          onPressed: anchor?.toggle,
        ),
      );
      return RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat ? true : null,
        autofocus: autofocus,
        frameBuilder: line.frame,
        literalBuilder: line.literal,
        segmentBuilder: line.segment,
        separatorBuilder: (context) => SizedBox(width: grid.cellWidth),
      );
    }

    if (!enabled) return field();
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: theme.motion.reveal.dampingRatio,
        stiffness: theme.motion.reveal.stiffness,
      ),
      semanticLabel: labelText,
      placement: RawPopoverPlacement(
        gap: 0,
        margin: grid.cellWidth,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => field(anchor: anchor),
      overlayBuilder: (context, info) {
        final dayWidth = math.max(
          grid.cols(2),
          RawTapTargets.of(context).sizeOn().width,
        );
        final width = math.min(
          info.maxSize.width,
          math.max(info.anchorRect.width, 7 * dayWidth + grid.cols(2)),
        );
        return TermMenuReveal(
          info: info,
          child: SizedBox(
            width: width,
            child: TermPane(
              raised: true,
              focused: true,
              child: TermMenuMarks(
                quietFirst: false,
                child: SingleChildScrollView(
                  child: RawDateTimePicker(
                    initialValue: value,
                    initialTime: initialTime,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                    onCancel: info.close,
                    onCommit: (when) {
                      info.close();
                      onChanged?.call(when);
                    },
                    builder: (context, picker) {
                      final time = _line(
                        context,
                        enabled: true,
                        label: words.timePickerInputHelpText,
                      );
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TermCalendar(
                            controller: picker.calendar,
                            autofocus: true,
                          ),
                          SizedBox(height: grid.lineHeight),
                          RawTimeField(
                            value: picker.time,
                            onChanged: picker.onTimeChanged,
                            onEditingComplete: picker.commit,
                            alwaysUse24HourFormat: alwaysUse24HourFormat
                                ? true
                                : null,
                            frameBuilder: time.frame,
                            literalBuilder: time.literal,
                            segmentBuilder: time.segment,
                          ),
                          SizedBox(height: grid.lineHeight),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: grid.cellWidth,
                            children: [
                              TermButton(
                                label: Text(words.cancelButtonLabel),
                                onPressed: picker.cancel,
                              ),
                              TermButton.filled(
                                label: Text(words.okButtonLabel),
                                onPressed: picker.commit,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifFalse: 'platform clock',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

/// A colour picker drawn in cells: an area of saturation across and
/// brightness up, each cell two half-block pixels as a terminal draws a
/// picture; a hue bar of cells under it; the colour's hex; and the
/// palette's sixteen colours to take one from.
///
/// ```dart
/// TermColorPicker(controller: colour)
/// ```
class TermColorPicker extends StatelessWidget {
  /// A picker over [controller].
  const TermColorPicker({
    super.key,
    required this.controller,
    this.lines = 8,
    this.style,
  });

  /// The colour; the caller's to dispose.
  final RawColorController controller;

  /// The area's height in lines.
  final int lines;

  /// Overrides, over the theme's [TermComponentThemes.colorPicker]: `edge`
  /// (the ring on the thumbs and the swatches) and `foreground` (the hex).
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.colorPicker], const {});
    final ring = own.sideColor ?? theme.foreground;
    final p = theme.palette;
    final swatches = [
      p.black,
      p.red,
      p.green,
      p.yellow,
      p.blue,
      p.magenta,
      p.cyan,
      p.white,
      p.brightBlack,
      p.brightRed,
      p.brightGreen,
      p.brightYellow,
      p.brightBlue,
      p.brightMagenta,
      p.brightCyan,
      p.brightWhite,
    ];
    return termSized(
      own,
      termPadded(
        own,
        Directionality.of(context),
        RawColorPicker(
          controller: controller,
          areaHeight: grid.lines(lines),
          // The keyboard's focus on the area: the cursor round it, hollow, its
          // first and last columns and its top and bottom rows of half-block
          // pixels, a pair of brackets its height cut out of the columns, as a
          // chosen row's end cells take it; the thumb's brackets go to the
          // cursor too.
          areaBuilder: (context, area) => CustomPaint(
            painter: _HalfBlockArea(grid: grid, hue: area.color.hue),
            foregroundPainter: area.states.contains(WidgetState.focused)
                ? _AreaCursor(
                    lineHeight: grid.lineHeight,
                    cellWidth: grid.cellWidth,
                    color: theme.accent,
                    knockout: theme.onAccent,
                    stroke: termStrokeWidth(theme, grid),
                  )
                : null,
            child: const SizedBox.expand(),
          ),
          areaThumbBuilder: (context, area) => _Ring(
            grid: grid,
            color: ring,
            focus: area.states.contains(WidgetState.focused) ? 1 : 0,
            accent: theme.accent,
          ),
          trackBuilder: (context, channel, color) => SizedBox(
            height: grid.lineHeight,
            child: CustomPaint(
              painter: _HueCells(grid: grid, color: color, channel: channel),
            ),
          ),
          thumbBuilder: (context, states) => _Ring(
            grid: grid,
            color: ring,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
            accent: theme.accent,
          ),
          layoutBuilder: (context, parts) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              parts[0],
              SizedBox(height: grid.lineHeight * 0.5),
              for (final part in parts.skip(1)) part,
              SizedBox(height: grid.lineHeight * 0.5),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Row(
                  children: [
                    SizedBox(
                      width: grid.cols(4),
                      height: grid.lineHeight,
                      child: ColoredBox(color: controller.color),
                    ),
                    SizedBox(width: grid.cellWidth),
                    Text(
                      controller.hex,
                      textDirection: TextDirection.ltr,
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: own.foregroundColor ?? theme.foreground,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: grid.lineHeight * 0.5),
              Wrap(
                children: [
                  for (final (i, c) in swatches.indexed)
                    TermTapTarget(
                      child: RawButton(
                        onPressed: () => controller.color = c,
                        semanticLabel: TermLocalizations.of(context)
                            .paletteColorName(i),
                        mouseCursor: termMouseCursor([
                          style,
                          TermTheme.of(context).components.colorPicker,
                        ]),
                        builder: (context, states, _) => SizedBox(
                          width: grid.cols(3),
                          height: grid.lineHeight,
                          // The keyboard's focus: the cursor on the swatch's end
                          // cells, brackets cut out of it, its colour between.
                          // Under the pointer: brackets in the accent in the
                          // same cells; held, in the text's colour.
                          child: CustomPaint(
                            foregroundPainter:
                                states.contains(WidgetState.focused)
                                ? TermBracketPainter(
                                    brackets: theme.brackets.cell,
                                    glyphStyle: theme.textStyle,
                                    cursorShape: theme.cursor.shape,
                                    grid: grid,
                                    color: theme.onAccent,
                                    stroke: termStrokeWidth(theme, grid),
                                    cursor: 1,
                                    cursorColor: theme.cursorColor,
                                    knockout: theme.onAccent,
                                    hollow: true,
                                  )
                                : states.contains(WidgetState.pressed) ||
                                      termHovered(states)
                                ? TermBracketPainter(
                                    brackets: theme.brackets.cell,
                                    glyphStyle: theme.textStyle,
                                    cursorShape: theme.cursor.shape,
                                    grid: grid,
                                    color: states.contains(WidgetState.pressed)
                                        ? theme.foreground
                                        : theme.accent,
                                    stroke:
                                        termStrokeWidth(theme, grid) *
                                        (states.contains(WidgetState.pressed)
                                            ? 2
                                            : 1),
                                    cursor: 0,
                                    cursorColor: theme.cursorColor,
                                    knockout: theme.onAccent,
                                  )
                                : null,
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: grid.cellWidth * 0.5,
                              ),
                              child: ColoredBox(color: c),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The cursor on a colour area, hollow: its first and last columns and its
// top and bottom half-lines in [color], a bracket the area's height cut out
// of each column in [knockout].
class _AreaCursor extends CustomPainter {
  const _AreaCursor({
    required this.lineHeight,
    required this.cellWidth,
    required this.color,
    required this.knockout,
    required this.stroke,
  });

  final double lineHeight;
  final double cellWidth;
  final Color color;
  final Color knockout;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final pixel = lineHeight / 2;
    final ground = Paint()..color = color;
    final ink = Paint()..color = knockout;
    final h = size.height;
    final arm = cellWidth * 0.4;
    final inset = cellWidth * 0.3;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, cellWidth, h), ground)
      ..drawRect(Rect.fromLTWH(size.width - cellWidth, 0, cellWidth, h), ground)
      ..drawRect(Rect.fromLTWH(0, 0, size.width, pixel), ground)
      ..drawRect(Rect.fromLTWH(0, h - pixel, size.width, pixel), ground);
    void bracket(double x, double dir) {
      final y0 = pixel / 2;
      final y1 = h - y0;
      canvas
        ..drawRect(Rect.fromLTWH(x - stroke / 2, y0, stroke, y1 - y0), ink)
        ..drawRect(Rect.fromLTWH(dir > 0 ? x : x - arm, y0, arm, stroke), ink)
        ..drawRect(
          Rect.fromLTWH(dir > 0 ? x : x - arm, y1 - stroke, arm, stroke),
          ink,
        );
    }

    bracket(inset + stroke / 2, 1);
    bracket(size.width - inset - stroke / 2, -1);
  }

  @override
  bool shouldRepaint(_AreaCursor old) =>
      old.lineHeight != lineHeight ||
      old.cellWidth != cellWidth ||
      old.color != color ||
      old.knockout != knockout ||
      old.stroke != stroke;
}

// The saturation-brightness area for [hue] as cells of two half-block
// pixels each: stepped, as a terminal's picture is.
class _HalfBlockArea extends CustomPainter {
  const _HalfBlockArea({required this.grid, required this.hue});

  final TermGrid grid;
  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final half = grid.lineHeight / 2;
    final cols = math.max(1, (size.width / cw).floor());
    final rows = math.max(1, (size.height / half).floor());
    final w = size.width / cols;
    final h = size.height / rows;
    final paint = Paint();
    for (var r = 0; r < rows; r++) {
      final v = rows == 1 ? 1.0 : 1 - r / (rows - 1);
      for (var c = 0; c < cols; c++) {
        final s = cols == 1 ? 1.0 : c / (cols - 1);
        paint.color = HSVColor.fromAHSV(1, hue, s, v).toColor();
        canvas.drawRect(Rect.fromLTWH(c * w, r * h, w + 0.5, h + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_HalfBlockArea old) => old.hue != hue || old.grid != grid;
}

// A slider's track: a cell for each step of [channel].
class _HueCells extends CustomPainter {
  const _HueCells({
    required this.grid,
    required this.color,
    required this.channel,
  });

  final TermGrid grid;
  final HSVColor color;
  final RawColorChannel channel;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final cols = math.max(1, (size.width / cw).floor());
    final w = size.width / cols;
    final paint = Paint();
    final top = size.height * 0.2;
    for (var c = 0; c < cols; c++) {
      final t = cols == 1 ? 0.0 : c / (cols - 1);
      paint.color = channel == RawColorChannel.alpha
          ? color.withAlpha(t).toColor()
          : HSVColor.fromAHSV(1, t * 360, 1, 1).toColor();
      canvas.drawRect(
        Rect.fromLTWH(c * w, top, w + 0.5, size.height - top * 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HueCells old) =>
      old.color != color || old.channel != channel || old.grid != grid;
}

// A thumb: a cell outlined in [color], doubled in [accent] under focus.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.grid,
    required this.color,
    required this.focus,
    required this.accent,
  });

  final TermGrid grid;
  final Color color;
  final double focus;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    return Center(
      child: SizedBox(
        width: grid.cols(3),
        height: grid.lineHeight,
        child: CustomPaint(
          // The keyboard's focus: the cursor on the brackets' cells, the
          // brackets cut out of it, the colour between them left showing.
          painter: TermBracketPainter(
            brackets: theme.brackets.cell,
            glyphStyle: theme.textStyle,
            cursorShape: theme.cursor.shape,
            grid: grid,
            color: color,
            stroke: termStrokeWidth(theme, grid) * 2,
            cursor: focus,
            cursorColor: accent,
            knockout: theme.onAccent,
            hollow: true,
          ),
        ),
      ),
    );
  }
}

// The shade of a range behind one day's cell: from its middle back to the
// cell's start side ([before]) and on to its end side ([after]), a line
// tall, so the days of a range join in one band.
class _BandPainter extends CustomPainter {
  _BandPainter({
    required this.color,
    required this.height,
    required this.before,
    required this.after,
    required this.textDirection,
  });

  final Color color;
  final double height;
  final bool before;
  final bool after;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (size.height - height) / 2;
    final mid = size.width / 2;
    final ltr = textDirection == TextDirection.ltr;
    final paint = Paint()..color = color;
    void span(double a, double b) =>
        canvas.drawRect(Rect.fromLTRB(a, top, b, top + height), paint);
    if (before) ltr ? span(0, mid) : span(mid, size.width);
    if (after) ltr ? span(mid, size.width) : span(0, mid);
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color ||
      old.height != height ||
      old.before != before ||
      old.after != after ||
      old.textDirection != textDirection;
}

/// A time of day as a [TermTimeField] holds one: an [hour] on a 24-hour
/// clock and a [minute], with no date or zone (and no Material type in the
/// look's API).
@immutable
class TermTime {
  /// [hour] from 0 to 23, [minute] from 0 to 59.
  const TermTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// This time with [hour] or [minute] replaced.
  TermTime copyWith({int? hour, int? minute}) =>
      TermTime(hour: hour ?? this.hour, minute: minute ?? this.minute);

  @override
  bool operator ==(Object other) =>
      other is TermTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      'TermTime(${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')})';
}

/// The most a calendar's day grows with the reader's text.
const double _dayScaleCap = 2;

// [build] under the reader's text scale capped at [cap] (at most
// [_dayScaleCap]), its grid (`context.termGrid`) capped with it.
Widget _daySized(double cap, WidgetBuilder build) =>
    MediaQuery.withClampedTextScaling(
      maxScaleFactor: cap,
      child: Builder(builder: build),
    );

// [build] under the reader's text scale capped at [fit], where the calendar's
// width sets one.
Widget _headSized(double fit, WidgetBuilder build) => fit.isFinite
    ? MediaQuery.withClampedTextScaling(
        maxScaleFactor: fit,
        child: Builder(builder: build),
      )
    : Builder(builder: build);
