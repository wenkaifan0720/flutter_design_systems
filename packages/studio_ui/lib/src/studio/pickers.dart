/// Studio's pickers, each read off glass or set with metal: [StudioCalendar]
/// (a month on a glass panel, the chosen day lit in a slot),
/// [StudioDatePicker] and [StudioDateRangePicker] (a window that opens one),
/// [StudioWheelPicker] and [StudioTimePicker] (thumbwheel drums behind a
/// readout window), [StudioColorPicker], [StudioRangeFader] (a fader with two
/// caps), [StudioChip], [StudioRating] (a row of lamps) and [StudioFileDrop]
/// (a tray to drop files on).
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
import 'parts/control_light.dart';
import 'parts/field_frame.dart';

import 'button.dart';
import 'controls.dart';
import 'parts/focus_light.dart';
import 'select.dart';
import 'surface.dart';
import 'theme.dart';
import 'words.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

Color _ring(StudioColors c, Set<WidgetState> states) =>
    studioEdgeLight(c, states);

List<Shadow>? _glow(Color light, bool on) =>
    on ? [Shadow(color: light.withValues(alpha: 0.5), blurRadius: 6)] : null;

/// A span of days, [start] to [end], both in it.
///
/// ```dart
/// StudioDateRange(start: DateTime(2026, 11, 14), end: DateTime(2026, 11, 16))
/// ```
@immutable
class StudioDateRange {
  /// The days from [start] to [end].
  const StudioDateRange({required this.start, required this.end});

  /// Its first day.
  final DateTime start;

  /// Its last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is StudioDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'StudioDateRange($start – $end)';
}

/// A time of day, on a 24-hour clock.
///
/// ```dart
/// const StudioTime(hour: 19, minute: 30)
/// ```
@immutable
class StudioTime {
  /// [hour]:[minute].
  const StudioTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// 0 to 23.
  final int hour;

  /// 0 to 59.
  final int minute;

  /// As a readout shows it: `19:30`.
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

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A month on a glass panel: the month's name and two small keys to turn
/// it over the weekdays' print, the days' figures under them. The chosen
/// day sits in a slot pressed into the glass with its figure lit; today
/// has a small lamp under its figure. [StudioCalendar.range] takes a first
/// and a last day, the days between lit dimmer on one band.
///
/// Built on ui_core's RawCalendarDatePicker: the arrows walk the days, Page Up and
/// Page Down the months, Enter takes a day. A null callback disables it.
///
/// Reads [style]'s `fill` (the glass), then [StudioComponentThemes.calendar].
///
/// ```dart
/// StudioCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
class StudioCalendar extends StatefulWidget {
  /// A calendar that takes one day.
  const StudioCalendar({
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
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar that takes a span of days, over [months] months side by
  /// side.
  const StudioCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day taken; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen span.
  final StudioDateRange? selectedRange;

  /// Called with a span once its last day is taken; null disables it.
  final ValueChanged<StudioDateRange>? onRangeChanged;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Whether a day may be taken.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.calendar].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
        (old.onDateChanged == null) != (widget.onDateChanged == null) ||
        (old.onRangeChanged == null) != (widget.onRangeChanged == null);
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
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.components.calendar];
    final frame = RawStyleOf(layers, const {});
    final dayHeight = _dayHeight(context);
    final night = c.brightness == Brightness.dark;
    Widget turn(RawGlyph icon, String label, VoidCallback? onPressed) =>
        ExcludeSemantics(
          excluding: false,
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
        autofocus: widget.autofocus,
        onChanged: _changed,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: StudioSpacing.small),
          child: Row(
            children: [
              turn(
                RawGlyph.chevronStart,
                words.previousMonthTooltip,
                header.previous,
              ),
              Expanded(
                child: Center(
                  // At large text in a narrow month the year goes under
                  // the month's name rather than off the head.
                  child: Text(
                    header.label,
                    textAlign: TextAlign.center,
                    style: t.label.copyWith(
                      color: c.onDisplay,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              turn(RawGlyph.chevronEnd, words.nextMonthTooltip, header.next),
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
        dayBuilder: (context, day, states) {
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final end =
              day.selected ||
              day.isRangeStart ||
              day.isRangeEnd ||
              day.isPreviewEnd;
          final middle = !end && (day.inRange || day.inPreview);
          final layered = RawStyleOf(layers, {
            ...states,
            if (end) WidgetState.selected,
          });
          // A chosen day is lit in its slot: by day the slot glows in the
          // indicator's light under a dark figure, by night its figure glows
          // in the dark glass.
          final lit = end && day.enabled;
          final litFill = Color.lerp(
            c.display,
            c.indicator,
            night ? 0.08 : 0.42,
          )!;
          final litFillLow = Color.lerp(
            c.displayLow,
            c.indicator,
            night ? 0.04 : 0.3,
          )!;
          final Color figures;
          if (!day.enabled) {
            figures = end ? c.onDisplayMuted : c.disabled;
          } else if (end) {
            figures = night ? c.indicator : c.onIndicator;
          } else if (middle) {
            figures = night
                ? Color.lerp(c.onDisplay, c.indicator, 0.6)!
                : c.onDisplay;
          } else {
            figures = day.inMonth
                ? layered.foregroundColor ?? c.onDisplay
                : c.onDisplayMuted;
          }
          final band = ColoredBox(
            color: Color.lerp(c.displayLow, c.shadow, 0.05)!,
          );
          // The span's band runs from one end's slot to the other's: whole
          // under a day inside it, half under an end, toward the span.
          final Widget? span = !widget._range || !(day.inRange || day.inPreview)
              ? null
              : middle
              ? band
              : day.isRangeStart && (day.isRangeEnd || day.isPreviewEnd)
              ? null
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: day.isRangeStart
                      ? [const Spacer(), Expanded(child: band)]
                      : [Expanded(child: band), const Spacer()],
                );
          return SizedBox(
            height: dayHeight,
            child: Stack(
              children: [
                if (span != null)
                  Positioned.fill(top: 3, bottom: 3, child: span),
                // A day's slot keeps a key's proportions however wide the
                // month is spread.
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, room) => Center(
                      child: SizedBox(
                        width: math.min(room.maxWidth, dayHeight + 12),
                        height: room.maxHeight,
                        child: Padding(
                          padding: const EdgeInsets.all(StudioSpacing.hair),
                          child: StudioFocusLight(
                            edge: c.focusRing.withValues(alpha: 0),
                            radius: theme.radiusSmall,
                            child: AnimatedStudioSurface(
                              style: layered,
                              states: states,
                              motion: StudioTheme.of(context).motion.lamp,
                              decoration: StudioDecoration(
                                fill: lit
                                    ? litFill
                                    : Color.lerp(c.displayLow, c.shadow, 0.06)!,
                                fillLow: lit
                                    ? litFillLow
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
                              child: Column(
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
                                            .text(
                                              t.readout.copyWith(
                                                fontSize: 15,
                                                height: 20 / 15,
                                              ),
                                            )
                                            .copyWith(
                                              color: figures,
                                              fontWeight: end || day.isToday
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              shadows: _glow(
                                                figures,
                                                lit && night,
                                              ),
                                            ),
                                      ),
                                    ),
                                  ),
                                  // Today's lamp, lit on a chosen day too,
                                  // as a latched key keeps its lamp lit.
                                  SizedBox(
                                    height: 4,
                                    child: day.isToday
                                        ? const StudioLamp(on: true, size: 4)
                                        : null,
                                  ),
                                ],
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
          );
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

// The least width a month needs: seven 40 px days inside the bezel.
const double _calendarFloor =
    7 * 40 + 2 * (StudioSpacing.small + StudioMetrics.recessInset);

// The widest a month spreads: seven days at a key's widest slot inside the
// bezel (about 390 px, more as the text grows), so the week still scans.
double _calendarCap(BuildContext context) =>
    7 * (_dayHeight(context) + 12) +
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
Widget _panel(BuildContext context, RawPopoverInfo info, Widget child) =>
    FadeTransition(
      opacity: info.animation,
      child: SizedBox(
        width: math.min(
          info.maxSize.width,
          info.anchorRect.width.clamp(_calendarFloor, _calendarCap(context)),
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
              padding: const EdgeInsetsDirectional.only(
                start: StudioSpacing.small,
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
            padding: const EdgeInsets.symmetric(horizontal: 3),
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

/// A day and a time typed in one glass window, a calendar key at its end:
/// the date's figures, then the time's; the figure the keys are on glows
/// as a readout's digit. The key opens the calendar and the time under it;
/// OK sets both at once, Cancel or Escape leaves the value as it was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the calendar offers before one is
/// set (null makes it typed). A null [onChanged] disables it.
///
/// ```dart
/// StudioDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class StudioDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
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

  /// The moment; null while a part is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The time the calendar offers while [value] is null; null leaves it to
  /// be typed.
  final RawTimeOfDay? initialTime;

  /// The label stamped over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: all between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
        trailing: StudioIconButton(
          icon: const StudioGlyph(RawGlyph.calendar),
          tooltip: words.datePickerHelpText,
          selected: anchor?.isOpen,
          onPressed: anchor?.toggle,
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

/// A date field: a glass window showing the chosen day (or [hintText]) with a
/// calendar glyph at its end; a press opens a [StudioCalendar] under it,
/// and taking a day closes it. While a day is chosen, a Clear key under the
/// calendar empties the field: [onChanged] is called with null. A day the
/// form must have sets [clearable] false.
///
/// A null [onChanged] disables it.
///
/// ```dart
/// StudioDatePicker(labelText: 'Release date', value: day, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => day = d))
/// ```
class StudioDatePicker extends StatelessWidget {
  /// A date field at [value].
  const StudioDatePicker({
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
    this.hint,
    this.helper,
    this.error,
    this.currentDate,
    this.clearable = true,
    this.style,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the day taken, or null when the field is cleared; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// Whether a Clear key under the calendar empties a field that holds a
  /// day; false for a day the form must have.
  final bool clearable;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// What it says while empty; when null, the localized
  /// [StudioLocalizations.datePickerHintText] ("Choose a day").
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// The calendar's style.
  ///
  /// `iconSize` doesn't apply: the style is the calendar's, whose days are figures; the field's glyph is the text field's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final hint =
        this.hint ??
        Text(hintText ?? StudioLocalizations.of(context).datePickerHintText);
    final enabled = onChanged != null;
    final text = value == null ? null : words.formatMediumDate(value!);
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
                    currentDate: currentDate,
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
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(
        FlagProperty('clearable', value: clearable, ifFalse: 'not clearable'),
      );
  }
}

/// A span field: a glass window showing the first and last days (or
/// [hintText]); a press opens a range [StudioCalendar] under it, which closes
/// once the last day is taken. While a span is chosen, a Clear key under the
/// calendar empties the field: [onChanged] is called with null. A span the
/// form must have sets [clearable] false.
///
/// A null [onChanged] disables it.
///
/// ```dart
/// StudioDateRangePicker(labelText: 'Recording days', value: span, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (r) => setState(() => span = r))
/// ```
class StudioDateRangePicker extends StatelessWidget {
  /// A span field at [value].
  const StudioDateRangePicker({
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
    this.hint,
    this.helper,
    this.error,
    this.currentDate,
    this.clearable = true,
    this.style,
  });

  /// The chosen span.
  final StudioDateRange? value;

  /// Called with the span taken, or null when the field is cleared; null
  /// disables it.
  final ValueChanged<StudioDateRange?>? onChanged;

  /// Whether a Clear key under the calendar empties a field that holds a
  /// span; false for a span the form must have.
  final bool clearable;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// What it says while empty; when null, the localized
  /// [StudioLocalizations.dateRangePickerHintText] ("Choose the days").
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// The calendar's style.
  ///
  /// `iconSize` doesn't apply: the style is the calendar's, whose days are figures; the field's glyph is the text field's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final hint =
        this.hint ??
        Text(
          hintText ?? StudioLocalizations.of(context).dateRangePickerHintText,
        );
    final enabled = onChanged != null;
    final text = value == null
        ? null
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
                    currentDate: currentDate,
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
        DiagnosticsProperty<StudioDateRange>(
          'value',
          value,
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
          // By day the rows round the chosen one read on the lit glass; by
          // night they fade into the dark glass and still read.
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
                shaderCallback: (bounds) => const LinearGradient(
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
  child: ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.small),
      child: child,
    ),
  ),
);

/// A thumbwheel: a drum of [items] turning behind a dark readout window,
/// the one in the window lit in the indicator. Drag or flick it; it
/// settles on a row. The arrows step it while it has the keyboard; a screen
/// reader steps it as a value.
///
/// A null [onChanged] disables it.
///
/// ```dart
/// StudioWheelPicker<int>(items: const [1, 2, 3, 4], value: takes, labelOf: (n) => '$n', semanticLabel: 'Takes', onChanged: (n) => setState(() => takes = n))
/// ```
class StudioWheelPicker<T> extends StatelessWidget {
  /// A wheel at [value].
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

  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// What it offers, in order.
  final List<T> items;

  /// The one in the window.
  final T value;

  /// Called as it settles; null disables it.
  final ValueChanged<T>? onChanged;

  /// Each item's text.
  final String Function(T item) labelOf;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its width.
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

/// A time: two thumbwheels, the hours and the minutes, in one dark housing
/// with a lit colon between them, on a 24-hour clock. [minuteInterval]
/// steps the minutes. The hours stand on the left in either direction, as a
/// clock reads, and the arrows and Tab follow them.
///
/// A null [onChanged] disables it.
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
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The time.
  final StudioTime value;

  /// Called as either wheel settles; null disables it.
  final ValueChanged<StudioTime>? onChanged;

  /// The minutes' step.
  final int minuteInterval;

  /// What a screen reader calls it; each drum adds its own word, "Hour" or
  /// "Minute" in the reader's language.
  final String? semanticLabel;

  /// What is wrong, under the picker beside a lit lamp, as under a text
  /// field; the window's rim lights in the danger colour and the picker is
  /// heard as invalid. Empty marks it invalid with the lamp alone.
  final String? errorText;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it
  /// marks the picker invalid.
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final picker = studioPartStyled(
      context,
      style: style,
      component: StudioTheme.of(context).components.timePicker,
      child: _build(context),
    );
    if (errorText == null && error == null) return picker;
    return StudioFieldFrame(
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

/// A colour: a glass window of its brightness and saturation for the hue,
/// a slot of hues under it (and of opacity, with [showAlpha]), and a lens
/// of the colour beside its code in a readout. Each thumb is a small metal
/// ring. The arrows move the thumbs.
///
/// Built on ui_core's RawColorPicker.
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
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The colour.
  final Color value;

  /// Called as it changes.
  final ValueChanged<Color> onChanged;

  /// Whether it has an opacity slot.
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
        decoration: BoxDecoration(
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
        child: ClipRRect(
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
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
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
      Paint()..shader = LinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel ||
      old.color != color ||
      old.check != check ||
      old.checkLow != checkLow;
}

/// The two ends of a [StudioRangeFader].
///
/// ```dart
/// const StudioRangeValues(10, 40)
/// ```
@immutable
class StudioRangeValues {
  /// [start] to [end].
  const StudioRangeValues(this.start, this.end);

  /// The lower end.
  final double start;

  /// The upper end.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is StudioRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'StudioRangeValues($start, $end)';
}

/// A fader with two caps on one slot, the slot lit between them: a span
/// (a clip's in and out, a range of lengths). Drag either cap; the arrows
/// step the one with the keyboard. [startLabel] and [endLabel] name the
/// caps to a screen reader.
///
/// Built on ui_core's RawRangeSlider. A null [onChanged] disables it.
///
/// ```dart
/// StudioRangeFader(values: const StudioRangeValues(10, 40), max: 60, startLabel: 'Shortest', endLabel: 'Longest', onChanged: (v) => setState(() => lengths = v))
/// ```
class StudioRangeFader extends StatelessWidget {
  /// A range fader at [values].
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

  /// The span.
  final StudioRangeValues values;

  /// Called as a cap moves; null disables it.
  final ValueChanged<StudioRangeValues>? onChanged;

  /// Its least value.
  final double min;

  /// Its greatest value.
  final double max;

  /// How many steps it moves in.
  final int? divisions;

  /// The lower cap's name.
  final String? startLabel;

  /// The upper cap's name.
  final String? endLabel;

  /// How a screen reader says a value.
  final String Function(double value)? semanticFormatter;

  /// Its style, over [StudioComponentThemes.fader].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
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
    canvas
      ..drawRRect(
        rr,
        Paint()
          ..color = lit.withValues(alpha: 0.5 * strength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRRect(rr, Paint()..color = lit.withValues(alpha: strength));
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

/// A chip: a small latching key with its lamp. Pressed in, it stays down
/// with its lamp lit (a filter that is on); pressed again, it comes up.
/// Given [onDeleted], it carries a cross at its end that removes it (a
/// value you chose).
///
/// A null [onSelected] makes it a plain plate, not a key; with
/// [enabled] false it dims.
///
/// Reads [style]'s `fill`, `foreground`, `minimumSize` (its height) and
/// `textStyle` in its states, selected among them, then
/// [StudioComponentThemes.chip].
///
/// ```dart
/// StudioChip(label: Text('Interviews'), selected: interviews, onSelected: (on) => setState(() => interviews = on))
/// ```
class StudioChip extends StatelessWidget {
  /// A chip reading [label].
  const StudioChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.icon,
    this.enabled = true,
    this.deleteLabel,
    this.style,
  });

  /// Its legend.
  final Widget label;

  /// Whether it is latched in.
  final bool selected;

  /// Called with its next state; null for a chip that does not latch.
  final ValueChanged<bool>? onSelected;

  /// Removes it; null for no cross.
  final VoidCallback? onDeleted;

  /// A glyph before the legend.
  final Widget? icon;

  /// Whether it can be pressed.
  final bool enabled;

  /// The cross's name, before the chip's text ("Remove Interviews"); when
  /// null, the localized [RawWidgetsLocalizations.tagInputDeleteLabel]
  /// ("Remove").
  final String? deleteLabel;

  /// Its style, over [StudioComponentThemes.chip].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  /// Its height.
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A score out of [max]: a row of star lenses, the ones up to [value]
/// lit in the indicator, the rest dark glass. Each lens is a key that
/// sets the score; the arrows step it. A null [onChanged] makes it a
/// readout only.
///
/// Reads [style]'s `fill` (a lit lens) and `minimumSize` (a lens's side),
/// then [StudioComponentThemes.rating].
///
/// ```dart
/// StudioRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
class StudioRating extends StatefulWidget {
  /// A rating at [value].
  const StudioRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 5,
    this.semanticLabel,
    this.style,
  });

  /// The score, 0 to [max].
  final int value;

  /// Called with the score a lens sets; null makes it read only.
  final ValueChanged<int>? onChanged;

  /// The most it can be.
  final int max;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.rating].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows`
  /// and `tapTargetSize`.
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
      // By night an unlit star is dark glass whose edge catches the light,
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

/// A file a [StudioFileDrop] holds.
///
/// ```dart
/// const StudioFile(name: 'take-3.wav', bytes: 48200000, progress: 0.4)
/// ```
@immutable
class StudioFile {
  /// A file called [name], [bytes] long.
  const StudioFile({required this.name, required this.bytes, this.progress});

  /// Its name.
  final String name;

  /// Its size.
  final int bytes;

  /// How much of it has gone up, 0 to 1; null once it is up (or before it
  /// starts).
  final double? progress;

  /// Its size as a person reads it in English: `48.2 MB`. A [StudioFileDrop]
  /// writes it in the app's language.
  String get size {
    if (bytes < 1000) return '$bytes B';
    if (bytes < 1000000) return '${(bytes / 1000).toStringAsFixed(0)} kB';
    if (bytes < 1000000000) return '${(bytes / 1000000).toStringAsFixed(1)} MB';
    return '${(bytes / 1000000000).toStringAsFixed(2)} GB';
  }
}

/// A tray to put files in: a recess in the metal with an engraved dashed
/// edge, what it takes printed in it and a key that opens the chooser.
/// The files below it each show a row with its size, a fine meter while it
/// goes up, and a key that takes it out.
///
/// Studio does not read the platform's files: [onChoose] does (with
/// `file_selector` or the like) and hands them back in [files]. A null
/// [onChoose] disables it. An app that takes drops sets [dragging] while a
/// file is over the tray, and its engraved edge lights in the indicator.
///
/// Reads [style]'s `fill` (the tray), then [StudioComponentThemes.fileDrop].
///
/// ```dart
/// StudioFileDrop(labelText: 'Audio', hintText: 'WAV or MP3, up to 500 MB', files: files, onChoose: pick, onRemove: (f) => setState(() => files.remove(f)))
/// ```
class StudioFileDrop extends StatelessWidget {
  /// A tray holding [files].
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

  /// Whether it takes more than one file. Taking one (a cover, an avatar),
  /// the file in it stands in the tray's place until it is taken out.
  final bool multiple;

  /// Opens the chooser; null disables it.
  final VoidCallback? onChoose;

  /// The files in it.
  final List<StudioFile> files;

  /// Takes one out; null keeps them.
  final ValueChanged<StudioFile>? onRemove;

  /// The label above it.
  final String? labelText;

  /// What it takes, printed in the tray.
  final String? hintText;

  /// What is wrong (it would not go up), under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// The chooser key's legend; when null, the localized
  /// [StudioLocalizations.fileDropChooseLabel] ("Choose a file").
  final String? chooseLabel;

  /// A remove key's name, before the file's name ("Remove take-3.wav");
  /// when null, the localized [RawWidgetsLocalizations.tagInputDeleteLabel]
  /// ("Remove").
  final String? removeLabel;

  /// Whether a dragged file is over the tray: its engraved dashed edge
  /// lights in the indicator, as a lit legend does, until the file leaves or
  /// is let go. A tray that is off, or wrong, keeps its edge.
  final bool dragging;

  /// Its style, over [StudioComponentThemes.fileDrop].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
                      value: '${(progress * 100).round()}%',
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
            decoration: BoxDecoration(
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

  /// The outline drawn round the glass, if any.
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
