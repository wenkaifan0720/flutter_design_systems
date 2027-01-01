/// The calendar, the pickers for dates, times and colours, and the wheel.
library;

import 'parts/compact_field.dart';
import 'parts/named_ranges.dart';
import 'parts/part_style.dart';
import 'parts/content.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'fonts.dart';
import 'parts/field_frame.dart';
import 'parts/menu_parts.dart';
import 'parts/corners.dart';
import 'parts/error_well.dart';
import 'overlays.dart' show showGlossSheet;
import 'popovers.dart';
import 'surface.dart';
import 'parts/glyph.dart';
import 'text_field.dart';
import 'theme.dart';
import 'words.dart';

export 'package:ui_core/ui_core.dart' show RawNamedDateRange;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A range of days, both ends included.
@immutable
class GlossDateRange {
  /// The days from [start] to [end].
  GlossDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start)),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// How many days it has, both ends included.
  int get days => end.difference(start).inDays + 1;

  @override
  bool operator ==(Object other) =>
      other is GlossDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'GlossDateRange($start – $end)';
}

// [n] (0 to 99) as two figures in the reader's digits: 05, or ٠٥ in Arabic.
String _twoDigits(RawWidgetsLocalizations words, int n) => n < 10
    ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
    : words.formatDecimal(n);

/// A time of day, on a 24-hour clock.
@immutable
class GlossTime {
  /// [hour] (0 to 23) and [minute] (0 to 59).
  const GlossTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, 0 to 23.
  final int hour;

  /// The minute, 0 to 59.
  final int minute;

  /// The time in the reader's language: 18:30, or 6:30 PM.
  String format(BuildContext context) {
    final h24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
    final words = RawWidgetsLocalizations.of(context);
    final mm = _twoDigits(words, minute);
    if (h24) return '${_twoDigits(words, hour)}:$mm';
    final h = words.formatDecimal(hour % 12 == 0 ? 12 : hour % 12);
    final half = hour < 12
        ? words.anteMeridiemAbbreviation
        : words.postMeridiemAbbreviation;
    return '$h:$mm $half';
  }

  @override
  bool operator ==(Object other) =>
      other is GlossTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'GlossTime($hour:$minute)';
}

/// A calendar for one day, or for a range with [GlossCalendar.range]. Today is
/// marked.
///
/// ```dart
/// GlossCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: DateTime(2026, 11, 16), onDateChanged: (day) {})
/// ```
class GlossCalendar extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A calendar to choose one day.
  const GlossCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       namedRanges = const [],
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar to choose a range: the first press sets its start, the second
  /// its end.
  const GlossCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.namedRanges = const [],
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day chosen; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen span.
  final GlossDateRange? selectedRange;

  /// Called with the range once both ends are chosen; null disables it.
  final ValueChanged<GlossDateRange>? onRangeChanged;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all between the first and last.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months stand side by side.
  final int months;

  /// Ranges with a name, such as "Last 7 days", listed beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [GlossThemeData.calendarStyle].
  final GlossStyle? style;

  final bool _range;

  @override
  State<GlossCalendar> createState() => _GlossCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(DiagnosticsProperty<GlossDateRange>('selectedRange', selectedRange))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _GlossCalendarState extends State<GlossCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: widget.selectedRange == null
        ? null
        : RawDateRange(widget.selectedRange!.start, widget.selectedRange!.end),
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(GlossCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final selection = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _day(widget.selectedDate!) != _controller.selectedDate;
    if (rebuilt || selection) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // The place of [month] among those that show.
  int _placeOf(DateTime month) {
    final first = _controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  void _changed(DateTime day) {
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(GlossDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([widget.style, GlossTheme.of(context).calendarStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layers = [widget.style, theme.calendarStyle];
    // A day is a finger's height at least (the touch floor, on every input,
    // as Material's day grid keeps its cells on a desk); its bead a little
    // less.
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      MediaQuery.textScalerOf(context).scale(15) * 1.4 + 12,
    );
    const turnStyle = GlossStyle(
      fixedSize: WidgetStatePropertyAll(Size(32, 32)),
      iconSize: WidgetStatePropertyAll(18),
    );
    // A month is at most 420 wide (its days at 60), and it lays out where
    // the width is unbounded too (in a row of its own).
    // On a phone it is as wide as the page.
    final window = MediaQuery.sizeOf(context).width;
    final width = window < 480
        ? window
        : widget.months * 420.0 + (widget.months - 1) * GlossSpacing.large;
    final calendar = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) {
          final place = _placeOf(header.month);
          return Padding(
            padding: const EdgeInsets.only(bottom: GlossSpacing.small),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start:
                          context
                                  .getInheritedWidgetOfExactType<
                                    _SheetMonth
                                  >() ==
                              null
                          ? GlossSpacing.small
                          : 0,
                    ),
                    child: Text(
                      header.label,
                      style: theme.textTheme.label.copyWith(color: c.text),
                    ),
                  ),
                ),
                // Months side by side share a pair of arrows: back over the first,
                // on over the last.
                if (place == 0)
                  GlossIconButton(
                    onPressed: header.previous,
                    tooltip: words.previousMonthTooltip,
                    style: turnStyle,
                    icon: GlossRoleIcon(
                      rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                    ),
                  ),
                if (widget.months == 1)
                  const SizedBox(width: GlossSpacing.small),
                // A middle one keeps the room of one, so that the weeks stand level.
                if (place > 0 || widget.months == 1)
                  Visibility(
                    visible: place == widget.months - 1,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: GlossIconButton(
                      onPressed: header.next,
                      tooltip: words.nextMonthTooltip,
                      style: turnStyle,
                      icon: GlossRoleIcon(
                        rtl
                            ? LucideIcons.chevronLeft
                            : LucideIcons.chevronRight,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        weekdayBuilder: (context, weekday, label) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Center(
            child: Text(
              label,
              style: glossLetterpress(
                theme.textTheme.caption.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                c,
              ),
            ),
          ),
        ),
        // Each month's grid shares the width out by day, so each takes
        // its share of the row.
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: GlossSpacing.large),
              Expanded(child: m),
            ],
          ],
        ),
        dayBuilder: (context, day, states) {
          final layered = RawStyleOf(layers, states);
          // A waiting range's preview ends as a finished range does: a lit
          // well on the day under the pointer (or the keyboard), the glaze
          // stopping at it.
          final end =
              day.isRangeStart ||
              day.isRangeEnd ||
              day.isPreviewEnd ||
              (states.contains(WidgetState.selected) && !widget._range);
          final within = (day.inRange || day.inPreview) && !end;
          final range = _controller.selectedRange;
          final finished =
              widget._range && range?.end != null && range!.start != range.end;
          final glazeFrom =
              day.isRangeStart &&
              (finished || (day.inPreview && !day.isPreviewEnd));
          final glazeTo =
              (day.isRangeEnd && finished) ||
              (day.isPreviewEnd && !day.isRangeStart);
          final disabled = !day.enabled;
          final light = c.brightness == Brightness.light;
          final glaze = light
              ? const Color(0xFFD9F1E7)
              : const Color(0xFF1E4136);
          // What is on glows jade inside its well, as a slider's lit run
          // does: the chosen day (a range's two ends) is a well lit jade,
          // never a raised gel bead, the key a screen keeps for its one
          // action.
          var lit = GlossSurfaceDecoration.well(c).copyWith(
            top: c.jadeBottom,
            middle: c.jade,
            bottom: c.jadeTop,
            shade: const Color(0x80002814),
          );
          if (layered.backgroundColor != null) {
            lit = lit.glazed(layered.backgroundColor!);
          }
          final clear = c.page.withValues(alpha: 0);
          final face = end
              ? lit.copyWith(
                  lift: states.contains(WidgetState.pressed) ? -1 : -0.8,
                )
              : GlossSurfaceDecoration(
                  top: clear,
                  middle: clear,
                  bottom: clear,
                  foreground: c.text,
                );
          // A day of the months either side is a control (a press picks it):
          // its figure is secondary words, at 4.5:1 like every secondary
          // word, a step under the month's own ink.
          final ink = end
              ? c.onJade
              : disabled
              ? c.textDisabled
              : !day.inMonth
              ? c.textSecondary
              : day.isToday
              ? c.jadeText
              : c.text;
          return SizedBox(
            height: dayHeight,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // A range's glaze runs behind its days, from end to end; each
                // day's piece reaches a pixel into its neighbours, so the
                // days' fractional edges leave no seam.
                if (within || glazeFrom || glazeTo)
                  PositionedDirectional(
                    top: 4,
                    bottom: 4,
                    start: glazeFrom ? 20 : -1,
                    end: glazeTo ? 20 : -1,
                    child: ColoredBox(color: glaze),
                  ),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints.loose(
                      Size.square(dayHeight - 4),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: AnimatedGlossSurface(
                        decoration: face.copyWith(
                          corners: glossRoundEnds(theme),
                          foreground: ink,
                          travel: !end && states.contains(WidgetState.pressed)
                              ? 1
                              : 0,
                          focus: glossGlazeOf(c, states),
                        ),
                        builder: (context, ink) => Center(
                          child: Text(
                            day.label,
                            maxLines: 1,
                            softWrap: false,
                            style: theme.textTheme.body.copyWith(
                              color: ink,
                              fontWeight: end || day.isToday
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              fontVariations: glossWeightAxis(
                                end || day.isToday
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (day.isToday && !end)
                  Align(
                    alignment: const Alignment(0, 0.78),
                    child: SizedBox.square(
                      dimension: 4,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const CircleBorder(),
                          color: c.jadeText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : GlossNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            // The months give way to the list, a little.
            width:
                widget.months * 312.0 +
                (widget.months - 1) * GlossSpacing.large,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The field that shows a picker's value, with a button at its end.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.onPressed,
    required this.open,
    required this.text,
    required this.hint,
    this.hintWidget,
    required this.icon,
    required this.style,
    required this.partStyle,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final bool open;
  final String? text;
  final String? hint;
  final Widget? hintWidget;
  final IconData icon;
  final GlossStyle? style, partStyle;
  final bool enabled;
  final bool error;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final height = glossGrownHeight(context, theme.controlHeight);
    return RawButton(
      onPressed: enabled ? onPressed : null,
      semanticLabel: semanticLabel,
      semanticValue: text,
      expanded: open,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        // Focused by the keys, the well lights jade from inside, as a
        // text field's does.
        final layers = RawStyleOf(
          [style, partStyle],
          {...states, if (error) WidgetState.error},
        );
        final keyed = states.contains(WidgetState.focused);
        var well = GlossSurfaceDecoration.well(
          c,
          radius: glossCorner(theme, RawCorner.small),
        );
        well = well.copyWith(
          shape: glossMould(layers, theme),
          corners: glossCornersOf(
            theme,
            layers,
            RawCorner.small,
            Directionality.of(context),
          ),
          side: layers.side,
          shadows: layers.shadows,
          depth: layers.depth,
          lift: enabled ? -1 : -0.45,
          edge: keyed && !error ? c.focus : null,
          glow: keyed && !error ? glossFocusGlow(c) : null,
          focus: glossGlazeOf(c, {...states, if (open) WidgetState.focused}),
          travel: states.contains(WidgetState.pressed) ? 1 : 0,
        );
        if (layers.backgroundColor != null) {
          well = well.glazed(layers.backgroundColor!);
        }
        // Wrong, the ruby gel under its glaze and, focused, the red light
        // inside, as a wrong field's well takes them.
        well = glossErrorWell(well, c, error: error, focused: keyed);
        final bead = math.max(0.0, theme.controlHeight - 14);
        // Its height is a floor: a date on two lines makes the well taller.
        return ConstrainedBox(
          constraints: glossConstraints(layers, minimum: Size(0, height)),
          child: AnimatedGlossSurface(
            decoration: well,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        layers.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: GlossSpacing.regular,
                          end: GlossSpacing.small,
                          top: 6,
                          bottom: 6,
                        ),
                    child: RawCapCenter(
                      capHeightFactor: glossCapHeightFactor,
                      child: glossContent(
                        text != null
                            ? Text(text!)
                            : hintWidget ?? Text(hint ?? ''),
                        // A long date at a large text size takes a second
                        // line rather than losing its month.
                        maxLines:
                            MediaQuery.textScalerOf(context).scale(10) >= 15
                            ? 2
                            : 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body.copyWith(
                          color: !enabled
                              ? c.textDisabled
                              : text == null
                              ? c.textSecondary
                              : c.text,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 7),
                  child: SizedBox.square(
                    dimension: bead,
                    child: AnimatedGlossSurface(
                      decoration: enabled
                          ? GlossSurfaceDecoration.pearl(c).copyWith(
                              travel:
                                  states.contains(WidgetState.pressed) || open
                                  ? 1
                                  : 0,
                              foreground: open ? c.jadeText : c.textSecondary,
                              corners: glossRoundEnds(theme),
                            )
                          : GlossSurfaceDecoration.pearlOff(c)
                                .copyWith(corners: glossRoundEnds(theme)),
                      child: Center(
                        child: GlossRoleIcon(icon, size: layers.iconSize ?? 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _fieldColumn({
  Widget? labelWidget,
  Widget? helperWidget,
  Widget? errorWidget,
  required String? label,
  required bool enabled,
  required Widget box,
  required String? helper,
  required String? error,
}) => GlossFieldFrame(
  label: labelWidget,
  helper: helperWidget,
  error: errorWidget,
  labelText: label,
  helperText: helper,
  errorText: error,
  enabled: enabled,
  child: box,
);

// The least width a month's days keep in a field's calendar.
const double _monthLeast = 288;

// The calendar's panel, no taller than the room on its side ([info]), the
// month scrolling inside where it must. One month opened from a field
// narrower than the month takes the field's width, edge to edge with it
// (down to [_monthLeast]); two keep their own, and so does one beside the
// names of [ranges].
Widget _calendarPanel(
  BuildContext context,
  RawPopoverInfo info,
  Widget calendar, {
  int months = 1,
  List<RawNamedDateRange> ranges = const [],
}) => ConstrainedBox(
  constraints: BoxConstraints(
    maxHeight: info.maxSize.height,
    maxWidth: months == 1 && ranges.isEmpty
        ? math.max(info.anchorRect.width, _monthLeast)
        : double.infinity,
  ),
  child: GlossSurface(
    decoration: glossPanelDecoration(
      GlossTheme.of(context).colors,
      radius: glossCorner(GlossTheme.of(context), RawCorner.extraLarge, 20),
    ),
    child: SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(GlossSpacing.medium),
      child: calendar,
    ),
  ),
);

/// The window width under which a date field's calendar opens in a sheet.
const double _sheetBelow = 600;

/// The widest a month gets in that sheet.
const double _sheetMonthWidth = 400;

/// A date field whose calendar opens in a sheet, titled "Select date" in the
/// app's language.
class _SheetDateField extends StatefulWidget {
  const _SheetDateField({required this.field, required this.calendar});

  /// The field, given what a press does and whether the sheet is open.
  final Widget Function(VoidCallback onPressed, bool open) field;

  /// The sheet's calendar, given what closes the sheet.
  final Widget Function(BuildContext context, VoidCallback close) calendar;

  @override
  State<_SheetDateField> createState() => _SheetDateFieldState();
}

class _SheetDateFieldState extends State<_SheetDateField> {
  bool _open = false;

  Future<void> _show() async {
    setState(() => _open = true);
    await showGlossSheet<void>(
      context: context,
      title: Text(RawWidgetsLocalizations.of(context).datePickerHelpText),
      builder: (context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
          child: _SheetMonth(
            child: widget.calendar(context, () => Navigator.of(context).pop()),
          ),
        ),
      ),
    );
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) => widget.field(_show, _open);
}

/// Marks a calendar in a sheet, whose month name lines up with the sheet's
/// title.
class _SheetMonth extends InheritedWidget {
  const _SheetMonth({required super.child});

  @override
  bool updateShouldNotify(_SheetMonth oldWidget) => false;
}

/// A date field that opens a calendar below it, or in a sheet in a window under
/// 600 wide.
///
/// ```dart
/// GlossDatePicker(labelText: 'Cook on', value: DateTime(2026, 11, 18), firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (day) {})
/// ```
class GlossDatePicker extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.datePickerStyle].
  final GlossStyle? style;

  /// A date field with [value].
  const GlossDatePicker({
    this.style,
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.currentDate,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the day chosen; null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).datePickerStyle], const {}),
    _buildPart,
    decorate: false,
    pad: false,
    size: false,
  );

  Widget _buildPart(BuildContext context) {
    final enabled = onChanged != null;
    Widget field(VoidCallback? onPressed, bool open) => _fieldColumn(
      labelWidget: label,
      helperWidget: helper,
      errorWidget: error,
      label: labelText,
      enabled: enabled,
      helper: helperText,
      error: errorText,
      box: _PickerField(
        style: style,
        partStyle: GlossTheme.of(context).datePickerStyle,
        onPressed: onPressed,
        open: open,
        text: value == null ? null : GlossFormat.mediumDate(context, value!),
        hint: hintText,
        hintWidget: hint,
        icon: LucideIcons.calendar,
        enabled: enabled,
        error:
            error != null ||
            errorText != null ||
            RawInputDecorator.isErrorOf(context),
        // Named by its field (ui_core's RawInputDecorator), or else by its
        // hint.
        semanticLabel: label == null && labelText == null
            ? (hint == null ? hintText : glossLabelText(hint))
            : null,
      ),
    );
    GlossCalendar calendar(VoidCallback close) => GlossCalendar(
      firstDate: firstDate,
      lastDate: lastDate,
      selectedDate: value,
      currentDate: currentDate,
      autofocus: true,
      onDateChanged: (day) {
        close();
        onChanged?.call(day);
      },
    );
    if (enabled && MediaQuery.sizeOf(context).width < _sheetBelow) {
      return _SheetDateField(
        field: field,
        calendar: (context, close) => calendar(close),
      );
    }
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
      ),
      semanticLabel: labelText,
      // The calendar opens where its whole month fits: below while below
      // holds it, else above; it shrinks and scrolls only where neither
      // side does. It opens from the whole field, its label too, so above
      // the field it stands clear of the label, as Material's menus stand
      // clear of their field.
      placement: const RawPopoverPlacement(
        gap: GlossSpacing.small,
        margin: GlossSpacing.small,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => field(anchor.toggle, anchor.isOpen),
      overlayBuilder: (context, info) => glossPanelArrival(
        info,
        _calendarPanel(context, info, calendar(info.close)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

/// A field for a range of days. Choosing a start and an end closes the calendar
/// and calls [onChanged].
///
/// ```dart
/// GlossDateRangePicker(labelText: 'Plan', value: null, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (range) {})
/// ```
class GlossDateRangePicker extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.dateRangePickerStyle].
  final GlossStyle? style;

  /// A date-range field with [value].
  const GlossDateRangePicker({
    this.style,
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.currentDate,
    this.namedRanges = const [],
  });

  /// The chosen range.
  final GlossDateRange? value;

  /// Called with the range chosen; null disables the field.
  final ValueChanged<GlossDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Ranges with a name, such as "Last 7 days", listed beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).dateRangePickerStyle], const {}),
    _buildPart,
    decorate: false,
    pad: false,
    size: false,
  );

  Widget _buildPart(BuildContext context) {
    final enabled = onChanged != null;
    final wide =
        MediaQuery.sizeOf(context).width >=
        760 + (namedRanges.isEmpty ? 0 : GlossNamedRanges.room);
    Widget field(VoidCallback? onPressed, bool open) => _fieldColumn(
      labelWidget: label,
      helperWidget: helper,
      errorWidget: error,
      label: labelText,
      enabled: enabled,
      helper: helperText,
      error: errorText,
      box: _PickerField(
        style: style,
        partStyle: GlossTheme.of(context).dateRangePickerStyle,
        onPressed: onPressed,
        open: open,
        text: value == null
            ? null
            : '${GlossFormat.mediumDate(context, value!.start)} – '
                  '${GlossFormat.mediumDate(context, value!.end)}',
        hint: hintText,
        hintWidget: hint,
        icon: LucideIcons.calendarRange,
        enabled: enabled,
        error:
            error != null ||
            errorText != null ||
            RawInputDecorator.isErrorOf(context),
        // Named by its field (ui_core's RawInputDecorator), or else by its
        // hint.
        semanticLabel: label == null && labelText == null
            ? (hint == null ? hintText : glossLabelText(hint))
            : null,
      ),
    );
    GlossCalendar calendar(VoidCallback close) => GlossCalendar.range(
      firstDate: firstDate,
      lastDate: lastDate,
      selectedRange: value,
      currentDate: currentDate,
      months: wide ? 2 : 1,
      namedRanges: namedRanges,
      autofocus: true,
      onRangeChanged: (range) {
        close();
        onChanged?.call(range);
      },
    );
    if (enabled && MediaQuery.sizeOf(context).width < _sheetBelow) {
      return _SheetDateField(
        field: field,
        calendar: (context, close) => calendar(close),
      );
    }
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
      ),
      semanticLabel: labelText,
      // The calendar opens where its whole month fits: below while below
      // holds it, else above; it shrinks and scrolls only where neither
      // side does. It opens from the whole field, its label too, so above
      // the field it stands clear of the label, as Material's menus stand
      // clear of their field.
      placement: const RawPopoverPlacement(
        gap: GlossSpacing.small,
        margin: GlossSpacing.small,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => field(anchor.toggle, anchor.isOpen),
      overlayBuilder: (context, info) => glossPanelArrival(
        info,
        _calendarPanel(
          context,
          info,
          months: wide ? 2 : 1,
          ranges: namedRanges,
          calendar(info.close),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<GlossDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

/// The clear strip over the chosen row of a wheel.
GlossSurfaceDecoration _drumLens(
  GlossColors c, {
  required double radius,
  Set<WidgetState> states = const {},
}) {
  final light = c.brightness == Brightness.light;
  return GlossSurfaceDecoration(
    top: light ? const Color(0x2EFFFFFF) : const Color(0x14FFFFFF),
    middle: const Color(0x00FFFFFF),
    bottom: light ? const Color(0x0F000000) : const Color(0x1A000000),
    edge: light ? const Color(0x33000000) : const Color(0xFF15191D),
    foreground: c.text,
    lens: light ? 0.7 : 0.3,
    radius: radius,
    focus: glossGlazeOf(c, states),
  );
}

// A drum's row height.
const double _rowHeight = 40;

/// Gloss's columns on ui_core's wheel picker. With [sharedLens] one strip marks
/// the chosen row across all of them, as for a time.
Widget _drums(
  BuildContext context, {
  required List<RawPickerColumn> columns,
  required List<int> selection,
  required ValueChanged<List<int>>? onChanged,
  required int rows,
  required double width,
  required bool sharedLens,
  String? semanticLabel,
  Widget Function(BuildContext context, List<Widget> columns)? layout,
}) {
  final theme = GlossTheme.of(context);
  final c = theme.colors;
  return RawPicker(
    columns: (_) => columns,
    selection: selection,
    onChanged: onChanged,
    itemExtent: _rowHeight,
    visibleItemCount: rows,
    // A wide drum: the outer rows lean back without looking squashed.
    diameterRatio: 2.2,
    perspective: 0.004,
    squeeze: 1,
    semanticLabel: semanticLabel,
    layoutBuilder: layout,
    itemBuilder: (context, row) => Center(
      child: Text(
        row.label,
        maxLines: 1,
        style: theme.textTheme.title.copyWith(
          color: !row.enabled
              ? c.textDisabled
              : row.selected
              ? c.text
              : c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
    columnBuilder: (context, column, wheel) {
      return SizedBox(
        width: width,
        height: _rowHeight * rows,
        child: Stack(
          children: [
            wheel,
            // The lens over the chosen row: clear, its rim and the top
            // light's sheen. It spans the drum's width (a bare surface has
            // no width of its own: centred, it would shrink to a hairline).
            IgnorePointer(
              child: Center(
                child: SizedBox(
                  width: double.infinity,
                  height: _rowHeight + 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GlossSpacing.tight,
                    ),
                    child: AnimatedGlossSurface(
                      decoration: sharedLens
                          // Under a shared lens, the drum keeps its own
                          // reflection.
                          ? GlossSurfaceDecoration(
                              top: const Color(0x00FFFFFF),
                              middle: const Color(0x00FFFFFF),
                              bottom: const Color(0x00FFFFFF),
                              foreground: c.text,
                              radius: glossCorner(theme, RawCorner.small, 10),
                              focus: glossGlazeOf(c, column.states),
                            )
                          : _drumLens(
                              c,
                              radius: glossCorner(
                                GlossTheme.of(context),
                                RawCorner.small,
                                10,
                              ),
                              states: column.states,
                            ),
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

Widget _drumWell(GlossThemeData theme, Widget child, {bool error = false}) =>
    GlossSurface(
      // Wrong, the well takes the ruby gel under its glaze, as a wrong
      // field's does.
      decoration: glossErrorWell(
        GlossSurfaceDecoration.well(
          theme.colors,
          radius: glossCorner(theme, RawCorner.large),
        ),
        theme.colors,
        error: error,
        focused: false,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GlossSpacing.tight + GlossMetrics.borderPadding,
          vertical: GlossSpacing.tight,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            glossCorner(theme, RawCorner.large, 14),
          ),
          child: child,
        ),
      ),
    );

/// A wheel of [items], turned by dragging or with the arrow keys.
///
/// ```dart
/// GlossWheelPicker<int>(items: const [1, 2, 3, 4, 5, 6], value: 4, labelOf: (n) => '$n', onChanged: (n) {}, semanticLabel: 'Servings')
/// ```
class GlossWheelPicker<T> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.wheelPickerStyle].
  final GlossStyle? style;

  /// A wheel of [items] at [value].
  const GlossWheelPicker({
    this.style,
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelOf,
    this.semanticLabel,
    this.visibleRows = 5,
    this.width = 160,
  });

  /// What it offers.
  final List<T> items;

  /// The chosen one.
  final T value;

  /// Called with the item chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// An item's text.
  final String Function(T item) labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleRows;

  /// Its width.
  final double width;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).wheelPickerStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final at = math.max(0, items.indexOf(value));
    return _drumWell(
      GlossTheme.of(context),
      _drums(
        context,
        columns: [
          RawPickerColumn(
            itemCount: items.length,
            itemLabel: (i) => labelOf(items[i]),
            semanticLabel: semanticLabel,
          ),
        ],
        selection: [at],
        rows: visibleRows,
        width: width,
        sharedLens: false,
        layout: (context, columns) => columns.single,
        onChanged: onChanged == null
            ? null
            : (picked) => onChanged!(items[picked.single]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value));
  }
}

/// A time picker made of wheels: the hour, the minute and, on a 12-hour clock,
/// AM or PM.
///
/// ```dart
/// GlossTimePicker(value: const GlossTime(hour: 18, minute: 30), onChanged: (time) {})
/// ```
class GlossTimePicker extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.timePickerStyle].
  final GlossStyle? style;

  /// A time picker at [value].
  const GlossTimePicker({
    this.style,
    super.key,
    this.errorText,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.semanticLabel,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The chosen time.
  final GlossTime value;

  /// Called with the time chosen; null disables it.
  final ValueChanged<GlossTime>? onChanged;

  /// The step between minutes.
  final int minuteInterval;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).timePickerStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) => glossCompactField(
    errorText: errorText,
    enabled: onChanged != null,
    builder: (context, wrong) => _picker(context, wrong: wrong),
  );

  Widget _picker(BuildContext context, {required bool wrong}) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final h24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    final minuteAt = math.max(0, minutes.indexWhere((m) => m >= value.minute));
    final morning = value.hour < 12;
    final colon = Text(
      ':',
      style: theme.textTheme.title.copyWith(color: c.textSecondary),
    );
    // Each drum named in the reader's words ("Hour", "Minute", "AM/PM"),
    // its figures in the reader's digits (Arabic-Indic in Arabic), as
    // Material's time picker sets its hours.
    final words = RawWidgetsLocalizations.of(context);
    final columns = [
      if (h24)
        RawPickerColumn(
          itemCount: 24,
          itemLabel: (h) => _twoDigits(words, h),
          semanticLabel: words.timePickerHourLabel,
        )
      else
        RawPickerColumn(
          itemCount: 12,
          itemLabel: (i) => words.formatDecimal(i + 1),
          semanticLabel: words.timePickerHourLabel,
        ),
      RawPickerColumn(
        itemCount: minutes.length,
        itemLabel: (i) => _twoDigits(words, minutes[i]),
        semanticLabel: words.timePickerMinuteLabel,
      ),
      if (!h24)
        RawPickerColumn(
          itemCount: 2,
          itemLabel: (i) => i == 0
              ? words.anteMeridiemAbbreviation
              : words.postMeridiemAbbreviation,
          semanticLabel: words.timeFieldDayPeriodLabel,
        ),
    ];
    final selection = [
      if (h24)
        value.hour
      else
        (value.hour % 12 == 0 ? 12 : value.hour % 12) - 1,
      minuteAt,
      if (!h24) morning ? 0 : 1,
    ];
    GlossTime timeOf(List<int> picked) {
      final minute = minutes[picked[1]];
      if (h24) return GlossTime(hour: picked[0], minute: minute);
      final hour = (picked[0] + 1) % 12 + (picked[2] == 1 ? 12 : 0);
      return GlossTime(hour: hour, minute: minute);
    }

    final change = onChanged;
    return _drumWell(
      GlossTheme.of(context),
      error: wrong,
      Directionality(
        // A clock reads hour then minute in every language.
        textDirection: TextDirection.ltr,
        // One lens across the hour, the minute and the half of the day:
        // the time is read as one row.
        child: Stack(
          children: [
            _drums(
              context,
              columns: columns,
              selection: selection,
              rows: 5,
              width: 64,
              sharedLens: true,
              semanticLabel: semanticLabel,
              layout: (context, drums) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [drums[0], colon, ...drums.skip(1)],
              ),
              onChanged: change == null
                  ? null
                  : (picked) => change(timeOf(picked)),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: _rowHeight + 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: GlossSpacing.tight,
                      ),
                      child: GlossSurface(
                        decoration: _drumLens(
                          c,
                          radius: glossCorner(
                            GlossTheme.of(context),
                            RawCorner.small,
                            10,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<GlossTime>('value', value))
      ..add(IntProperty('minuteInterval', minuteInterval));
  }
}

/// A colour picker: an area for saturation and brightness, a slider for the hue
/// and one for the opacity, and the colour with its hex code.
///
/// ```dart
/// GlossColorPicker(value: const Color(0xFF1FA77A), onChanged: (color) {})
/// ```
class GlossColorPicker extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.colorPickerStyle].
  final GlossStyle? style;

  /// A colour picker at [value].
  const GlossColorPicker({
    this.style,
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
  });

  /// The colour.
  final Color value;

  /// Called with the chosen colour.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be changed.
  final bool showAlpha;

  @override
  State<GlossColorPicker> createState() => _GlossColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'));
  }
}

class _GlossColorPickerState extends State<GlossColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) widget.onChanged(_controller.color);
  }

  @override
  void didUpdateWidget(GlossColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _controller.value = HSVColor.fromColor(widget.value);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  Widget _bead(GlossColors c, Set<WidgetState> states, Color fill) => Center(
    child: SizedBox.square(
      dimension: 22,
      child: GlossSurface(
        // The bead the keys hold turns from pearl to jade gel: on, as
        // everything lit jade is. A pearl ring this fine has no face for a
        // reflection to show on.
        decoration:
            (states.contains(WidgetState.focused)
                    ? GlossSurfaceDecoration.gel(c)
                    : GlossSurfaceDecoration.pearl(c))
                .copyWith(
                  lift: states.contains(WidgetState.pressed) ? 0.5 : 1,
                  focus: glossGlazeOf(c, states),
                ),
        child: Padding(
          padding: const EdgeInsets.all(GlossSpacing.tight),
          child: GlossSurface(
            decoration: GlossSurfaceDecoration(
              top: fill,
              middle: fill,
              bottom: fill,
              foreground: c.text,
              lens: 0.6,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      widget.style,
      GlossTheme.of(context).colorPickerStyle,
    ], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      areaHeight: 180,
      areaBuilder: (context, area) => GlossSurface(
        decoration: GlossSurfaceDecoration.well(
          c,
          radius: glossCorner(theme, RawCorner.medium, 14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(GlossMetrics.frameBorderWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              glossCorner(theme, RawCorner.medium, 11),
            ),
            child: CustomPaint(
              painter: _AreaPainter(area.color.hue),
              size: Size.infinite,
            ),
          ),
        ),
      ),
      areaThumbBuilder: (context, area) =>
          _bead(c, area.states, area.color.toColor().withValues(alpha: 1)),
      trackBuilder: (context, channel, color) => Center(
        child: SizedBox(
          height: 16,
          child: GlossSurface(
            decoration: GlossSurfaceDecoration.well(c),
            child: Padding(
              padding: const EdgeInsets.all(GlossMetrics.borderPadding),
              child: ClipRRect(
                // Round as its groove, whatever the theme's corners.
                borderRadius: BorderRadius.circular(glossFullCorner),
                child: CustomPaint(
                  painter: _TrackPainter(channel, color),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, states) =>
          _bead(c, states, _controller.color.withValues(alpha: 1)),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: GlossSpacing.medium),
            part,
          ],
          const SizedBox(height: GlossSpacing.medium),
          ValueListenableBuilder<HSVColor>(
            valueListenable: _controller,
            builder: (context, hsv, _) => Row(
              children: [
                SizedBox.square(
                  dimension: 36,
                  child: GlossSurface(
                    decoration: GlossSurfaceDecoration(
                      top: hsv.toColor(),
                      middle: hsv.toColor(),
                      bottom: hsv.toColor(),
                      edge: c.pearlEdge,
                      foreground: c.text,
                      lens: 0.7,
                      lift: 0.6,
                      corners: glossRoundEnds(theme),
                    ),
                  ),
                ),
                const SizedBox(width: GlossSpacing.medium),
                Text(
                  _controller.hex,
                  style: theme.textTheme.body.copyWith(
                    color: c.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = RawLinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_AreaPainter old) => old.hue != hue;
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.channel, this.color);

  final RawColorChannel channel;
  final HSVColor color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = switch (channel) {
      RawColorChannel.hue => [
        for (var h = 0; h <= 360; h += 60)
          HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
      ],
      RawColorChannel.saturation => [
        color.withSaturation(0).withAlpha(1).toColor(),
        color.withSaturation(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.brightness => [
        const Color(0xFF000000),
        color.withValue(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.alpha => [
        color.withAlpha(0).toColor(),
        color.withAlpha(1).toColor(),
      ],
    };
    if (channel == RawColorChannel.alpha) {
      // A chequer under the opacity, so clear reads as clear.
      const s = 6.0;
      final paint = Paint()..color = const Color(0xFFCCCCCC);
      for (var x = 0.0; x < size.width; x += s) {
        for (var y = 0.0; y < size.height; y += s) {
          if (((x / s).floor() + (y / s).floor()).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, s, s), paint);
          }
        }
      }
    }
    canvas.drawRect(
      rect,
      Paint()..shader = RawLinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel || old.color != color;
}

/// A day and a time in one field. Both can be typed, or chosen in a panel that
/// opens from the button at the end (in a sheet on a phone) and takes effect
/// with OK.
///
/// [onChanged] is called once both are complete, never with the day alone.
class GlossDateTimePicker extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.datePickerStyle].
  final GlossStyle? style;

  /// A date-time field with [value].
  const GlossDateTimePicker({
    this.style,
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.currentDate,
    this.initialTime,
    this.alwaysUse24HourFormat,
  });

  /// The day and time; null while none is chosen.
  final DateTime? value;

  /// Called with the day and time once both are complete; null disables the
  /// field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// The label as a widget, in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error as a widget, in place of [errorText].
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The time the panel starts with while [value] is null; null leaves it
  /// empty.
  final RawTimeOfDay? initialTime;

  /// Whether times are written on a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).datePickerStyle], const {}),
    _buildPart,
    decorate: false,
    pad: false,
    size: false,
  );

  Widget _buildPart(BuildContext context) {
    final enabled = onChanged != null;
    final wrong =
        error != null ||
        errorText != null ||
        RawInputDecorator.isErrorOf(context);
    final named = label == null ? labelText : glossLabelText(label!);
    final errorWords = glossErrorWords(error, errorText);
    Widget field(VoidCallback? toggle, bool open) => RawInputDecorator(
      labelText: named,
      helperText: helper != null ? glossLabelText(helper!) : helperText,
      errorText: errorWords,
      isError: wrong,
      enabled: enabled,
      // The figures are each their own node; the field names them.
      mergeSemantics: false,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || labelText != null)
            ExcludeSemantics(
              child: label == null
                  ? GlossFieldLabel(labelText!, enabled: enabled)
                  : Padding(
                      padding: const EdgeInsets.only(
                        bottom: GlossSpacing.small,
                      ),
                      child: glossContent(
                        label!,
                        style: glossFieldLabelStyle(
                          GlossTheme.of(context),
                          enabled: enabled,
                        ),
                      ),
                    ),
            ),
          parts.control,
          // The field says its words; an error without any is read itself.
          ExcludeSemantics(
            excluding: error == null || errorWords != null,
            child: GlossFieldMessage(
              helper: helper,
              error: error,
              helperText: helperText,
              errorText: errorText,
            ),
          ),
        ],
      ),
      child: RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        // The field round it reads the label once.
        frameBuilder: (context, states, parts) => _dateTimeWell(
          context,
          {...states, if (open) WidgetState.focused},
          parts,
          error: wrong,
          end: _CalendarBead(open: open, onPressed: enabled ? toggle : null),
        ),
        literalBuilder: _dateTimeLiteral,
        separatorBuilder: (context) =>
            const SizedBox(width: GlossSpacing.regular),
        segmentBuilder: _dateTimeSegment,
      ),
    );
    Widget panel({
      required ValueChanged<DateTime> onCommit,
      required VoidCallback onCancel,
    }) => _DateTimePanel(
      value: value,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      initialTime: initialTime,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      onCommit: onCommit,
      onCancel: onCancel,
    );
    if (enabled && MediaQuery.sizeOf(context).width < _sheetBelow) {
      return _SheetDateTimeField(
        field: field,
        panel: (context) => panel(
          onCommit: (when) => Navigator.of(context).pop(when),
          onCancel: () => Navigator.of(context).pop(),
        ),
        onChanged: onChanged,
      );
    }
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
      ),
      semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
      // As the date picker's: below while below holds the whole panel, else
      // above, clear of the label.
      placement: const RawPopoverPlacement(
        gap: GlossSpacing.small,
        margin: GlossSpacing.small,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => field(anchor.toggle, anchor.isOpen),
      overlayBuilder: (context, info) => glossPanelArrival(
        info,
        _calendarPanel(
          context,
          info,
          panel(
            onCommit: (when) {
              info.close();
              onChanged?.call(when);
            },
            onCancel: info.close,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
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
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// The month, the time in a well of its own, and Cancel and OK.
class _DateTimePanel extends StatelessWidget {
  const _DateTimePanel({
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.initialTime,
    required this.alwaysUse24HourFormat,
    required this.onCommit,
    required this.onCancel,
  });

  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? currentDate;
  final RawTimeOfDay? initialTime;
  final bool? alwaysUse24HourFormat;
  final ValueChanged<DateTime> onCommit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawDateTimePicker(
      initialValue: value,
      initialTime: initialTime,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      onCommit: onCommit,
      onCancel: onCancel,
      builder: (context, picker) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlossCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: picker.calendar.selectedDate,
            currentDate: currentDate,
            autofocus: true,
            onDateChanged: picker.calendar.select,
          ),
          const SizedBox(height: GlossSpacing.medium),
          // The well says its name; the drawn label is silent.
          ExcludeSemantics(
            child: GlossFieldLabel(words.timePickerInputHelpText),
          ),
          RawTimeField(
            value: picker.time,
            onChanged: picker.onTimeChanged,
            onEditingComplete: picker.commit,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
            semanticLabel: words.timePickerInputHelpText,
            frameBuilder: (context, states, parts) =>
                _dateTimeWell(context, states, parts, error: false),
            literalBuilder: _dateTimeLiteral,
            segmentBuilder: _dateTimeSegment,
          ),
          const SizedBox(height: GlossSpacing.medium),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: GlossSpacing.small,
            runSpacing: GlossSpacing.small,
            children: [
              GlossButton(
                onPressed: picker.cancel,
                child: Text(words.cancelButtonLabel),
              ),
              GlossButton.filled(
                onPressed: picker.commit,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// A phone's date-time field: its bead opens the panel in a sheet.
class _SheetDateTimeField extends StatefulWidget {
  const _SheetDateTimeField({
    required this.field,
    required this.panel,
    required this.onChanged,
  });

  final Widget Function(VoidCallback onPressed, bool open) field;
  final WidgetBuilder panel;
  final ValueChanged<DateTime?>? onChanged;

  @override
  State<_SheetDateTimeField> createState() => _SheetDateTimeFieldState();
}

class _SheetDateTimeFieldState extends State<_SheetDateTimeField> {
  bool _open = false;

  Future<void> _show() async {
    setState(() => _open = true);
    final picked = await showGlossSheet<DateTime>(
      context: context,
      title: Text(RawWidgetsLocalizations.of(context).datePickerHelpText),
      builder: (context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
          child: _SheetMonth(child: widget.panel(context)),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => widget.field(_show, _open);
}

// The room either side of a figure, for its bead.
const double _segmentRoom = 3;

// The date picker's pressed well round the figures, lit jade from inside
// while it holds the keys, and [end] (the calendar bead) at its end.
Widget _dateTimeWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool error,
  Widget? end,
}) {
  final theme = GlossTheme.of(context);
  final c = theme.colors;
  final enabled = !states.contains(WidgetState.disabled);
  final keyed = states.contains(WidgetState.focused);
  final well = glossErrorWell(
    GlossSurfaceDecoration.well(
      c,
      radius: glossCorner(theme, RawCorner.small),
    ).copyWith(
      lift: enabled ? -1 : -0.45,
      edge: keyed && !error ? c.focus : null,
      glow: keyed && !error ? glossFocusGlow(c) : null,
      focus: glossGlazeOf(c, states),
    ),
    c,
    error: error,
    focused: keyed,
  );
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: glossGrownHeight(context, theme.controlHeight),
    ),
    child: AnimatedGlossSurface(
      decoration: well,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: GlossSpacing.regular - _segmentRoom,
          end: end == null ? GlossSpacing.regular : 7,
          top: 4,
          bottom: 4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: parts,
              ),
            ),
            ?end,
          ],
        ),
      ),
    ),
  );
}

// The field's calendar bead: the date picker's pearl, a button of its own.
class _CalendarBead extends StatelessWidget {
  const _CalendarBead({required this.open, required this.onPressed});

  final bool open;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final bead = math.max(0.0, theme.controlHeight - 14);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
      expanded: open,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => SizedBox.square(
        dimension: bead,
        child: AnimatedGlossSurface(
          decoration: onPressed == null
              ? GlossSurfaceDecoration.pearlOff(c)
                    .copyWith(corners: glossRoundEnds(theme))
              : GlossSurfaceDecoration.pearl(c).copyWith(
                  corners: glossRoundEnds(theme),
                  travel: states.contains(WidgetState.pressed) || open ? 1 : 0,
                  foreground: open ? c.jadeText : c.textSecondary,
                  focus: glossGlazeOf(c, states),
                ),
          child: const Center(
            child: GlossRoleIcon(LucideIcons.calendar, size: 18),
          ),
        ),
      ),
    );
  }
}

TextStyle _dateTimeFigures(GlossThemeData theme) => theme.textTheme.body
    .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

// What stands between two figures: a slash, a colon.
Widget _dateTimeLiteral(BuildContext context, String literal) {
  final theme = GlossTheme.of(context);
  return Text(
    literal,
    style: _dateTimeFigures(theme).copyWith(color: theme.colors.textSecondary),
  );
}

// A figure: on a bead of jade gel while the keys hold it, as everything lit
// jade is on.
Widget _dateTimeSegment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = GlossTheme.of(context);
  final c = theme.colors;
  final focused = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  final gel = GlossSurfaceDecoration.gel(c, radius: 6);
  final figure = Padding(
    padding: const EdgeInsets.symmetric(horizontal: _segmentRoom, vertical: 2),
    child: Text(
      segment.text,
      style: _dateTimeFigures(theme).copyWith(
        color: !enabled
            ? c.textDisabled
            : focused
            ? gel.foreground
            : segment.isPlaceholder
            ? c.textSecondary
            : c.text,
      ),
    ),
  );
  // Each figure is the input's least target (a finger's under a finger),
  // its bead tight round its figures.
  final least = RawTapTargets.of(context).sizeOn();
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: least.width, minHeight: least.height),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: GlossSurface(
        decoration: focused
            ? gel
            : GlossSurfaceDecoration.well(c, radius: 6).copyWith(
                top: const Color(0x00000000),
                middle: const Color(0x00000000),
                bottom: const Color(0x00000000),
                edge: const Color(0x00000000),
                shade: const Color(0x00000000),
                lens: 0,
                lift: 0,
              ),
        child: figure,
      ),
    ),
  );
}
