/// Pickers for dates, times, numbers, colours and files, with
/// [StudioRangeFader], [StudioChip] and [StudioRating].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'lettering.dart';
import 'parts/corners.dart';
import 'parts/named_ranges.dart';
import 'parts/control_light.dart';
import 'parts/error_under.dart';
import 'parts/field_frame.dart';

import 'button.dart';
import 'choices.dart';
import 'controls.dart';
import 'parts/focus_light.dart';
import 'select.dart';
import 'surface.dart';
import 'theme.dart';
import 'words.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

// The space on both sides of a figure, for its light.
const double _figureRoom = 3;

Color _ring(StudioColors c, Set<WidgetState> states) =>
    studioEdgeLight(c, states);

List<Shadow>? _glow(Color light, bool on) =>
    on ? [Shadow(color: light.withValues(alpha: 0.5), blurRadius: 6)] : null;

/// The days from [start] to [end], with both of them.
///
/// ```dart
/// StudioDateRange(start: DateTime(2026, 11, 14), end: DateTime(2026, 11, 16))
/// ```
@immutable
class StudioDateRange {
  /// The days from [start] to [end].
  const StudioDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is StudioDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'StudioDateRange($start – $end)';
}

/// A time of day.
///
/// ```dart
/// const StudioTime(hour: 19, minute: 30)
/// ```
@immutable
class StudioTime {
  /// The time [hour]:[minute].
  const StudioTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// The time as text, as `19:30`.
  String get readout =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is StudioTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'StudioTime($readout)';
}

/// A calendar to choose a day in, or with [StudioCalendar.range] several days
/// in a row. Today has a small light. With [unit] it is for whole weeks, months,
/// quarters or years.
///
/// The arrow keys move between the days, Page Up and Page Down between the
/// months, and Enter chooses.
///
/// ```dart
/// StudioCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
class StudioCalendar extends StatefulWidget {
  /// A calendar to choose one day in.
  const StudioCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       namedRanges = const [],
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar to choose the first and the last day of a range in, with
  /// [months] months side by side.
  const StudioCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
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

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final StudioDateRange? selectedRange;

  /// Called with the range when its last day is chosen; null disables it.
  final ValueChanged<StudioDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months show side by side. With months, quarters or years as [unit]
  /// they are pages of them.
  final int months;

  /// Ranges to choose by name, as "Last 7 days", beside the months or in a row
  /// above them.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.calendar].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  final bool _range;

  @override
  State<StudioCalendar> createState() => _StudioCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<StudioDateRange>('selectedRange', selectedRange),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

// A day's row grows with its figure at large text, never under 40, nor under
// a finger's floor where a finger reaches it.
double _dayHeight(BuildContext context) => math.max(
  math.max(40.0, RawTapTargets.of(context).sizeOn().height),
  MediaQuery.textScalerOf(context).scale(15) * 20 / 15 + 12,
);

class _StudioCalendarState extends State<StudioCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    unit: widget.unit,
    selectedDate: widget.selectedDate,
    selectedRange: widget.selectedRange == null
        ? null
        : RawDateRange(widget.selectedRange!.start, widget.selectedRange!.end),
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(StudioCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range ||
        old.unit != widget.unit ||
        (old.onDateChanged == null) != (widget.onDateChanged == null) ||
        (old.onRangeChanged == null) != (widget.onRangeChanged == null);
    final selection = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              !_controller.isSelected(widget.selectedDate!);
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

  int get _columns => _columnsOf(widget.unit, widget.showWeekNumbers);

  void _changed(DateTime day) {
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(StudioDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) => widget.namedRanges.isEmpty
      ? _display(context)
      : StudioNamedRanges(
          controller: _controller,
          ranges: widget.namedRanges,
          months: widget.months,
          width: widget.months * _calendarFloorOf(_columns),
          onChanged: (range) => _changed(range.end!),
          calendar: _display(context),
        );

  Widget _display(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layers = [widget.style, theme.components.calendar];
    final frame = RawStyleOf(layers, const {});
    final dayHeight = _dayHeight(context);
    // Months side by side share a pair of arrows: back over the first, on over
    // the last. The others keep the room, so that each name is in the middle.
    Widget turn(
      RawGlyph icon,
      String label,
      VoidCallback? onPressed, {
      required bool shown,
    }) => Visibility(
      visible: shown,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: StudioIconButton(
        icon: StudioGlyph(icon),
        tooltip: label,
        onPressed: onPressed,
      ),
    );
    final body = Padding(
      padding:
          frame.padding(Directionality.of(context)) ??
          const EdgeInsets.all(StudioSpacing.small),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: _columns == 8,
        autofocus: widget.autofocus,
        onChanged: _changed,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: StudioSpacing.small),
          child: Row(
            children: [
              turn(
                RawGlyph.chevronStart,
                header.previousLabel,
                header.previous,
                shown: header.index == 0,
              ),
              Expanded(
                child: Center(
                  // At large text in a narrow month the year goes under
                  // the month's name rather than off the head.
                  child: _MonthName(header),
                ),
              ),
              turn(
                RawGlyph.chevronEnd,
                header.nextLabel,
                header.next,
                shown: header.index == widget.months - 1,
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: t.caption.copyWith(
                color: c.onDisplayMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        weekNumberBuilder: (context, number, label) => SizedBox(
          height: dayHeight,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: t.caption.copyWith(
                color: c.onDisplayMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        // A chosen week is one long slot, with its days in it.
        weekBuilder: (context, week, states, days) => _Slot(
          day: week,
          states: states,
          layers: layers,
          height: dayHeight,
          width: double.infinity,
          child: days,
        ),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.week => SizedBox(
            height: dayHeight,
            child: _Figure(day: day, states: states, layers: layers),
          ),
          RawCalendarUnit.day => _Slot(
            day: day,
            states: states,
            layers: layers,
            height: dayHeight,
            // A day's slot keeps a key's proportions however wide the month is
            // spread.
            width: dayHeight + 12,
            child: _Figure(day: day, states: states, layers: layers),
          ),
          // Where the page is as high as that of the days, it keeps its own
          // height.
          _ => Center(
            heightFactor: 1,
            child: _Slot(
              day: day,
              states: states,
              layers: layers,
              height: dayHeight + 8,
              width: double.infinity,
              child: _Figure(day: day, states: states, layers: layers),
            ),
          ),
        },
      ),
    );
    // In a date field's popover the bezel is its glass: one frame.
    if (context.getInheritedWidgetOfExactType<_InPopover>() != null) {
      return frame.backgroundColor == null
          ? body
          : DecoratedBox(
              decoration: BoxDecoration(
                color: frame.backgroundColor,
                borderRadius: BorderRadius.circular(
                  theme.radiusBank - StudioMetrics.recessInset,
                ),
              ),
              child: body,
            );
    }
    // A style's sizes hold the bezel; its outline, rim, relief and shadows
    // are the bezel's.
    return ConstrainedBox(
      constraints: frame.box(Size.zero),
      child: StudioSurface(
        decoration: frame.frameOn(
          c.displayDecoration.copyWith(
            radius: theme.radiusBank,
            fill: frame.backgroundColor,
          ),
        ),
        child: body,
      ),
    );
  }
}

// The name of the month over its days. Pressed, it gives way to the months of the
// year, and then to the years.
class _MonthName extends StatelessWidget {
  const _MonthName(this.header);

  final RawCalendarHeaderDetails header;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    Widget name(Color ink, {bool lit = false}) => Text(
      header.label,
      textAlign: TextAlign.center,
      style: theme.textTheme.label.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
        shadows: _glow(c.litLegend, lit),
      ),
    );
    final zoomOut = header.zoomOut;
    if (zoomOut == null) return name(c.onDisplay);
    return RawButton(
      onPressed: zoomOut,
      builder: (context, states, _) => StudioFocusLight(
        edge: studioEdgeLight(
          c,
          states.difference(const {WidgetState.hovered}),
        ),
        radius: theme.radiusSmall,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StudioSpacing.small,
            vertical: StudioSpacing.tight,
          ),
          child: name(
            Color.lerp(c.onDisplay, c.litLegend, studioControlLight(states))!,
            lit: states.contains(WidgetState.pressed),
          ),
        ),
      ),
    );
  }
}

// The slot of a day, a week, a month, a quarter or a year. A chosen one is lit:
// in light mode the slot glows in the indicator's light under a dark figure, in
// dark mode its figure glows in the dark glass.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.day,
    required this.states,
    required this.layers,
    required this.height,
    required this.width,
    required this.child,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<StudioStyle?> layers;

  /// The height of its row.
  final double height;

  /// The most it spreads in its column.
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final pressed = states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final end = day.isChosen;
    final middle = !end && (day.inRange || day.inPreview);
    final lit = end && day.enabled;
    // Its edges on whole pixels, so that a week's band is one piece.
    final band = ColoredBox(
      color: Color.lerp(c.displayLow, c.shadow, 0.05)!,
      isAntiAlias: false,
    );
    // The span's band runs from one end's slot to the other's: whole under a day
    // inside it, half under an end, toward the span.
    final Widget? span = !(day.inRange || day.inPreview)
        ? null
        : middle
        ? band
        : day.unit == RawCalendarUnit.week ||
              day.isRangeStart && (day.isRangeEnd || day.isPreviewEnd)
        ? null
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: day.isRangeStart
                ? [const Spacer(), Expanded(child: band)]
                : [Expanded(child: band), const Spacer()],
          );
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          if (span != null) Positioned.fill(top: 3, bottom: 3, child: span),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, room) => Center(
                child: SizedBox(
                  width: math.min(room.maxWidth, width),
                  height: room.maxHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(StudioSpacing.hair),
                    child: StudioFocusLight(
                      edge: c.focusRing.withValues(alpha: 0),
                      radius: theme.radiusSmall,
                      child: AnimatedStudioSurface(
                        style: RawStyleOf(layers, _statesOf(day, states)),
                        states: states,
                        motion: theme.motion.lamp,
                        decoration: StudioDecoration(
                          fill: lit
                              ? Color.lerp(
                                  c.display,
                                  c.indicator,
                                  night ? 0.08 : 0.42,
                                )!
                              : Color.lerp(c.displayLow, c.shadow, 0.06)!,
                          fillLow: lit
                              ? Color.lerp(
                                  c.displayLow,
                                  c.indicator,
                                  night ? 0.04 : 0.3,
                                )!
                              : Color.lerp(c.display, c.shadow, 0.03)!,
                          depth: StudioDepth.sunk,
                          radius: theme.radiusSmall,
                          edge: c.indicator.withValues(
                            alpha: lit && !night && !focused ? 0.75 : 0,
                          ),
                          // The keyboard's day glows from inside its recess; under a
                          // pointer its legend is lit from behind.
                          focus: focused
                              ? c.focusRing
                              : day.enabled
                              ? studioEdgeLight(c, states)
                              : c.focusRing.withValues(alpha: 0),
                          presence: end || pressed || focused ? 1 : 0,
                        ),
                        child: day.unit == RawCalendarUnit.week ? null : child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // The days of a week stand in their own columns.
          if (day.unit == RawCalendarUnit.week) child,
        ],
      ),
    );
  }
}

// Between the ends of a range nothing is lit, though a week there counts as
// selected.
Set<WidgetState> _statesOf(
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) => {
  ...states.difference(const {WidgetState.selected}),
  if (day.isChosen) WidgetState.selected,
};

// The number or the name of a day, a month, a quarter or a year, with a lamp
// under it for today.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.day,
    required this.states,
    required this.layers,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final List<StudioStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final t = StudioTheme.of(context).textTheme;
    final c = StudioTheme.of(context).colors;
    final night = c.brightness == Brightness.dark;
    final end = day.isChosen;
    final layered = RawStyleOf(layers, _statesOf(day, states));
    final Color figures;
    if (!day.enabled) {
      figures = end ? c.onDisplayMuted : c.disabled;
    } else if (end) {
      figures = night ? c.indicator : c.onIndicator;
    } else if (day.inRange || day.inPreview) {
      figures = night
          ? Color.lerp(c.onDisplay, c.indicator, 0.6)!
          : c.onDisplay;
    } else {
      figures = day.inMonth
          ? layered.foregroundColor ?? c.onDisplay
          : c.onDisplayMuted;
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              day.label,
              maxLines: 1,
              softWrap: false,
              style: layered
                  .text(t.readout.copyWith(fontSize: 15, height: 20 / 15))
                  .copyWith(
                    color: figures,
                    fontWeight: end || day.isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                    shadows: _glow(figures, end && day.enabled && night),
                  ),
            ),
          ),
        ),
        // Today's lamp, lit on a chosen day too, as a latched key keeps its lamp
        // lit.
        SizedBox(
          height: 4,
          child: day.isToday ? const StudioLamp(on: true, size: 4) : null,
        ),
      ],
    );
  }
}

// Marks a calendar inside a date field's popover, which frames it.
class _InPopover extends InheritedWidget {
  const _InPopover({required super.child});

  @override
  bool updateShouldNotify(_InPopover old) => false;
}

// The window a date or time picker shows its value in: StudioSelect's
// window, a glyph at its end, its rim lit while its panel is open.
class _PickerWindow extends StatelessWidget {
  const _PickerWindow({
    required this.anchor,
    required this.text,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.error,
  });

  final RawOverlayAnchor? anchor;
  final String? text;
  final Widget hint;
  final Widget icon;
  final bool enabled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final open = anchor?.isOpen ?? false;
    // Its own error, or the field's round it.
    final error = this.error || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: anchor?.toggle,
      expanded: anchor?.isOpen,
      isError: error,
      // Named by its field, which reads the label on this node; a name of
      // its own would be read twice.
      semanticValue: text,
      excludeSemantics: true,
      builder: (context, states, _) {
        final pressed = enabled && states.contains(WidgetState.pressed);
        final hovered = enabled && states.contains(WidgetState.hovered);
        final now = {
          ...states,
          if (open) WidgetState.focused,
          if (error) WidgetState.error,
        };
        final layered = RawStyleOf([theme.components.textField], now);
        final face = layered.on(
          c.displayDecoration.copyWith(
            radius: theme.radiusKey,
            // Focused, the light round the window is its one edge.
            recessGlow: error
                ? c.danger.withValues(alpha: 0.85)
                : c.indicator.withValues(
                    alpha: states.contains(WidgetState.focused) || open
                        ? 0
                        : pressed
                        ? 0.45
                        : hovered
                        ? 0.22
                        : 0,
                  ),
            focus: open ? c.focusRing : _ring(c, states),
            fill: !enabled
                ? Color.lerp(c.display, c.panelLow, 0.4)
                : pressed
                ? Color.lerp(c.display, c.indicator, 0.18)
                : hovered
                ? Color.lerp(c.display, c.indicator, 0.06)
                : null,
          ),
        );
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawControlBox.grownHeight(
              context,
              theme.controlHeight,
              theme.textTheme.body,
            ),
          ),
          // Focused, the window glows from inside: no ring round it.
          child: StudioFocusLight(
            edge: c.focusRing.withValues(alpha: 0),
            radius: face.radius,
            child: AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: face,
              motion: StudioTheme.of(context).motion.lamp,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: StudioSpacing.medium + 2,
                  end: StudioSpacing.medium,
                  top: StudioSpacing.tight,
                  bottom: StudioSpacing.tight,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: StudioSlotText(
                          text == null ? hint : Text(text!),
                          style: theme.textTheme.body.copyWith(
                            color: !enabled
                                ? c.onDisplayMuted
                                : text == null
                                ? c.onDisplayMuted
                                : c.onDisplay,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: StudioSpacing.small),
                    IconTheme.merge(
                      data: IconThemeData(
                        size: StudioIconSizes.medium,
                        color: !enabled
                            ? c.disabled
                            : open
                            ? c.litLegend
                            : c.onDisplayMuted,
                      ),
                      child: icon,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _labelled(
  Widget box, {
  String? label,
  String? helper,
  String? error,
  Widget? labelWord,
  Widget? helperWord,
  Widget? errorWord,
  required bool enabled,
}) => StudioFieldFrame(
  labelText: label,
  helperText: helper,
  errorText: error,
  label: labelWord,
  helper: helperWord,
  error: errorWord,
  enabled: enabled,
  child: box,
);

// A calendar's popover under its field. It opens on the side that holds
// the whole month as measured, and scrolls when neither side has that much.
RawPopoverPlacement _calendarPlacement(BuildContext context) =>
    const RawPopoverPlacement(
      gap: StudioSpacing.tight,
      margin: StudioSpacing.small,
      matchAnchorWidth: false,
      fit: RawPopoverFit.whole,
    );

// How many columns a month of [unit] has: a day's each, and one for the numbers
// of the weeks.
int _columnsOf(RawCalendarUnit unit, bool? showWeekNumbers) =>
    switch (unit) {
      RawCalendarUnit.day => showWeekNumbers ?? false,
      RawCalendarUnit.week => showWeekNumbers ?? true,
      _ => false,
    }
    ? 8
    : 7;

// The least width a month needs: its 40 px columns inside the bezel.
double _calendarFloorOf(int columns) =>
    columns * 40 + 2 * (StudioSpacing.small + StudioMetrics.recessInset);

// The widest a month spreads: its columns at a key's widest slot inside the
// bezel (about 390 px, more as the text grows), so the week still scans.
double _calendarCap(BuildContext context, int columns) =>
    columns * (_dayHeight(context) + 12) +
    2 * (StudioSpacing.small + StudioMetrics.recessInset);

// A calendar with a Clear key under it while the field holds a value:
// pressing it empties the field and closes the calendar. [clear] null (an
// empty field) shows the calendar alone.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) {
  if (clear == null) return calendar;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      calendar,
      Padding(
        padding: const EdgeInsetsDirectional.only(
          start: StudioSpacing.small,
          end: StudioSpacing.small,
          bottom: StudioSpacing.small,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: StudioButton.text(
            Text(RawWidgetsLocalizations.of(context).clearButtonTooltip),
            onPressed: clear,
          ),
        ),
      ),
    ],
  );
}

// A calendar's popover: as wide as its field, edge to edge, up to a month's
// comfortable width; under a narrower field it keeps a month's width, and
// under a wider one the comfortable width, from the field's leading edge.
// Never wider than the screen allows.
// [beside]: what stands beside the month, where there is room for it.
Widget _panel(
  BuildContext context,
  RawPopoverInfo info,
  Widget child, {
  double beside = 0,
  int columns = 7,
}) => FadeTransition(
  opacity: info.animation,
  child: SizedBox(
    width:
        beside > 0 &&
            info.maxSize.width >= _calendarFloorOf(columns) + beside + 24
        ? math.min(info.maxSize.width, _calendarCap(context, columns) + beside)
        : math.min(
            info.maxSize.width,
            info.anchorRect.width.clamp(
              _calendarFloorOf(columns),
              _calendarCap(context, columns),
            ),
          ),
    child: StudioListBezel(
      child: _InPopover(child: SingleChildScrollView(child: child)),
    ),
  ),
);

// The glass window a day and a time are typed in: the readout's glass,
// lit amber at its edge while the keys are in it; the segment the keys are
// on glows in the lit legend's light, as a readout's digit does. [trailing]
// stands at its end (the calendar's key; the clock's glyph).
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentWindow(
  BuildContext context, {
  required StudioStyle? style,
  required bool enabled,
  required bool error,
  required Widget trailing,
  bool beside = false,
}) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final figures = theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  return (
    frame: (context, states, segments) {
      final faulty =
          error ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      final hovered = enabled && states.contains(WidgetState.hovered);
      final focused = states.contains(WidgetState.focused);
      final layered = RawStyleOf(
        [style, theme.components.textField],
        {...states, if (faulty) WidgetState.error},
      );
      final face = layered.on(
        c.displayDecoration.copyWith(
          radius: theme.radiusKey,
          recessGlow: faulty
              ? c.danger.withValues(alpha: 0.85)
              : c.indicator.withValues(
                  alpha: focused
                      ? 0
                      : hovered
                      ? 0.22
                      : 0,
                ),
          focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
          fill: !enabled
              ? Color.lerp(c.display, c.panelLow, 0.4)
              : hovered
              ? Color.lerp(c.display, c.indicator, 0.06)
              : null,
        ),
      );
      final glass = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawControlBox.grownHeight(
            context,
            theme.controlHeight,
            theme.textTheme.body,
          ),
        ),
        // Focused, the window glows from inside: no ring round it.
        child: StudioFocusLight(
          edge: c.focusRing.withValues(alpha: 0),
          radius: face.radius,
          child: AnimatedStudioSurface(
            style: layered,
            states: states,
            decoration: face,
            motion: theme.motion.lamp,
            child: Padding(
              // The first figure starts where a text field's text does.
              padding: const EdgeInsetsDirectional.only(
                start: StudioSpacing.medium + StudioSpacing.hair - _figureRoom,
                end: StudioSpacing.tight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: segments,
                    ),
                  ),
                  if (!beside) ...[
                    const SizedBox(width: StudioSpacing.tight),
                    trailing,
                  ],
                ],
              ),
            ),
          ),
        ),
      );
      if (!beside) return glass;
      // A key of its own beside the glass, as a deck's keys sit by its
      // readout.
      return Row(
        children: [
          Expanded(child: glass),
          const SizedBox(width: StudioSpacing.small),
          trailing,
        ],
      );
    },
    literal: (context, literal) =>
        Text(literal, style: figures.copyWith(color: c.onDisplayMuted)),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      final touch = RawTapTargets.of(context).touch;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: touch.width * 0.75,
          minHeight: RawControlBox.grownHeight(
            context,
            theme.controlHeight,
            theme.textTheme.body,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _figureRoom),
            child: Text(
              segment.text,
              style: figures.copyWith(
                color: !enabled || segment.isPlaceholder
                    ? c.onDisplayMuted
                    : on
                    ? c.litLegend
                    : c.onDisplay,
                shadows: _glow(c.litLegend, on),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A field to type a date and a time in, with a button that opens a calendar.
/// There "OK" sets both, and "Cancel" or Escape keeps the old value.
///
/// ```dart
/// StudioDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class StudioDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const StudioDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The date and time; null while a part of it is missing.
  final DateTime? value;

  /// Called with the new date and time, or with null when a part of it is
  /// cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time the calendar begins with while [value] is null; null leaves it to
  /// be typed.
  final RawTimeOfDay? initialTime;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `iconColor`, `alignment`, `iconSize` and `mouseCursor`. Also
  /// uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final c = StudioTheme.of(context).colors;
    final enabled = onChanged != null;
    final name = labelText ?? semanticLabel;
    Widget field(RawOverlayAnchor? anchor) {
      final window = _segmentWindow(
        context,
        style: style,
        enabled: enabled,
        error: errorText != null,
        beside: true,
        trailing: RawOpener(
          isOpen: anchor?.isOpen,
          child: StudioIconButton(
            icon: const StudioGlyph(RawGlyph.calendar),
            tooltip: words.datePickerHelpText,
            selected: anchor?.isOpen,
            onPressed: anchor?.toggle,
          ),
        ),
      );
      return RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: name,
        autofocus: autofocus,
        frameBuilder: window.frame,
        literalBuilder: window.literal,
        segmentBuilder: window.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: StudioSpacing.tight,
        separatorBuilder: (context) =>
            const SizedBox(width: StudioSpacing.small),
      );
    }

    return _labelled(
      !enabled
          ? field(null)
          : RawPopover(
              motion: RawMotion.spring(
                dampingRatio: StudioTheme.of(context)
                    .motion
                    .overlay
                    .dampingRatio,
                stiffness: StudioTheme.of(context).motion.overlay.stiffness,
              ),
              semanticLabel: words.datePickerHelpText,
              placement: _calendarPlacement(context),
              anchorBuilder: (context, anchor) => field(anchor),
              overlayBuilder: (context, info) => _panel(
                context,
                info,
                RawDateTimePicker(
                  initialValue: value,
                  initialTime: initialTime,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  currentDate: currentDate,
                  selectable: selectableDayPredicate,
                  onCancel: info.close,
                  onCommit: (when) {
                    info.close();
                    onChanged?.call(when);
                  },
                  builder: (context, picker) {
                    final time = _segmentWindow(
                      context,
                      style: style,
                      enabled: true,
                      error: false,
                      trailing: IconTheme.merge(
                        data: IconThemeData(
                          size: StudioIconSizes.medium,
                          color: c.onDisplayMuted,
                        ),
                        child: const Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: StudioSpacing.small,
                          ),
                          child: StudioGlyph(RawGlyph.clock),
                        ),
                      ),
                    );
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StudioCalendar(
                          firstDate: firstDate,
                          lastDate: lastDate,
                          selectedDate: picker.calendar.selectedDate,
                          currentDate: currentDate,
                          selectableDayPredicate: selectableDayPredicate,
                          autofocus: true,
                          onDateChanged: picker.calendar.select,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            StudioSpacing.small,
                            0,
                            StudioSpacing.small,
                            StudioSpacing.small,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              RawTimeField(
                                value: picker.time,
                                onChanged: picker.onTimeChanged,
                                onEditingComplete: picker.commit,
                                alwaysUse24HourFormat: alwaysUse24HourFormat,
                                semanticLabel: words.timePickerInputHelpText,
                                frameBuilder: time.frame,
                                literalBuilder: time.literal,
                                segmentBuilder: time.segment,
                              ),
                              const SizedBox(height: StudioSpacing.medium),
                              Wrap(
                                alignment: WrapAlignment.end,
                                spacing: StudioSpacing.small,
                                runSpacing: StudioSpacing.small,
                                children: [
                                  StudioButton(
                                    Text(words.cancelButtonLabel),
                                    onPressed: picker.cancel,
                                  ),
                                  StudioButton.lit(
                                    Text(words.okButtonLabel),
                                    onPressed: picker.commit,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
      label: labelText,
      helper: helperText,
      error: errorText,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field that opens a [StudioCalendar] to choose a day in. A button below the
/// calendar clears the field, unless [clearable] is false.
///
/// ```dart
/// StudioDatePicker(labelText: 'Release date', value: day, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => day = d))
/// ```
class StudioDatePicker extends StatelessWidget {
  /// A field with [value].
  const StudioDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.clearable = true,
    this.style,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the day the user chose, or with null when the field is
  /// cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// Whether the field can be cleared.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty; null says "Choose a day" in the user's language, or
  /// "Select date" with another [unit].
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style of the calendar.
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final hint =
        this.hint ??
        Text(
          hintText ??
              (unit == RawCalendarUnit.day
                  ? StudioLocalizations.of(context).datePickerHintText
                  : words.datePickerHelpText),
        );
    final enabled = onChanged != null;
    final text = value == null
        ? null
        : RawPeriodWords.of(context).dateLabel(
            value!,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    return _labelled(
      !enabled
          ? _PickerWindow(
              anchor: null,
              text: text,
              hint: hint,
              icon: const StudioGlyph(RawGlyph.calendar),
              enabled: false,
              error: errorText != null || error != null,
            )
          : RawPopover(
              // The calendar's surface is named for its purpose; the field
              // is heard by its label once, on the field.
              motion: RawMotion.spring(
                dampingRatio: StudioTheme.of(context)
                    .motion
                    .overlay
                    .dampingRatio,
                stiffness: StudioTheme.of(context).motion.overlay.stiffness,
              ),
              semanticLabel: words.datePickerHelpText,
              placement: _calendarPlacement(context),
              anchorBuilder: (context, anchor) => _PickerWindow(
                anchor: anchor,
                text: text,
                hint: hint,
                icon: const StudioGlyph(RawGlyph.calendar),
                enabled: true,
                error: errorText != null || error != null,
              ),
              overlayBuilder: (context, info) => _panel(
                context,
                info,
                _clearable(
                  context,
                  StudioCalendar(
                    firstDate: firstDate,
                    lastDate: lastDate,
                    selectedDate: value,
                    unit: unit,
                    currentDate: currentDate,
                    firstWeekday: firstWeekday,
                    showWeekNumbers: showWeekNumbers,
                    autofocus: true,
                    style: style,
                    onDateChanged: (d) {
                      info.close();
                      onChanged?.call(d);
                    },
                  ),
                  value == null || !clearable
                      ? null
                      : () {
                          info.close();
                          onChanged?.call(null);
                        },
                ),
                columns: _columnsOf(unit, showWeekNumbers),
              ),
            ),
      label: labelText,
      helper: helperText,
      error: errorText,
      labelWord: label,
      helperWord: helper,
      errorWord: error,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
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
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(
        FlagProperty('clearable', value: clearable, ifFalse: 'not clearable'),
      );
  }
}

/// A field that opens a [StudioCalendar] to choose the first and the last day
/// of a range in. A button below the calendar clears the field, unless
/// [clearable] is false.
///
/// ```dart
/// StudioDateRangePicker(labelText: 'Recording days', value: span, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (r) => setState(() => span = r))
/// ```
class StudioDateRangePicker extends StatelessWidget {
  /// A field with [value].
  const StudioDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.clearable = true,
    this.style,
  });

  /// The chosen range.
  final StudioDateRange? value;

  /// Called with the range the user chose, or with null when the field is
  /// cleared; null disables it.
  final ValueChanged<StudioDateRange?>? onChanged;

  /// Whether the field can be cleared.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty; null says "Choose the days" in the user's
  /// language, or "Select date range" with another [unit].
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, as "Last 7 days", beside the calendar or in a
  /// row above it.
  final List<RawNamedDateRange> namedRanges;

  /// The style of the calendar.
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final hint =
        this.hint ??
        Text(
          hintText ??
              (unit == RawCalendarUnit.day
                  ? StudioLocalizations.of(context).dateRangePickerHintText
                  : words.dateRangePickerHelpText),
        );
    final enabled = onChanged != null;
    final text = value == null
        ? null
        : unit != RawCalendarUnit.day
        ? RawPeriodWords.of(context).rangeLabel(
            RawDateRange(value!.start, value!.end),
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          )
        : '${words.formatMediumDate(value!.start)} – '
              '${words.formatMediumDate(value!.end)}';
    return _labelled(
      !enabled
          ? _PickerWindow(
              anchor: null,
              text: text,
              hint: hint,
              icon: const Icon(LucideIcons.calendarRange),
              enabled: false,
              error: errorText != null || error != null,
            )
          : RawPopover(
              // The calendar's surface is named for its purpose; the field
              // is heard by its label once, on the field.
              motion: RawMotion.spring(
                dampingRatio: StudioTheme.of(context)
                    .motion
                    .overlay
                    .dampingRatio,
                stiffness: StudioTheme.of(context).motion.overlay.stiffness,
              ),
              semanticLabel: words.datePickerHelpText,
              placement: _calendarPlacement(context),
              anchorBuilder: (context, anchor) => _PickerWindow(
                anchor: anchor,
                text: text,
                hint: hint,
                icon: const Icon(LucideIcons.calendarRange),
                enabled: true,
                error: errorText != null || error != null,
              ),
              overlayBuilder: (context, info) => _panel(
                context,
                info,
                _clearable(
                  context,
                  StudioCalendar.range(
                    firstDate: firstDate,
                    lastDate: lastDate,
                    selectedRange: value,
                    unit: unit,
                    currentDate: currentDate,
                    firstWeekday: firstWeekday,
                    showWeekNumbers: showWeekNumbers,
                    namedRanges: namedRanges,
                    autofocus: true,
                    style: style,
                    onRangeChanged: (r) {
                      info.close();
                      onChanged?.call(r);
                    },
                  ),
                  value == null || !clearable
                      ? null
                      : () {
                          info.close();
                          onChanged?.call(null);
                        },
                ),
                beside: namedRanges.isEmpty ? 0 : StudioNamedRanges.room,
                columns: _columnsOf(unit, showWeekNumbers),
              ),
            ),
      label: labelText,
      helper: helperText,
      error: errorText,
      labelWord: label,
      helperWord: helper,
      errorWord: error,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        DiagnosticsProperty<StudioDateRange>(
          'value',
          value,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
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
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(
        FlagProperty('clearable', value: clearable, ifFalse: 'not clearable'),
      );
  }
}

// A drum's row, and how many rows show through the housing.
const double _drumRow = 36;
const int _drumRows = 5;

// Studio's thumbwheel drums on ui_core's wheel picker: the labels on a drum
// turning behind the window, the row in the window lit, the drum's curve
// fading its rows into the housing above and below the window. A drum with
// the keyboard lights its window's rim.
Widget _drums(
  BuildContext context, {
  required List<RawPickerColumn> columns,
  required List<int> selection,
  required ValueChanged<List<int>>? onChanged,
  required double width,
  String? semanticLabel,
  bool autofocus = false,
  Widget Function(BuildContext context, List<Widget> columns)? layout,
}) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final enabled = onChanged != null;
  return RawPicker(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.move.dampingRatio,
      stiffness: StudioTheme.of(context).motion.move.stiffness,
    ),
    columns: (_) => columns,
    autofocus: autofocus,
    selection: selection,
    onChanged: onChanged,
    itemExtent: _drumRow,
    visibleItemCount: _drumRows,
    // The drum's shape as it was: a wide drum, its outer rows leaning back.
    diameterRatio: 1.4,
    perspective: 0.004,
    squeeze: 1,
    semanticLabel: semanticLabel,
    layoutBuilder:
        layout ??
        (context, columns) =>
            Row(mainAxisSize: MainAxisSize.min, children: columns),
    itemBuilder: (context, row) {
      final here = row.selected;
      final light = !enabled || !row.enabled
          ? c.disabled
          : here
          ? c.readoutLit
          // In light mode the rows round the chosen one read on the lit glass;
          // in dark mode they fade into the dark glass and still read.
          : c.litReadout
          ? c.onReadoutMuted
          : c.onReadout.withValues(alpha: 0.55);
      return Center(
        child: Text(
          row.label,
          maxLines: 1,
          style: theme.textTheme.readout.copyWith(
            fontSize: here ? 20 : 17,
            color: light,
            shadows: c.litReadout ? null : _glow(light, here && enabled),
          ),
        ),
      );
    },
    columnBuilder: (context, column, wheel) {
      // ui_core's column is focused for the keyboard only (RawFocusShown).
      final focused = column.states.contains(WidgetState.focused);
      return SizedBox(
        width: width,
        height: _drumRow * _drumRows,
        child: Stack(
          children: [
            // The window's slot across the middle, its rim lit while the
            // drum has the keyboard.
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  height: _drumRow,
                  child: AnimatedStudioSurface(
                    motion: StudioTheme.of(context).motion.lamp,
                    decoration: StudioDecoration(
                      fill: Color.lerp(c.readout, c.shadow, 0.1)!,
                      fillLow: c.readout,
                      depth: StudioDepth.sunk,
                      radius: theme.radiusSmall,
                      focus: focused
                          ? c.focusRing
                          : c.focusRing.withValues(alpha: 0),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            // The drum's curve: its rows fade away into the housing above
            // and below the window. The rows fade, not the housing: its wall
            // and its lip's shade stay whole.
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const RawLinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0xFF000000),
                    Color(0xFF000000),
                    Color(0x00000000),
                  ],
                  stops: [0, 0.32, 0.68, 1],
                ).createShader(bounds),
                child: wheel,
              ),
            ),
          ],
        ),
      );
    },
  );
}

// The dark housing a drum or two turn in, at the relief and corners of [layered] (the picker's style).
Widget _housing(
  StudioColors c,
  double radius,
  Widget child, {
  required RawStyleOf layered,
  bool error = false,
}) => StudioSurface(
  // In error its rim is the danger light; the field round it says so.
  decoration: layered.reliefOn(
    c.readoutDecoration.copyWith(
      radius: radius,
      recessGlow: c.danger.withValues(alpha: error ? 0.85 : 0),
    ),
  ),
  child: RawClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.small),
      child: child,
    ),
  ),
);

/// A wheel to choose one of [items] with. Drag it or use the arrow keys.
///
/// ```dart
/// StudioWheelPicker<int>(items: const [1, 2, 3, 4], value: takes, labelOf: (n) => '$n', semanticLabel: 'Takes', onChanged: (n) => setState(() => takes = n))
/// ```
class StudioWheelPicker<T> extends StatelessWidget {
  /// A wheel with [items], of which [value] is chosen.
  const StudioWheelPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelOf,
    this.semanticLabel,
    this.width = 120,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.wheelPicker].
  final StudioStyle? style;

  /// The items, in order.
  final List<T> items;

  /// The chosen item.
  final T value;

  /// Called with the item when the wheel stops; null disables it.
  final ValueChanged<T>? onChanged;

  /// The text of an item.
  final String Function(T item) labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width.
  final double width;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.wheelPicker,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final change = onChanged;
    return _housing(
      layered: RawStyleOf([
        style,
        StudioTheme.of(context).components.wheelPicker,
      ], const {}),
      c,
      StudioTheme.of(context).radiusBank,
      _drums(
        context,
        columns: [
          RawPickerColumn(
            itemCount: items.length,
            itemLabel: (i) => labelOf(items[i]),
            semanticLabel: semanticLabel,
          ),
        ],
        selection: [math.max(0, items.indexOf(value))],
        width: width,
        onChanged: change == null ? null : (s) => change(items[s.first]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length));
  }
}

/// Two wheels to choose a time with, on a 24-hour clock. The hours stand on the
/// left in every language.
///
/// ```dart
/// StudioTimePicker(value: const StudioTime(hour: 19, minute: 30), onChanged: (t) => setState(() => start = t))
/// ```
class StudioTimePicker extends StatelessWidget {
  /// A time picker at [value].
  const StudioTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.semanticLabel,
    this.errorText,
    this.error,
    this.style,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// Its style, over [StudioComponentThemes.timePicker].
  final StudioStyle? style;

  /// The time.
  final StudioTime value;

  /// Called with the time when a wheel stops; null disables it.
  final ValueChanged<StudioTime>? onChanged;

  /// The step between the minutes.
  final int minuteInterval;

  /// The name for a screen reader, which reads "Hour" or "Minute" after it.
  final String? semanticLabel;

  /// The error text under it. An empty one shows the error without a text.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final picker = studioPartStyled(
      context,
      style: style,
      component: StudioTheme.of(context).components.timePicker,
      child: _build(context),
    );
    return studioErrorUnder(
      errorText: errorText,
      error: error,
      enabled: onChanged != null,
      crossAxisAlignment: CrossAxisAlignment.start,
      child: picker,
    );
  }

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    // Two figures in the reader's digits (Arabic-Indic in Arabic), and each
    // drum named in the reader's words: "Hour", "Minute", after the
    // picker's own name when it has one.
    final words = RawWidgetsLocalizations.of(context);
    String named(String drum) => semanticLabel == null
        ? drum
        : '$semanticLabel${words.listSeparator}$drum';
    String two(int n) => n < 10
        ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
        : words.formatDecimal(n);
    // Its own error, or a field's round it.
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return _housing(
      layered: RawStyleOf([
        style,
        StudioTheme.of(context).components.timePicker,
      ], const {}),
      c,
      StudioTheme.of(context).radiusBank,
      error: wrong,
      // Hours then minutes, left to right, in a right-to-left language too,
      // as Material's time picker keeps them.
      Directionality(
        textDirection: TextDirection.ltr,
        child: _drums(
          context,
          semanticLabel: semanticLabel,
          columns: [
            RawPickerColumn(
              itemCount: 24,
              itemLabel: two,
              semanticLabel: named(words.timePickerHourLabel),
            ),
            RawPickerColumn(
              itemCount: minutes.length,
              itemLabel: (i) => two(minutes[i]),
              semanticLabel: named(words.timePickerMinuteLabel),
            ),
          ],
          selection: [value.hour, math.max(0, minutes.indexOf(value.minute))],
          width: 64,
          onChanged: change == null
              ? null
              : (s) => change(StudioTime(hour: s[0], minute: minutes[s[1]])),
          // The two drums with a lit colon between them.
          layout: (context, drums) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              drums[0],
              ExcludeSemantics(
                child: Text(
                  ':',
                  style: theme.textTheme.readout.copyWith(
                    fontSize: 20,
                    color: change == null ? c.disabled : c.readoutLit,
                    shadows: c.litReadout
                        ? null
                        : _glow(c.indicator, change != null),
                  ),
                ),
              ),
              drums[1],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<StudioTime>('value', value));
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// StudioTimeRangePicker(labelText: 'Session', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class StudioTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const StudioTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.minuteInterval = 1,
    this.alwaysUse24HourFormat,
    this.style,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// The step between the minutes on the wheels.
  final int minuteInterval;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `iconColor`, `alignment`, `iconSize` and `mouseCursor`. Also
  /// uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = StudioTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    Widget field(RawOverlayAnchor? anchor) {
      final window = _segmentWindow(
        context,
        style: style,
        enabled: enabled,
        error: error != null,
        beside: true,
        trailing: RawOpener(
          isOpen: anchor?.isOpen,
          child: StudioIconButton(
            icon: const StudioGlyph(RawGlyph.clock),
            tooltip: words.timePickerDialHelpText,
            selected: anchor?.isOpen,
            onPressed: anchor?.toggle,
          ),
        ),
      );
      return RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: h24,
        semanticLabel: labelText ?? semanticLabel,
        frameBuilder: (context, states, times) => window.frame(
          context,
          states,
          // On one line, or under one another where that is too long.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StudioSpacing.medium,
            children: [
              times,
              if (range != null && !isWrong)
                // A screen reader hears it with the range.
                ExcludeSemantics(
                  child: Padding(
                    // Where the figures begin, and clear of the window's foot on
                    // a line of its own.
                    padding: const EdgeInsets.symmetric(
                      horizontal: _figureRoom,
                      vertical: StudioSpacing.small,
                    ),
                    child: Text(
                      [
                        periods.durationLabel(range.duration),
                        if (range.endsNextDay) periods.nextDayLabel,
                      ].join(' · '),
                      style: theme.textTheme.caption.copyWith(
                        color: theme.colors.onDisplayMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        separatorBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.tight),
          child: window.literal(context, '–'),
        ),
        literalBuilder: window.literal,
        segmentBuilder: window.segment,
      );
    }

    return _labelled(
      !enabled
          ? field(null)
          : RawPopover(
              motion: RawMotion.spring(
                dampingRatio: theme.motion.overlay.dampingRatio,
                stiffness: theme.motion.overlay.stiffness,
              ),
              semanticLabel: words.timePickerDialHelpText,
              placement: _calendarPlacement(context),
              anchorBuilder: (context, anchor) => field(anchor),
              overlayBuilder: (context, info) => _panel(
                context,
                info,
                _TimeRangePanel(
                  value: range,
                  h24: h24,
                  minuteInterval: minuteInterval,
                  onCancel: info.close,
                  onCommit: (next) {
                    info.close();
                    change(next);
                  },
                ),
              ),
            ),
      label: labelText,
      helper: helperText,
      error: error,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(IntProperty('minuteInterval', minuteInterval, defaultValue: 1));
  }
}

// What a time range picker opens: one set of wheels for the start and the end.
// They change a draft until OK.
class _TimeRangePanel extends StatefulWidget {
  const _TimeRangePanel({
    required this.value,
    required this.h24,
    required this.minuteInterval,
    required this.onCancel,
    required this.onCommit,
  });

  final RawTimeRange? value;
  final bool h24;
  final int minuteInterval;
  final VoidCallback onCancel;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimeRangePanel> createState() => _TimeRangePanelState();
}

class _TimeRangePanelState extends State<_TimeRangePanel> {
  late RawTimeRange _draft;
  bool _isEnd = false;

  @override
  void initState() {
    super.initState();
    // Without a range the hour that comes.
    final next = DateTime.now().hour + 1;
    _draft =
        widget.value ??
        RawTimeRange(
          RawTimeOfDay(hour: next % 24, minute: 0),
          RawTimeOfDay(hour: (next + 1) % 24, minute: 0),
        );
  }

  void _turn(RawTimeOfDay time) => setState(
    () => _draft = _isEnd
        ? RawTimeRange(_draft.start, time)
        : RawTimeRange(time, _draft.end),
  );

  Widget _wheels(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final pattern = words.timeFieldPattern(
      alwaysUse24HourFormat: widget.h24,
      showSeconds: false,
    );
    final clock = RegExp('[hHkK]').firstMatch(pattern)?.group(0) ?? 'H';
    final twelve = clock == 'h' || clock == 'K';
    // The clock starts at 1 where midnight is 12 or 24.
    final named = clock == 'h' || clock == 'k';
    final half = twelve ? 12 : 24;
    String two(int n) => n < 10
        ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
        : words.formatDecimal(n);
    final first = twelve && pattern.indexOf('a') < pattern.indexOf(clock);
    final dayPeriod = RawPickerColumn(
      itemCount: 2,
      itemLabel: (i) => i == 0
          ? words.anteMeridiemAbbreviation
          : words.postMeridiemAbbreviation,
      semanticLabel: words.timeFieldDayPeriodLabel,
    );
    final time = _isEnd ? _draft.end : _draft.start;
    final at = [
      time.hour % half,
      time.minute ~/ widget.minuteInterval,
      if (twelve) time.hour ~/ 12,
    ];
    // A clock's hours stand left of its minutes in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: _drums(
        context,
        autofocus: true,
        width: 64,
        columns: [
          if (first) dayPeriod,
          RawPickerColumn(
            itemCount: half,
            itemLabel: (i) {
              final shown = named && i == 0 ? half : i;
              return pattern.contains('$clock$clock')
                  ? two(shown)
                  : words.formatDecimal(shown);
            },
            looping: true,
            semanticLabel: words.timePickerHourLabel,
          ),
          RawPickerColumn(
            itemCount: 60 ~/ widget.minuteInterval,
            itemLabel: (i) => two(i * widget.minuteInterval),
            looping: true,
            semanticLabel: words.timePickerMinuteLabel,
          ),
          if (twelve && !first) dayPeriod,
        ],
        selection: first ? [at[2], at[0], at[1]] : at,
        onChanged: (s) {
          final [hour, minute, ...rest] = first ? [s[1], s[2], s[0]] : s;
          _turn(
            RawTimeOfDay(
              hour: hour + (rest.isEmpty ? 0 : 12 * rest.single),
              minute: minute * widget.minuteInterval,
            ),
          );
        },
        layout: (context, drums) =>
            Row(mainAxisAlignment: MainAxisAlignment.center, children: drums),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    String named(String name, RawTimeOfDay time) =>
        '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: widget.h24)}';
    final commit = _draft.isEmpty ? null : () => widget.onCommit(_draft);
    return CallbackShortcuts(
      bindings: {
        if (commit != null) ...{
          // Not as it repeats: Enter may still be down from opening the wheels.
          const SingleActivator(
            LogicalKeyboardKey.enter,
            includeRepeats: false,
          ): commit,
          const SingleActivator(
            LogicalKeyboardKey.numpadEnter,
            includeRepeats: false,
          ): commit,
        },
      },
      child: Padding(
        padding: const EdgeInsets.all(StudioSpacing.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: StudioSpacing.medium,
          children: [
            StudioSegmentedButton(
              expand: true,
              segments: [
                StudioSegment(
                  value: false,
                  label: Text(named(periods.startTimeLabel, _draft.start)),
                ),
                StudioSegment(
                  value: true,
                  label: Text(named(periods.endTimeLabel, _draft.end)),
                ),
              ],
              value: _isEnd,
              onChanged: (isEnd) => setState(() => _isEnd = isEnd),
            ),
            _housing(
              theme.colors,
              theme.radiusBank,
              _wheels(context),
              layered: RawStyleOf([theme.components.timePicker], const {}),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: StudioSpacing.small,
              runSpacing: StudioSpacing.small,
              children: [
                StudioButton(
                  Text(words.cancelButtonLabel),
                  onPressed: widget.onCancel,
                ),
                StudioButton.lit(Text(words.okButtonLabel), onPressed: commit),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A colour picker: an area for brightness and saturation, a slider for the hue
/// and, with [showAlpha], one for the opacity. The chosen colour shows below
/// with its code. The arrow keys move the knobs.
///
/// ```dart
/// StudioColorPicker(value: tint, onChanged: (c) => setState(() => tint = c))
/// ```
class StudioColorPicker extends StatefulWidget {
  /// A colour picker at [value].
  const StudioColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.colorPicker].
  final StudioStyle? style;

  /// The colour.
  final Color value;

  /// Called as the colour changes.
  final ValueChanged<Color> onChanged;

  /// Whether it has a slider for the opacity.
  final bool showAlpha;

  @override
  State<StudioColorPicker> createState() => _StudioColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('value', value));
  }
}

class _StudioColorPickerState extends State<StudioColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) widget.onChanged(_controller.color);
  }

  @override
  void didUpdateWidget(StudioColorPicker old) {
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

  Widget _thumb(StudioColors c, Set<WidgetState> states, Color fill) => Center(
    child: SizedBox.square(
      dimension: 22,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(color: c.cap, width: 4),
          boxShadow: [
            BoxShadow(
              color: c.shadow.withValues(alpha: 0.5),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
            if (states.contains(WidgetState.focused))
              // The thumb lights itself: a soft glow, no ring.
              BoxShadow(
                color: studioFocusLight(c).withValues(alpha: 0.9),
                blurRadius: 6,
                spreadRadius: 1.5,
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: widget.style,
    component: StudioTheme.of(context).components.colorPicker,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    // The picture in its window is concentric with it: the window's radius
    // less the lip round it.
    const lip = StudioMetrics.recessInset - 1;
    Widget window(Widget child, double radius) => StudioSurface(
      decoration: RawStyleOf([
        widget.style,
        StudioTheme.of(context).components.colorPicker,
      ], const {}).reliefOn(c.recessDecoration.copyWith(radius: radius)),
      child: Padding(
        padding: const EdgeInsets.all(lip),
        child: RawClipRRect(
          borderRadius: BorderRadius.circular(radius - lip),
          child: child,
        ),
      ),
    );
    return RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      areaHeight: 180,
      areaBuilder: (context, area) => window(
        CustomPaint(painter: _AreaPainter(area.color.hue), size: Size.infinite),
        theme.radiusKey,
      ),
      areaThumbBuilder: (context, area) =>
          _thumb(c, area.states, area.color.toColor().withValues(alpha: 1)),
      trackBuilder: (context, channel, color) => Center(
        child: SizedBox(
          height: 16,
          child: window(
            CustomPaint(
              painter: _TrackPainter(channel, color, c.cap, c.capLow),
              size: Size.infinite,
            ),
            8,
          ),
        ),
      ),
      thumbBuilder: (context, states) =>
          _thumb(c, states, _controller.color.withValues(alpha: 1)),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: StudioSpacing.small),
            part,
          ],
          const SizedBox(height: StudioSpacing.medium),
          ValueListenableBuilder<HSVColor>(
            valueListenable: _controller,
            builder: (context, hsv, _) => Row(
              children: [
                SizedBox.square(
                  dimension: theme.controlHeight,
                  child: StudioSurface(
                    decoration: c.recessDecoration.copyWith(
                      radius: theme.controlHeight / 2,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(StudioMetrics.recessInset),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hsv.toColor(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: StudioSpacing.medium),
                // At large text the readout steps down to fit beside the
                // swatch.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: StudioReadout(_controller.hex, minWidth: 104),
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
  _TrackPainter(this.channel, this.color, this.check, this.checkLow);

  final RawColorChannel channel;
  final HSVColor color;
  final Color check;
  final Color checkLow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final List<Color> colors;
    switch (channel) {
      case RawColorChannel.hue:
        colors = [
          for (var h = 0; h <= 360; h += 60)
            HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
        ];
      case RawColorChannel.saturation:
        colors = [
          color.withSaturation(0).withAlpha(1).toColor(),
          color.withSaturation(1).withAlpha(1).toColor(),
        ];
      case RawColorChannel.brightness:
        colors = [
          const Color(0xFF000000),
          color.withValue(1).withAlpha(1).toColor(),
        ];
      case RawColorChannel.alpha:
        // A check under the opacity, so its fall reads.
        const cell = 4.0;
        for (var x = 0.0; x < size.width; x += cell) {
          for (var y = 0.0; y < size.height; y += cell) {
            final odd = ((x / cell).floor() + (y / cell).floor()).isOdd;
            canvas.drawRect(
              Rect.fromLTWH(x, y, cell, cell),
              Paint()..color = odd ? check : checkLow,
            );
          }
        }
        colors = [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    }
    canvas.drawRect(
      rect,
      Paint()..shader = RawLinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel ||
      old.color != color ||
      old.check != check ||
      old.checkLow != checkLow;
}

/// The two values of a [StudioRangeFader].
///
/// ```dart
/// const StudioRangeValues(10, 40)
/// ```
@immutable
class StudioRangeValues {
  /// The values from [start] to [end].
  const StudioRangeValues(this.start, this.end);

  /// The lower value.
  final double start;

  /// The upper value.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is StudioRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'StudioRangeValues($start, $end)';
}

/// A slider with two knobs, for a range. The arrow keys move the knob with the
/// focus.
///
/// ```dart
/// StudioRangeFader(values: const StudioRangeValues(10, 40), max: 60, startLabel: 'Shortest', endLabel: 'Longest', onChanged: (v) => setState(() => lengths = v))
/// ```
class StudioRangeFader extends StatelessWidget {
  /// A slider at [values].
  const StudioRangeFader({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.startLabel,
    this.endLabel,
    this.semanticFormatter,
    this.style,
  });

  /// The two values.
  final StudioRangeValues values;

  /// Called as a knob moves; null disables it.
  final ValueChanged<StudioRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// How many steps it has; null moves freely.
  final int? divisions;

  /// The name of the lower knob, for a screen reader.
  final String? startLabel;

  /// The name of the upper knob, for a screen reader.
  final String? endLabel;

  /// The value as a screen reader says it.
  final String Function(double value)? semanticFormatter;

  /// Its style, over [StudioComponentThemes.fader].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `padding`, `alignment`,
  /// `textStyle`, `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final frame = RawStyleOf([style, theme.components.fader], const {});
    final lit = frame.backgroundColor ?? c.indicator;
    const cap = StudioFader.cap;
    // An app's outline, rim, relief and shadows on the slot.
    final framed = frame
        .frameOn(
          const StudioDecoration(
            fill: Color(0x00000000),
            fillLow: Color(0x00000000),
            depth: StudioDepth.sunk,
            radius: StudioFader.slot / 2,
          ),
        )
        .resolveCorners(theme);
    final direction = Directionality.of(context);
    // A style's sizes hold the whole fader.
    return ConstrainedBox(
      constraints: frame.box(Size.zero),
      child: RawRangeSlider(
        values: RawRangeValues(values.start, values.end),
        onChanged: change == null
            ? null
            : (v) => change(StudioRangeValues(v.start, v.end)),
        min: min,
        max: max,
        divisions: divisions,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatter,
        thumbSize: Size(
          cap.width + 8,
          math.max(cap.height, RawTapTargets.of(context).sizeOn().height),
        ),
        trackBuilder: (context, track) => SizedBox(
          height: StudioFader.slot,
          child: CustomPaint(
            painter: _RangeSlotPainter(
              start: track.start,
              end: track.end,
              light: StudioLight.of(context),
              lit: lit,
              enabled: track.enabled,
              rtl: direction == TextDirection.rtl,
              ratio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
              slotRadii: framed.borderRadius?.resolve(direction),
              slotShape: framed.shape,
              slotRim: framed.edge,
              relief: framed.relief,
              shadows: framed.shadows,
            ),
            size: Size.infinite,
          ),
        ),
        thumbBuilder: (context, index, states) {
          final enabled = !states.contains(WidgetState.disabled);
          final held =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          return Center(
            child: SizedBox(
              width: cap.width,
              height: cap.height,
              child: StudioSurface(
                decoration: StudioDecoration(
                  fill: enabled ? c.cap : Color.lerp(c.cap, c.panelLow, 0.4)!,
                  fillLow: enabled
                      ? c.capLow
                      : Color.lerp(c.capLow, c.panelLow, 0.4)!,
                  depth: StudioDepth.raised,
                  radius: theme.radiusCap,
                  travel: held ? 0.5 : 0,
                  brushed: true,
                  focus: _ring(c, states),
                ),
                child: Center(
                  child: Container(
                    width: 2,
                    height: cap.height - 10,
                    color: enabled ? c.legend : c.disabled,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _RangeSlotPainter extends CustomPainter {
  _RangeSlotPainter({
    required this.start,
    required this.end,
    required this.light,
    required this.lit,
    required this.enabled,
    required this.rtl,
    required this.ratio,
    this.slotRadii,
    this.slotShape,
    this.slotRim = const Color(0x00000000),
    this.relief,
    this.shadows,
  });

  final double start;
  final double end;
  final StudioLight light;
  final Color lit;
  final bool enabled;
  final bool rtl;
  final double ratio;
  // An app's outline for the slot (its corners, else a shape), its rim, relief and shadows; the lit run stands
  // concentric in its corners.
  final BorderRadius? slotRadii;
  final ShapeBorder? slotShape;
  final Color slotRim;
  final double? relief;
  final List<BoxShadow>? shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final c = light.colors;
    final slot = Rect.fromLTWH(
      -StudioFader.slot / 2,
      0,
      size.width + StudioFader.slot,
      size.height,
    );
    paintStudioDecoration(
      canvas,
      slot,
      StudioDecoration(
        fill: c.slot,
        fillLow: Color.lerp(c.slot, c.shadow, 0.3)!,
        depth: StudioDepth.sunk,
        radius: StudioFader.slot / 2,
        borderRadius: slotRadii,
        shape: slotShape,
        edge: slotRim,
        relief: relief,
        shadows: shadows,
      ),
      light,
      ratio: ratio,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    );
    double x(double f) => (rtl ? 1 - f : f) * size.width;
    final a = math.min(x(start), x(end));
    final b = math.max(x(start), x(end));
    if (b - a < 0.5) return;
    final run = Rect.fromLTRB(a, 1, b, size.height - 1);
    // A hair in from the slot's corners, concentric.
    Radius hairIn(Radius r) =>
        Radius.elliptical(math.max(0, r.x - 1), math.max(0, r.y - 1));
    final radii = slotRadii;
    final rr = radii == null
        ? RRect.fromRectAndRadius(
            run,
            const Radius.circular(StudioFader.slot / 2),
          )
        : RRect.fromRectAndCorners(
            run,
            topLeft: hairIn(radii.topLeft),
            topRight: hairIn(radii.topRight),
            bottomLeft: hairIn(radii.bottomLeft),
            bottomRight: hairIn(radii.bottomRight),
          );
    final strength = enabled ? 1.0 : 0.3;
    paintSoftShadow(
      canvas,
      rr,
      color: lit.withValues(alpha: 0.5 * strength),
      sigma: 3,
    );
    canvas.drawRRect(rr, Paint()..color = lit.withValues(alpha: strength));
  }

  @override
  bool shouldRepaint(_RangeSlotPainter old) =>
      old.start != start ||
      old.end != end ||
      old.light != light ||
      old.lit != lit ||
      old.enabled != enabled ||
      old.rtl != rtl ||
      old.ratio != ratio ||
      old.slotRadii != slotRadii ||
      old.slotShape != slotShape ||
      old.slotRim != slotRim ||
      old.relief != relief ||
      !listEquals(old.shadows, shadows);
}

/// A chip that a press selects or deselects, as for a filter. With [onDeleted]
/// it has a button to remove it. Without [onSelected] it only shows its label.
///
/// ```dart
/// StudioChip(label: Text('Interviews'), selected: interviews, onSelected: (on) => setState(() => interviews = on))
/// ```
class StudioChip extends StatelessWidget {
  /// A chip with [label].
  const StudioChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.icon,
    this.enabled = true,
    this.deleteLabel,
    this.focusNode,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Whether it is selected.
  final bool selected;

  /// Called with the new state; null for a chip that can't be selected.
  final ValueChanged<bool>? onSelected;

  /// Called by the button to remove it; null has no such button.
  final VoidCallback? onDeleted;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The name of the button to remove it, for a screen reader, which reads the
  /// label after it; null says "Remove" in the user's language.
  final String? deleteLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StudioComponentThemes.chip].
  ///
  /// Also uses `tapTargetSize` and `motion`.
  final StudioStyle? style;

  /// The height.
  static const double height = 32;

  // The cross's width on the face.
  static const double _cross = 28;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final latching = onSelected != null;
    final rest = RawStyleOf(
      [style, theme.components.chip],
      {if (selected) WidgetState.selected, if (!enabled) WidgetState.disabled},
    );
    // The key grows with its words.
    final words = theme.textTheme.secondary.merge(rest.textStyle);
    final own = math.max(
      height,
      MediaQuery.textScalerOf(context).scale(words.fontSize ?? 14) *
              (words.height ?? 1.2) +
          2 * StudioSpacing.tight,
    );
    final faceHeight = rest.heightOf(own);
    Widget body(Set<WidgetState> states) {
      final layered = RawStyleOf(
        [style, theme.components.chip],
        {...states, if (selected) WidgetState.selected},
      );
      final disabled = states.contains(WidgetState.disabled);
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.disabled
              : selected
              ? c.litLegend
              : c.onKey);
      final face = layered.on(
        c.keyDecoration.copyWith(
          radius: theme.radiusSmall,
          travel: selected || states.contains(WidgetState.pressed) ? 1 : 0,
          fill: disabled
              ? Color.lerp(c.key, c.panelLow, 0.5)
              : states.contains(WidgetState.pressed)
              ? Color.lerp(c.key, c.keyLow, 0.24)
              : null,
          presence: disabled ? studioUnpowered : 1,
          foreground: ink,
          // The keyboard's light spills round the key, selected or not: the
          // lamp means selected, and a half-lit lamp would read as half
          // selected.
          focus: disabled
              ? c.focusRing.withValues(alpha: 0)
              : studioEdgeLight(c, states),
        ),
      );
      // A style's sizes hold the face: its height Studio's reading of them, its width within the rest.
      return ConstrainedBox(
        constraints: layered.box(Size.zero),
        child: SizedBox(
          height: layered.heightOf(own),
          child: AnimatedStudioSurface(
            style: layered,
            states: states,
            decoration: face,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: StudioSpacing.small + StudioSpacing.hair,
                    end: onDeleted == null ? StudioSpacing.medium : 0,
                  ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (latching) ...[
                    StudioControlLamp(
                      on: selected && !disabled,
                      states: states.difference(const {WidgetState.focused}),
                      size: 6,
                    ),
                    const SizedBox(width: StudioSpacing.small),
                  ],
                  if (icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 16,
                        color: ink,
                      ),
                      child: icon!,
                    ),
                    const SizedBox(width: StudioSpacing.tight),
                  ],
                  Flexible(
                    child: RawCapCenter(
                      capHeightFactor: theme.capHeightFactor,
                      child: StudioSlotText(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.secondary
                            .copyWith(
                              color: ink,
                              // One weight latched or not: a latch never
                              // moves what stands beside it.
                              fontWeight: FontWeight.w500,
                            )
                            .merge(layered.textStyle),
                      ),
                    ),
                  ),
                  if (onDeleted != null) const SizedBox(width: _cross),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final Widget chip = latching
        ? RawButton(
            focusNode: focusNode,
            onPressed: enabled ? () => onSelected!(!selected) : null,
            semanticLabel: studioPlainText(label),
            selected: selected,
            semanticSelected: selected,
            excludeSemantics: onDeleted == null,
            builder: (context, states, _) => RawTapTargetPadding(
              minSize: studioMinTapTargetSize(
                context,
                RawStyleOf(
                  [style, theme.components.chip],
                  {...states, if (selected) WidgetState.selected},
                ).tapTargetSize,
              ),
              child: body(states),
            ),
          )
        : Semantics(
            label: studioPlainText(label),
            enabled: enabled,
            child: body({if (!enabled) WidgetState.disabled}),
          );
    if (onDeleted == null) return chip;
    // The chip stands in a row as tall as a finger's floor, and its cross's
    // target is the whole floor-wide square at its end, over the cross and
    // the end of its words.
    final floor = RawTapTargets.of(context).sizeOn();
    final crossInk =
        rest.foregroundColor ??
        (!enabled
            ? c.disabled
            : selected
            ? c.litLegend
            : c.onKey);
    return SizedBox(
      height: math.max(faceHeight, floor.height),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          chip,
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: math.max(_cross, floor.width),
            child: RawButton(
              onPressed: enabled ? onDeleted : null,
              semanticLabel:
                  '${deleteLabel ?? RawWidgetsLocalizations.of(context).tagInputDeleteLabel} ${studioPlainText(label) ?? ''}',
              builder: (context, cross, _) => Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SizedBox(
                  width: _cross,
                  height: faceHeight,
                  child: StudioGlyph(
                    RawGlyph.close,
                    size: StudioIconSizes.small,
                    // The cross warms toward its danger light under a pointer; a press lights it.
                    color: cross.contains(WidgetState.pressed)
                        ? c.dangerLegend
                        : cross.contains(WidgetState.hovered)
                        ? Color.lerp(crossInk, c.dangerLegend, 0.5)
                        : crossInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A rating with stars. A press on a star sets it, and one on the last lit star
/// takes that star away; the arrow keys work too. Without [onChanged] it only
/// shows the rating.
///
/// ```dart
/// StudioRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
class StudioRating extends StatefulWidget {
  /// A rating of [value].
  const StudioRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 5,
    this.semanticLabel,
    this.style,
  });

  /// The number of lit stars, from 0 to [max].
  final int value;

  /// Called with the new rating; null only shows it.
  final ValueChanged<int>? onChanged;

  /// How many stars there are.
  final int max;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.rating].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `alignment`, `textStyle`,
  /// `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  /// Also uses `tapTargetSize`.
  final StudioStyle? style;

  @override
  State<StudioRating> createState() => _StudioRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('max', max));
  }
}

class _StudioRatingState extends State<StudioRating> {
  // Where a pointer went down on a lens, and whether it has since moved
  // into a drag: a press without a drag on the last lens lit takes it back.
  Offset? _down;
  bool _moved = false;

  // The lens a finger holds, pressed in under it (ui_core's rating is
  // pressed only while dragged; a drag presses the lens at the score).
  int? _held;

  void _changed(double score) {
    final change = widget.onChanged;
    final next = score.round().clamp(0, widget.max);
    if (change == null || next == widget.value) return;
    change(next);
  }

  void _hold(int? i) {
    if (_held != i) setState(() => _held = i);
  }

  Widget _takeBack(int i, Widget lens) => Listener(
    onPointerDown: (e) {
      _down = e.position;
      _moved = false;
      _hold(i);
    },
    onPointerMove: (e) {
      final down = _down;
      if (down != null && (e.position - down).distance > kTouchSlop) {
        _moved = true;
        _hold(null);
      }
    },
    onPointerUp: (_) {
      // ui_core's press leaves the score already set alone (it runs after
      // this, on the score before the page's rebuild).
      if (_down != null && !_moved && widget.value == i + 1) _changed(i * 1.0);
      _down = null;
      _hold(null);
    },
    onPointerCancel: (_) {
      _down = null;
      _hold(null);
    },
    child: lens,
  );

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final value = widget.value.clamp(0, widget.max);
    final dead = widget.onChanged == null;
    final frame = RawStyleOf([widget.style, theme.components.rating], const {});
    final side = frame.heightOf(32.0);
    final light = frame.backgroundColor ?? c.indicator;
    Widget lens(int i, Set<WidgetState> states) {
      final on = i < value;
      // One tab stop: the focus ring and a drag's press stand on the lens at
      // the score (the first, at none).
      final here = i == math.max(0, value - 1);
      final pressed =
          _held == i || (here && states.contains(WidgetState.pressed));
      // A rating that takes no score has its lenses dead: the unlit stars
      // in the disabled ink, the lit ones dimmed and without their glow.
      // In dark mode an unlit star is dark glass whose edge catches the light,
      // and stands out from the metal, as an unlit lamp's bezel does.
      final edged = !on && !dead && c.brightness == Brightness.dark;
      final star = on
          ? dead
                ? Color.lerp(light, c.disabled, 0.6)!
                : light
          : dead
          ? c.disabled
          : edged
          ? Color.lerp(c.lampOff, const Color(0xFF000000), 0.35)!
          : c.lampOff;
      return SizedBox.square(
        dimension: side,
        child: AnimatedStudioSurface(
          motion: StudioTheme.of(context).motion.lamp,
          // An app's outline, rim, relief and shadows on each lens.
          decoration: frame.frameOn(
            c.recessDecoration.copyWith(
              radius: side / 2,
              presence: pressed ? 1 : 0,
              focus: here ? _ring(c, states) : _ring(c, const {}),
            ),
          ),
          child: Center(
            child: CustomPaint(
              size: Size.square(side * 0.6),
              painter: _StarPainter(
                star,
                glow: on && !dead,
                edge: edged ? c.lampEdge : null,
              ),
            ),
          ),
        ),
      );
    }

    return RawRating(
      value: value.toDouble(),
      itemCount: widget.max,
      onChanged: dead ? null : _changed,
      // No onChanged: a readout of a score, read as a value, not disabled.
      readOnly: dead,
      semanticLabel: widget.semanticLabel,
      // The lenses light only when given: a hovering pointer previews
      // nothing, as before.
      itemBuilder: (context, item) {
        // The same room for a dead lens as a live one: a rating that stops
        // taking a score keeps its place.
        final cell = RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, frame.tapTargetSize),
          child: Padding(
            padding:
                frame.padding(Directionality.of(context)) ??
                const EdgeInsets.all(StudioSpacing.hair),
            child: lens(item.index, item.states),
          ),
        );
        return dead ? cell : _takeBack(item.index, cell);
      },
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
    );
  }
}

// A file's size: 48.2 MB; in another language in its units, digits and
// decimal sign (48,2 MB, 48,2 Mo).
String _sizeOf(BuildContext context, StudioFile file) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
    ? file.size
    : RawWidgetsLocalizations.of(context).formatFileSize(file.bytes);

/// A file in a [StudioFileDrop].
///
/// ```dart
/// const StudioFile(name: 'take-3.wav', bytes: 48200000, progress: 0.4)
/// ```
@immutable
class StudioFile {
  /// A file called [name] with a size of [bytes].
  const StudioFile({required this.name, required this.bytes, this.progress});

  /// The name.
  final String name;

  /// The size in bytes.
  final int bytes;

  /// How much of it is uploaded, from 0 to 1; null before and after the upload.
  final double? progress;

  /// The size as text in English, as `48.2 MB`. A [StudioFileDrop] writes it in
  /// the user's language.
  String get size {
    if (bytes < 1000) return '$bytes B';
    if (bytes < 1000000) return '${(bytes / 1000).toStringAsFixed(0)} kB';
    if (bytes < 1000000000) return '${(bytes / 1000000).toStringAsFixed(1)} MB';
    return '${(bytes / 1000000000).toStringAsFixed(2)} GB';
  }
}

/// An area for files, with a button to choose them and a row for each one
/// below.
///
/// It doesn't open files itself: do that in [onChoose], as with the package
/// `file_selector`, and give them back in [files]. When your app takes dropped
/// files, set [dragging] while one is over the area.
///
/// ```dart
/// StudioFileDrop(labelText: 'Audio', hintText: 'WAV or MP3, up to 500 MB', files: files, onChoose: pick, onRemove: (f) => setState(() => files.remove(f)))
/// ```
class StudioFileDrop extends StatelessWidget {
  /// An area with [files].
  const StudioFileDrop({
    super.key,
    required this.onChoose,
    this.files = const [],
    this.onRemove,
    this.labelText,
    this.hintText,
    this.errorText,
    this.label,
    this.hint,
    this.error,
    this.chooseLabel,
    this.removeLabel,
    this.multiple = true,
    this.dragging = false,
    this.style,
  });

  /// Whether it takes several files. With only one, the file stands in place of
  /// the area until it is removed.
  final bool multiple;

  /// Called by the button to choose files; null disables it.
  final VoidCallback? onChoose;

  /// The files, in order.
  final List<StudioFile> files;

  /// Called by a file's button to remove it; null has no such button.
  final ValueChanged<StudioFile>? onRemove;

  /// The label above it.
  final String? labelText;

  /// The text in the area, as which files it takes.
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The label of the button to choose files; null uses
  /// [StudioLocalizations.fileDropChooseLabel], "Choose a file".
  final String? chooseLabel;

  /// The name of the button to remove a file, for a screen reader, which reads
  /// the file's name after it; null says "Remove" in the user's language.
  final String? removeLabel;

  /// Whether a dragged file is over the area, whose edge is then lit.
  final bool dragging;

  /// Its style, over [StudioComponentThemes.fileDrop].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `alignment`, `mouseCursor`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final enabled = onChoose != null;
    final frame = RawStyleOf(
      [style, theme.components.fileDrop],
      {
        if (!enabled) WidgetState.disabled,
        if (errorText != null || error != null) WidgetState.error,
      },
    );
    final direction = Directionality.of(context);
    final outer = studioOuterCorners(theme, frame, theme.radiusBank, direction);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudioFieldFrame(
          labelText: labelText,
          errorText: errorText,
          label: label,
          error: error,
          enabled: enabled,
          // The drop is a pane of glass with a cut edge: what lands on it is
          // read there. Taking one file, the file stands in its place.
          child: multiple || files.isEmpty
              // A style's sizes hold the pane; its line, relief and shadows
              // are the pane's.
              ? ConstrainedBox(
                  constraints: frame.box(Size.zero),
                  child: StudioSurface(
                    decoration: c.displayDecoration.copyWith(
                      radius: theme.radiusBank,
                      fill: frame.backgroundColor,
                      borderRadius: outer,
                      edge: frame.edgeLight,
                      relief: frame.depth,
                      shadows: frame.shadows,
                    ),
                    child: CustomPaint(
                      painter: _DashedEdge(
                        errorText != null || error != null
                            ? c.danger
                            : dragging && enabled
                            ? c.litLegend
                            : c.groove,
                        c.edgeLight,
                        theme.radiusBank,
                        outer == null
                            ? null
                            : studioKeyCorners(
                                outer,
                                theme.radiusBank,
                                inset: StudioSpacing.small,
                                starts: true,
                                ends: true,
                              ),
                        direction,
                      ),
                      child: Padding(
                        padding:
                            frame.padding(direction) ??
                            const EdgeInsets.all(StudioSpacing.large),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StudioGlyph(
                              RawGlyph.upload,
                              size: frame.iconSize ?? StudioIconSizes.large,
                              color: enabled ? c.onDisplayMuted : c.disabled,
                            ),
                            if (studioTextOr(hint, hintText)
                                case final hint?) ...[
                              const SizedBox(height: StudioSpacing.small),
                              StudioSlotText(
                                hint,
                                textAlign: TextAlign.center,
                                style: frame.text(
                                  theme.textTheme.secondary.copyWith(
                                    color: enabled
                                        ? c.onDisplayMuted
                                        : c.disabled,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: StudioSpacing.medium),
                            StudioButton(
                              Text(
                                chooseLabel ??
                                    StudioLocalizations.of(context)
                                        .fileDropChooseLabel,
                              ),
                              icon: const Icon(LucideIcons.folderOpen),
                              onPressed: onChoose,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        for (final f in files) ...[
          const SizedBox(height: StudioSpacing.small),
          _FileRow(
            file: f,
            removeLabel:
                '${removeLabel ?? RawWidgetsLocalizations.of(context).tagInputDeleteLabel} ${f.name}',
            onRemove: onRemove == null ? null : () => onRemove!(f),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('files', files.length))
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one file'))
      ..add(
        FlagProperty('enabled', value: onChoose != null, ifFalse: 'disabled'),
      );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.removeLabel,
    required this.onRemove,
  });

  final StudioFile file;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final progress = file.progress;
    return StudioSurface(
      decoration: c.displayDecoration.copyWith(radius: theme.radiusKey),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: StudioSpacing.medium,
          end: StudioSpacing.small,
          top: StudioSpacing.small,
          bottom: StudioSpacing.small,
        ),
        child: Row(
          children: [
            Icon(
              _fileGlyph(file.name),
              size: StudioIconSizes.regular,
              color: c.onDisplayMuted,
            ),
            const SizedBox(width: StudioSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(color: c.onDisplay),
                  ),
                  Text(
                    progress == null
                        ? _sizeOf(context, file)
                        : '${_sizeOf(context, file)} · '
                              '${words.formatPercent(progress)}',
                    style: theme.textTheme.caption.copyWith(
                      color: c.onDisplayMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: StudioSpacing.tight),
                    Semantics(
                      value: words.formatPercent(progress),
                      child: _Bar(progress: progress),
                    ),
                  ],
                ],
              ),
            ),
            if (onRemove != null)
              StudioIconButton(
                icon: const StudioGlyph(RawGlyph.close),
                tooltip: removeLabel,
                onPressed: onRemove,
                style: StudioStyle(
                  backgroundColor: WidgetStatePropertyAll(c.display),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A fine lit bar in a slot: how far a file has gone up.
class _Bar extends StatelessWidget {
  const _Bar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return SizedBox(
      height: 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.slot,
          borderRadius: BorderRadius.circular(2),
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: progress.clamp(0, 1),
          child: DecoratedBox(
            decoration: RawBoxDecoration(
              color: c.indicator,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: c.indicator.withValues(alpha: 0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedEdge extends CustomPainter {
  _DashedEdge(
    this.groove,
    this.light,
    this.radius, [
    this.radii,
    this.direction = TextDirection.ltr,
  ]);

  final Color groove;
  final Color light;
  // The frame's corners, the theme's bank.
  final double radius;
  // The edge's own corners, concentric with an app's corners on the frame.
  final BorderRadiusGeometry? radii;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(StudioSpacing.small);
    final edge = radii;
    final path = Path()
      ..addRRect(
        edge == null
            ? RRect.fromRectAndRadius(
                rect,
                Radius.circular(radius - StudioSpacing.small),
              )
            : studioCornerRect(rect, edge, direction),
      );
    final dashed = Path();
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        dashed.addPath(metric.extractPath(d, d + 5), Offset.zero);
      }
    }
    canvas
      ..drawPath(
        dashed.shift(const Offset(0, 1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = light,
      )
      ..drawPath(
        dashed,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = groove,
      );
  }

  @override
  bool shouldRepaint(_DashedEdge old) =>
      old.groove != groove ||
      old.light != light ||
      old.radius != radius ||
      old.radii != radii ||
      old.direction != direction;
}

// A five-pointed lens, lit or dark; lit, it gives off its light.
class _StarPainter extends CustomPainter {
  _StarPainter(this.color, {required this.glow, this.edge});

  final Color color;
  final bool glow;

  /// The colour of the edge; null draws none.
  final Color? edge;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final centre = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = centre + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    canvas.drawPath(path, Paint()..color = color);
    final edge = this.edge;
    if (edge != null) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = edge,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.glow != glow || old.edge != edge;
}

// A file's glyph by its kind, read from its name's extension.
IconData _fileGlyph(String name) {
  final dot = name.lastIndexOf('.');
  final kind = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return switch (kind) {
    'mp3' ||
    'wav' ||
    'aac' ||
    'm4a' ||
    'flac' ||
    'ogg' ||
    'aif' ||
    'aiff' => LucideIcons.fileAudio,
    'jpg' ||
    'jpeg' ||
    'png' ||
    'gif' ||
    'webp' ||
    'heic' ||
    'svg' => LucideIcons.fileImage,
    'mp4' || 'mov' || 'webm' || 'mkv' => LucideIcons.fileVideo,
    'txt' || 'md' || 'pdf' || 'doc' || 'docx' || 'rtf' => LucideIcons.fileText,
    _ => LucideIcons.file,
  };
}
