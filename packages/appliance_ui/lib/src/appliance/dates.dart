/// Appliance's dates and times: [ApplianceCalendar] (a month of days on the
/// panel, the chosen ones lit keys), [ApplianceDatePicker] and
/// [ApplianceDateRangePicker] (a key that opens one on a plate) and
/// [ApplianceTimePicker] (hours and minutes in a display window, each with
/// its up and down keys).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'finish.dart';
import 'localizations.dart';
import 'material.dart';
import 'overlays.dart' show ApplianceSheet, showApplianceSheet;
import 'select.dart';
import 'shared/control_light.dart';
import 'shared/field_frame.dart';
import 'shared/glyphs.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'text_field.dart' show ApplianceFieldLabel;
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show RawCalendarController, RawCalendarMode, RawDateRange;

// Keep ui_core’s compact month and day, and the year in the same position
// and with the same punctuation as the reader’s named date.
String _dateLabel(RawWidgetsLocalizations words, DateTime date) {
  final monthDay = words.formatShortMonthDay(date);
  final full = words.formatFullDate(date);
  final separatedYear = '${words.listSeparator}${words.formatYear(date)}';
  if (words.dateFieldPattern.startsWith('M') || full.endsWith(separatedYear)) {
    return '$monthDay$separatedYear';
  }

  final monthYear = words.formatMonthYear(date);
  for (final month in [words.formatMonth(date), words.formatShortMonth(date)]) {
    if (month.isNotEmpty && monthYear.contains(month)) {
      return monthYear.replaceFirst(month, monthDay);
    }
  }
  // A host can supply its own date wording with a different month form.
  return full;
}

/// Appliance's days in words, in the date picker's own shape, so a page
/// writes a day as its fields do: one date format across the app.
abstract final class ApplianceFormat {
  /// A day with its month and year as [ApplianceDatePicker] writes it, in
  /// the reader's language: "Nov 23, 2026" in American English,
  /// "23 Nov 2026" in British.
  ///
  /// ```dart
  /// Text(ApplianceFormat.date(context, DateTime(2026, 11, 23)))
  /// ```
  static String date(BuildContext context, DateTime day) =>
      _dateLabel(RawWidgetsLocalizations.of(context), day);
}

/// A day cell's height at 1x text.
const double _dayHeight = 44;

/// A day cell's height: 44, or the base when an app sets one above it, or
/// taller as the text grows so its key holds a two-figure day whole.
double _dayHeightOf(BuildContext context) {
  final theme = ApplianceTheme.of(context);
  final painter = TextPainter(
    text: TextSpan(text: '28', style: theme.textTheme.body),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = math.max(
    math.max(_dayHeight, RawTapTargets.of(context).sizeOn().height),
    painter.height + 2 * ApplianceSpacing.tight + 2 * ApplianceSpacing.hair,
  );
  painter.dispose();
  return height;
}

/// A chevron, pointing to the start side when [back].
class _Chevron extends StatelessWidget {
  const _Chevron({required this.color, this.back = false});

  final Color color;
  final bool back;

  @override
  Widget build(BuildContext context) {
    return applianceGlyph(
      context,
      back ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
      size: 16,
      color: color,
    );
  }
}

/// A small key with a glyph: a calendar's month keys, a time's up and down.
class _SmallKey extends StatelessWidget {
  const _SmallKey({
    required this.semanticLabel,
    required this.onPressed,
    required this.glyph,
    this.size = 32,
    this.style,
  });

  final String semanticLabel;
  final VoidCallback? onPressed;
  final Widget Function(Color ink) glyph;
  final double size;

  // The part's style: its `tapTargetSize` raises the key's target.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        final face = applianceKeyDecoration(
          c,
          down: states.contains(WidgetState.pressed),
          disabled: onPressed == null,
          focused: states.contains(WidgetState.focused),
          radius: ApplianceTheme.of(context).radiusSmallKey,
        );
        return applianceTapTarget(
          context,
          RawStyleOf([style, ApplianceTheme.of(context).calendarStyle], states),
          child: SizedBox.square(
            dimension: size,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Center(child: glyph(face.foreground)),
            ),
          ),
        );
      },
    );
  }
}

/// A month's header: its name, and keys to the month before and after.
Widget _header(
  BuildContext context,
  RawCalendarHeaderDetails header, {
  ApplianceStyle? style,
}) {
  final theme = ApplianceTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: ApplianceSpacing.small),
    child: Row(
      children: [
        _SmallKey(
          style: style,
          semanticLabel: words.previousMonthTooltip,
          onPressed: header.previous,
          glyph: (ink) => _Chevron(color: ink, back: true),
        ),
        Expanded(
          child: Text(
            header.label,
            textAlign: TextAlign.center,
            style: theme.textTheme.label.copyWith(color: theme.colors.text),
          ),
        ),
        _SmallKey(
          style: style,
          semanticLabel: words.nextMonthTooltip,
          onPressed: header.next,
          glyph: (ink) => _Chevron(color: ink),
        ),
      ],
    ),
  );
}

/// A weekday's heading, in the legend's small capitals.
Widget _weekday(BuildContext context, int weekday, String label) {
  final theme = ApplianceTheme.of(context);
  final style = theme.textTheme.legend.copyWith(color: theme.colors.textMuted);
  final painter = TextPainter(
    text: TextSpan(text: label, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = math.max(28.0, painter.height + 2 * ApplianceSpacing.hair);
  painter.dispose();
  // Grown with the text, an initial wider than its column is scaled down to
  // fit it rather than run into its neighbour.
  return SizedBox(
    height: height,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        // Visible: the legend's tracking runs past its last letter, where
        // nothing is drawn to cut.
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: style,
        ),
      ),
    ),
  );
}

/// A day, painted for its [states]: chosen days (a range's ends) are highlighted
/// signal keys, the days between them a trough the keys stand in, today
/// marked by a small lit lamp. Hovering changes nothing; a press sinks a
/// key into the panel.
Widget _day(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states, [
  ApplianceStyle? style,
]) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf(
    [style, theme.calendarStyle],
    {...states, if (!day.enabled) WidgetState.disabled},
  );
  final pressed = states.contains(WidgetState.pressed);
  final focused = states.contains(WidgetState.focused);
  final previewEnd = day.inPreview && day.isPreviewEnd;
  final end = day.selected || day.isRangeStart || day.isRangeEnd || previewEnd;
  final band = day.inMonth && (day.inRange || day.inPreview);
  final radius = theme.radiusSmallKey;
  final ApplianceSurfaceDecoration face;
  if (!day.enabled) {
    face = ApplianceSurfaceDecoration(
      top: c.keyTop.withValues(alpha: 0),
      bottom: c.keyBottom.withValues(alpha: 0),
      lift: 0,
      radius: BorderRadius.circular(radius),
      foreground: c.textDisabled,
      focus: c.focus.withValues(alpha: 0),
    );
  } else if (end) {
    face = applianceKeyDecoration(
      c,
      filled: true,
      down: pressed,
      focused: focused,
      radius: radius,
    );
  } else if (pressed) {
    face = applianceKeyDecoration(
      c,
      down: true,
      focused: focused,
      radius: radius,
    );
  } else {
    face = ApplianceSurfaceDecoration(
      top: c.keyTop.withValues(alpha: 0),
      bottom: c.keyBottom.withValues(alpha: 0),
      lift: 0,
      radius: BorderRadius.circular(radius),
      foreground: day.inMonth ? c.text : c.textQuiet,
      focus: focused ? c.focus : c.focus.withValues(alpha: 0),
    );
  }
  final startCap = day.isRangeStart;
  final endCap = day.isRangeEnd || previewEnd;
  final height = _dayHeightOf(context);
  return MouseRegion(
    cursor: day.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
    child: SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (band)
            Positioned.fill(
              top: ApplianceSpacing.tight,
              bottom: ApplianceSpacing.tight,
              child: Container(
                decoration: BoxDecoration(
                  color: day.inRange
                      ? c.trough
                      : c.trough.withValues(alpha: 0.6),
                  borderRadius: BorderRadiusDirectional.horizontal(
                    start: startCap ? Radius.circular(radius) : Radius.zero,
                    end: endCap ? Radius.circular(radius) : Radius.zero,
                  ).resolve(Directionality.of(context)),
                ),
              ),
            ),
          // The key is square while its column allows, and keeps its height
          // in a narrower column, its figures scaled down to fit its width.
          _DayKey(
            side: height - 2 * ApplianceSpacing.tight,
            child: AnimatedApplianceSurface(
              decoration: layered.on(face, colors: c),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.hair,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: Text(
                          day.label,
                          maxLines: 1,
                          softWrap: false,
                          style: layered.text(
                            theme.textTheme.body.copyWith(
                              color: face.foreground,
                              fontWeight: day.isToday || end
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (day.isToday && day.inMonth)
                    Positioned(
                      bottom: 3,
                      child: ApplianceLamp(
                        lit: true,
                        size: 4,
                        color: end ? c.onSignal : c.signal,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// A day's key: square while its column allows; in a narrower column it
// keeps its height and takes the column's width.
class _DayKey extends StatelessWidget {
  const _DayKey({required this.side, required this.child});

  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SizedBox(
      width: math.min(side, box.maxWidth),
      height: side,
      child: child,
    ),
  );
}

/// A calendar: a month of days on the panel, with keys to turn it. The day
/// chosen (a range's ends) is a highlighted signal key, the days between them a
/// trough; today carries a small lit lamp. The arrows walk the days, Page
/// Up and Down the months; Enter or Space chooses. Its days grow with the
/// text up to twice their size, as Material's calendar's do, their keys
/// with them.
///
/// [controller] holds the month, the selection and its mode (one day, a
/// range, several days). With none, the calendar holds its own: one day
/// chosen, from 1900 through 2100, opening on today's month; [onChanged]
/// says which.
///
/// ```dart
/// ApplianceCalendar(onChanged: (day) {})
/// ```
class ApplianceCalendar extends StatefulWidget {
  /// A calendar over [controller].
  const ApplianceCalendar({
    super.key,
    this.controller,
    this.onChanged,
    this.months = 1,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The month shown and the selection; yours to dispose. Null: the
  /// calendar makes its own (one day, 1900 through 2100) and disposes it.
  final RawCalendarController? controller;

  /// Called with the day chosen, after [controller] took it.
  final ValueChanged<DateTime>? onChanged;

  /// How many months show side by side.
  final int months;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the days take the focus when shown.
  final bool autofocus;

  /// Its style, over [ApplianceThemeData.calendarStyle]: fill, foreground, textStyle (each day).
  ///
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize` don't apply: the
  /// month's grid takes the width it is given, each day a finger's reach.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceCalendar> createState() => _ApplianceCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('months', months, defaultValue: 1));
  }
}

class _ApplianceCalendarState extends State<ApplianceCalendar> {
  // The calendar's own controller, while none is handed in.
  RawCalendarController? _own;

  RawCalendarController _make() => RawCalendarController(
    firstDate: DateTime(1900),
    lastDate: DateTime(2100, 12, 31),
  );

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = _make();
  }

  @override
  void didUpdateWidget(ApplianceCalendar old) {
    super.didUpdateWidget(old);
    if (widget.controller == null && _own == null) {
      _own = _make();
    } else if (widget.controller != null && _own != null) {
      _own!.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // The days grow with the text up to 2x, as Material's calendar's do, and
  // their keys with them.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 2,
    child: Builder(builder: _month),
  );

  Widget _month(BuildContext context) {
    final style = widget.style;
    return RawCalendarDatePicker(
      controller: widget.controller ?? _own!,
      onChanged: widget.onChanged,
      months: widget.months,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      minDayWidth: _dayHeight,
      headerBuilder: (context, header) =>
          _header(context, header, style: style),
      weekdayBuilder: _weekday,
      dayBuilder: (context, day, states) => _day(context, day, states, style),
      monthsBuilder: (context, grids) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, grid) in grids.indexed) ...[
            if (i > 0) const SizedBox(width: ApplianceSpacing.large),
            Expanded(child: grid),
          ],
        ],
      ),
    );
  }
}

/// A key that opens a plate under it, as a select's does: the date
/// pickers' anchor.
class _PickerKey extends StatefulWidget {
  const _PickerKey({
    required this.text,
    required this.empty,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.semanticValue,
    required this.plate,
    required this.style,
    this.labelText,
    this.label,
    this.textWidget,
    this.focusNode,
    this.well = false,
  });

  /// The text over the key, drawn with it: a plate that opens above stands
  /// over them rather than on them.
  final String? labelText;

  /// [labelText] as a widget, drawn over it.
  final Widget? label;

  /// What the key shows in place of [text] (an empty picker's hint widget).
  final Widget? textWidget;

  final String text;
  final bool empty;
  final bool enabled;
  final bool error;
  final String? semanticLabel;
  final String? semanticValue;
  final Widget Function(BuildContext context, VoidCallback close) plate;
  final ApplianceStyle? style;
  final FocusNode? focusNode;

  /// Whether it is drawn as a text field's well, sunk in the panel, rather
  /// than a raised key.
  final bool well;

  @override
  State<_PickerKey> createState() => _PickerKeyState();
}

/// How wide a month stands in a phone's sheet at most: about Material's
/// phone date picker, so a wide sheet's days don't grow past a key.
const double _sheetMonthWidth = 400;

class _PickerKeyState extends State<_PickerKey> {
  bool _sheetOpen = false;

  // Below 600 wide the calendar rises in a sheet, as Material's pickers
  // open full width on a phone: a plate narrower than the field would
  // stand over the labels round it.
  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showApplianceSheet<void>(
      context: context,
      semanticLabel: widget.semanticLabel ?? widget.labelText,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return ApplianceSheet(
          // As Material titles its date picker: Select date, in the app's
          // language.
          title: Text(RawWidgetsLocalizations.of(context).datePickerHelpText),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: widget.plate(context, close),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final empty = widget.empty;
    final enabled = widget.enabled;
    final error = widget.error;
    final semanticLabel = widget.semanticLabel;
    final semanticValue = widget.semanticValue;
    final plate = widget.plate;
    final style = widget.style;
    final labelText = widget.labelText;
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    Widget face({VoidCallback? onPressed, bool? expanded}) {
      final open = expanded ?? false;
      return RawButton(
        onPressed: onPressed,
        focusNode: widget.focusNode,
        expanded: expanded,
        // In error, the key says it is invalid.
        isError: error,
        // The field names the key; the label names the plate it opens.
        semanticValue: semanticValue,
        excludeSemantics: true,
        builder: (context, states, _) {
          final layered = RawStyleOf(
            [style, widget.well ? theme.textFieldStyle : theme.selectStyle],
            {...states, if (error) WidgetState.error},
          );
          final down = states.contains(WidgetState.pressed) || open;
          final ApplianceSurfaceDecoration base;
          if (widget.well) {
            // A text field's well: its backlight lights while the keys are
            // on it or its calendar is open, as a field's does while typed
            // in.
            base = ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell)
                .copyWith(
                  lift: enabled ? -1 : -0.5,
                  focus: c.signal.withValues(
                    alpha: open ? 1 : applianceControlLight(states),
                  ),
                );
          } else {
            base = !enabled
                ? ApplianceSurfaceDecoration.key(
                    c,
                    radius: theme.radiusKey,
                  ).asDisabled(c)
                : down
                ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
                : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
          }
          final f = layered.on(
            widget.well
                ? base.copyWith(foreground: enabled ? c.text : c.textDisabled)
                : base.copyWith(
                    foreground: enabled ? c.text : c.textDisabled,
                    focus: states.contains(WidgetState.focused) && !open
                        ? c.focus
                        : c.focus.withValues(alpha: 0),
                  ),
            colors: c,
          );
          // The key's height, or taller as the text grows: the date wraps
          // before it is cut.
          final key = applianceTapTarget(
            context,
            layered,
            child: ConstrainedBox(
              constraints: layered.boxOf(
                BoxConstraints(
                  minHeight: applianceGrownHeight(context, theme.controlHeight),
                ),
              ),
              child: AnimatedApplianceSurface(
                decoration: f,
                child: Padding(
                  // A well's words start where a text field's do.
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.only(
                        start: widget.well
                            ? ApplianceSpacing.medium
                            : ApplianceSpacing.regular,
                        end: ApplianceSpacing.medium,
                        top: ApplianceSpacing.tight,
                        bottom: ApplianceSpacing.tight,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: RawCapCenter(
                          capHeightFactor: theme.capHeightFactor,
                          child: applianceSlot(
                            widget.textWidget ?? Text(text),
                            layered.text(
                              theme.textTheme.body.copyWith(
                                color: !enabled
                                    ? c.textDisabled
                                    : empty
                                    ? c.textMuted
                                    : f.foreground,
                              ),
                            ),
                            (words, style) => Text(words, style: style),
                          ),
                        ),
                      ),
                      const SizedBox(width: ApplianceSpacing.small),
                      CustomPaint(
                        size: const Size(16, 16),
                        painter: _CalendarGlyph(
                          enabled ? c.textMuted : c.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          final label =
              widget.label ?? (labelText == null ? null : Text(labelText));
          if (label == null) return key;
          // The label is the key's: a press on it opens the plate, as a press
          // on a field's label focuses the field, so the node a screen
          // reader outlines (the label and the key) is what a tap reaches.
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: ApplianceFieldLabel(label, enabled: enabled),
              ),
              key,
            ],
          );
        },
      );
    }

    // The label and the key are what the plate opens from: above, it stands
    // clear of the label; below, it hangs from the key, over the help.
    if (!enabled) return face();
    if (MediaQuery.sizeOf(context).width < 600) {
      return face(onPressed: _openSheet, expanded: _sheetOpen);
    }
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .stiffness,
      ),
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: ApplianceSpacing.tight + 2,
        margin: ApplianceSpacing.small,
        preferredExtent: 380,
        matchAnchorWidth: false,
        maxWidth: 340,
        fit: RawPopoverFit.whole,
      ),
      // The label and the key are what the plate opens from: above, it
      // stands clear of the label; below, it hangs from the key, over the help.
      anchorBuilder: (context, anchor) =>
          face(onPressed: anchor.toggle, expanded: anchor.isOpen),
      overlayBuilder: (context, info) => ApplianceMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ApplianceMenuPlate(
          maxHeight: info.maxSize.height,
          child: Padding(
            padding: const EdgeInsets.all(ApplianceSpacing.medium),
            child: plate(context, info.close),
          ),
        ),
      ),
    );
  }
}

/// A small calendar sheet, the date pickers' glyph.
class _CalendarGlyph extends CustomPainter {
  _CalendarGlyph(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(
          s * 0.12,
          s * 0.2,
          s * 0.88,
          s * 0.88,
          Radius.circular(s * 0.12),
        ),
        line,
      )
      ..drawLine(Offset(s * 0.12, s * 0.4), Offset(s * 0.88, s * 0.4), line)
      ..drawLine(Offset(s * 0.34, s * 0.1), Offset(s * 0.34, s * 0.28), line)
      ..drawLine(Offset(s * 0.66, s * 0.1), Offset(s * 0.66, s * 0.28), line);
  }

  @override
  bool shouldRepaint(_CalendarGlyph old) => old.color != color;
}

/// The plate's calendar, with a controller of its own while it is open.
class _CalendarPlate extends StatefulWidget {
  const _CalendarPlate({required this.make, required this.onChanged});

  final RawCalendarController Function() make;
  final void Function(RawCalendarController controller) onChanged;

  @override
  State<_CalendarPlate> createState() => _CalendarPlateState();
}

class _CalendarPlateState extends State<_CalendarPlate> {
  late final RawCalendarController _controller = widget.make();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // A plate's month stands seven 40 px days wide; a phone's sheet gives it
  // the sheet's width.
  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width < 600 ? null : 7 * 40,
    child: ApplianceCalendar(
      controller: _controller,
      autofocus: true,
      onChanged: (_) => widget.onChanged(_controller),
    ),
  );
}

/// A date picker: a key reading the date, which opens a calendar on a
/// plate under it. Choosing a day closes it.
///
/// ```dart
/// ApplianceDatePicker(labelText: 'Delivery day', value: DateTime(2026, 11, 20), firstDate: DateTime(2026, 11, 16), lastDate: DateTime(2027), onChanged: (day) {})
/// ```
class ApplianceDatePicker extends StatelessWidget {
  /// A picker of a day between [firstDate] and [lastDate].
  const ApplianceDatePicker({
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
    this.semanticLabel,
    this.selectable,
    this.currentDate,
    this.focusNode,
    this.style,
  });

  /// The day chosen.
  final DateTime? value;

  /// Called with the day chosen; null disables the picker.
  final ValueChanged<DateTime>? onChanged;

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// The text over the key.
  final String? labelText;

  /// What the key says before a day is chosen; null reads the reader's
  /// words for it ("Select date").
  final String? hintText;

  /// Help under the key.
  final String? helperText;

  /// What is wrong, under the key.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The hint as a widget, drawn over [hintText] while the field is empty: a
  /// [Text] in the hint's print, any other widget as given.
  final Widget? hint;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// The picker's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// Whether a day can be chosen; null: every day between the two.
  final bool Function(DateTime day)? selectable;

  /// Today, for the calendar's mark; the clock's otherwise.
  final DateTime? currentDate;

  /// The key's focus, for a caller that moves focus to it: a
  /// `RawFormField` round it, which a failed submit focuses; null keeps one
  /// of its own.
  final FocusNode? focusNode;

  /// The key's style, over [ApplianceThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => _dateFrame(
    context,
    well: false,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    hint: hint,
    helper: helper,
    error: error,
    semanticLabel: semanticLabel,
    selectable: selectable,
    currentDate: currentDate,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// A day in a form's field: the label over a well sunk as a text field's,
/// the day in it as the reader's medium date ("Nov 20, 2026"), or the hint
/// in the muted print while there is none, and the calendar glyph at its
/// end. A press opens the month on a plate under it (in a sheet on a
/// phone), as [ApplianceDatePicker]'s key does; choosing a day closes it.
/// Among text fields it stands as one of them, where the date picker's key
/// stands among keys.
///
/// A screen reader hears a button named by the label, the day its value.
///
/// ```dart
/// ApplianceDateField(labelText: 'Due date', value: DateTime(2026, 11, 20), firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (day) {})
/// ```
class ApplianceDateField extends StatelessWidget {
  /// A field for a day between [firstDate] and [lastDate].
  const ApplianceDateField({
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
    this.semanticLabel,
    this.selectable,
    this.currentDate,
    this.focusNode,
    this.style,
  });

  /// The day chosen.
  final DateTime? value;

  /// Called with the day chosen; null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// The label over the well.
  final String? labelText;

  /// What the well says before a day is chosen; null reads the reader's
  /// words for it ("Select date").
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The hint as a widget, drawn over [hintText] while the field is empty: a
  /// [Text] in the hint's print, any other widget as given.
  final Widget? hint;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// The field's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// Whether a day can be chosen; null: every day between the two.
  final bool Function(DateTime day)? selectable;

  /// Today, for the calendar's mark; the clock's otherwise.
  final DateTime? currentDate;

  /// The field's focus, for a caller that moves focus to it: a
  /// `RawFormField` round it, which a failed submit focuses; null keeps one
  /// of its own.
  final FocusNode? focusNode;

  /// The well's style, over [ApplianceThemeData.textFieldStyle], as a text
  /// field's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => _dateFrame(
    context,
    well: true,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    hint: hint,
    helper: helper,
    error: error,
    semanticLabel: semanticLabel,
    selectable: selectable,
    currentDate: currentDate,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null));
  }
}

// The field round a date picker's key or a date field's well ([well]), and
// the month a press opens: on a plate under it, or in a sheet on a phone.
Widget _dateFrame(
  BuildContext context, {
  required bool well,
  required DateTime? value,
  required ValueChanged<DateTime>? onChanged,
  required DateTime firstDate,
  required DateTime lastDate,
  required String? labelText,
  required String? hintText,
  required String? helperText,
  required String? errorText,
  required Widget? label,
  required Widget? hint,
  required Widget? helper,
  required Widget? error,
  required String? semanticLabel,
  required bool Function(DateTime day)? selectable,
  required DateTime? currentDate,
  required FocusNode? focusNode,
  required ApplianceStyle? style,
}) {
  final enabled = onChanged != null;
  final words = RawWidgetsLocalizations.of(context);
  final named = semanticLabel ?? labelText ?? applianceTextOf(label);
  return applianceFieldFrame(
    // The key draws the label: the plate opens from both.
    semanticLabel: named,
    helperText: helperText,
    errorText: errorText,
    helper: helper,
    error: error,
    enabled: enabled,
    control: _PickerKey(
      well: well,
      labelText: labelText,
      label: label,
      textWidget: value == null ? hint : null,
      text: value == null
          ? hintText ?? words.datePickerHelpText
          : _dateLabel(words, value),
      empty: value == null,
      enabled: enabled,
      error:
          errorText != null ||
          error != null ||
          RawInputDecorator.isErrorOf(context),
      semanticLabel: named,
      semanticValue: value == null ? null : words.formatFullDate(value),
      style: style,
      focusNode: focusNode,
      plate: (context, close) => _CalendarPlate(
        make: () => RawCalendarController(
          firstDate: firstDate,
          lastDate: lastDate,
          selectedDate: value,
          selectable: selectable,
          currentDate: currentDate,
        ),
        onChanged: (controller) {
          final day = controller.selectedDate;
          if (day == null) return;
          close();
          onChanged?.call(day);
        },
      ),
    ),
  );
}

/// A date range picker: a key reading the two days, which opens a calendar
/// on a plate. The first press chooses the start, the next the end (the
/// days between shown in the trough as the pointer moves); the plate closes
/// when both are chosen.
///
/// ```dart
/// ApplianceDateRangePicker(labelText: 'Away', value: RawDateRange(DateTime(2026, 12, 20), DateTime(2026, 12, 28)), firstDate: DateTime(2026, 11, 16), lastDate: DateTime(2027), onChanged: (range) {})
/// ```
class ApplianceDateRangePicker extends StatelessWidget {
  /// A picker of two days between [firstDate] and [lastDate].
  const ApplianceDateRangePicker({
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
    this.semanticLabel,
    this.currentDate,
    this.style,
  });

  /// The days chosen.
  final RawDateRange? value;

  /// Called with both days once the end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// The text over the key.
  final String? labelText;

  /// What the key says before the days are chosen; null reads the reader's
  /// words for it ("Select date").
  final String? hintText;

  /// Help under the key.
  final String? helperText;

  /// What is wrong, under the key.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The hint as a widget, drawn over [hintText] while the field is empty: a
  /// [Text] in the hint's print, any other widget as given.
  final Widget? hint;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// The picker's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// Today, for the calendar's mark; the clock's otherwise.
  final DateTime? currentDate;

  /// The key's style, over [ApplianceThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final range = value;
    final end = range?.end;
    final words = RawWidgetsLocalizations.of(context);
    String rangeText(RawDateRange dates) {
      final last = dates.end;
      final start = last == null || dates.start.year == last.year
          ? words.formatShortMonthDay(dates.start)
          : _dateLabel(words, dates.start);
      return last == null ? start : '$start – ${_dateLabel(words, last)}';
    }

    return applianceFieldFrame(
      // The key draws the label: the plate opens from both.
      semanticLabel: semanticLabel ?? labelText ?? applianceTextOf(label),
      helperText: helperText,
      errorText: errorText,
      helper: helper,
      error: error,
      enabled: enabled,
      control: _PickerKey(
        labelText: labelText,
        label: label,
        textWidget: range == null ? hint : null,
        text: range == null
            ? hintText ?? words.datePickerHelpText
            : rangeText(range),
        empty: range == null,
        enabled: enabled,
        error:
            errorText != null ||
            error != null ||
            RawInputDecorator.isErrorOf(context),
        semanticLabel: semanticLabel ?? labelText ?? applianceTextOf(label),
        semanticValue: range == null
            ? null
            : end == null
            ? words.formatFullDate(range.start)
            : words.chartRangeLabel(
                words.formatFullDate(range.start),
                words.formatFullDate(end),
              ),
        style: style,
        plate: (context, close) => _CalendarPlate(
          make: () => RawCalendarController(
            firstDate: firstDate,
            lastDate: lastDate,
            mode: RawCalendarMode.range,
            selectedRange: range,
            currentDate: currentDate,
          ),
          onChanged: (controller) {
            final chosen = controller.selectedRange;
            if (chosen == null || !chosen.isComplete) return;
            close();
            onChanged?.call(chosen);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      );
  }
}

/// One of a time's figures in the window, with its up and down keys:
/// arrows change it (wrapping round), and so do the keys. The keys are the
/// pointer's: the figure holds the keyboard and says what they do, so Tab
/// passes them as a screen reader does.
class _TimeDigits extends StatelessWidget {
  const _TimeDigits({
    required this.value,
    required this.max,
    required this.step,
    required this.shown,
    required this.semanticLabel,
    required this.onChanged,
    required this.fill,
    this.invalid = false,
  });

  final int value;
  final int max;
  final int step;
  final String shown;
  final String semanticLabel;
  final ValueChanged<int>? onChanged;

  // The window's glass, which a focused figure's cell is backlit on.
  final Color fill;

  // Whether the picker is in error: the figure says it is invalid.
  final bool invalid;

  int _wrap(int v) {
    final n = max + 1;
    return ((v % n) + n) % n;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final change = onChanged;
    final figure = theme.textTheme.display.copyWith(
      color: enabled ? c.onDisplay : c.onDisplay.withValues(alpha: 0.4),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The cell holds two figures whole as the text grows, so the keys over
    // and under it stay clear of them.
    final painter = TextPainter(
      text: TextSpan(text: '00', style: figure),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final cell = Size(
      math.max(48, painter.width + 2 * ApplianceSpacing.tight),
      math.max(44, painter.height + 2 * ApplianceSpacing.hair),
    );
    painter.dispose();
    Widget arrow({required bool up}) => _SmallKey(
      semanticLabel: ApplianceLocalizations.of(context)
          .stepLabel(semanticLabel, up: up),
      onPressed: change == null
          ? null
          : () => change(_wrap(value + (up ? step : -step))),
      size: 28,
      glyph: (ink) => applianceGlyph(
        context,
        up ? RawGlyph.collapse : RawGlyph.expand,
        size: 14,
        color: ink,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: ExcludeFocus(child: arrow(up: true))),
        const SizedBox(height: ApplianceSpacing.tight),
        RawValueHandle(
          value: value.toDouble(),
          min: 0,
          max: max.toDouble(),
          step: step.toDouble(),
          pageStep: (step * 2).toDouble(),
          axis: Axis.vertical,
          semanticLabel: semanticLabel,
          semanticFormatterCallback: (_) => shown,
          onChanged: change == null
              ? null
              : (v) => change(_wrap((v / step).round() * step)),
          onKeyEvent: change == null
              ? null
              : (node, event) {
                  if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
                    return KeyEventResult.ignored;
                  }
                  final key = event.logicalKey;
                  if (key == LogicalKeyboardKey.arrowUp && value + step > max) {
                    change(_wrap(value + step));
                    return KeyEventResult.handled;
                  }
                  if (key == LogicalKeyboardKey.arrowDown && value - step < 0) {
                    change(_wrap(value - step));
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
          // A focused figure's cell is backlit, as a key's rim is.
          builder: (context, states) => Semantics(
            validationResult: invalid
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: SizedBox.fromSize(
              size: cell,
              child: AnimatedApplianceSurface(
                decoration: ApplianceSurfaceDecoration(
                  top: fill,
                  bottom: fill,
                  radius: BorderRadius.circular(ApplianceSpacing.tight),
                  focus: states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                ),
                child: Center(
                  child: Text(
                    shown,
                    maxLines: 1,
                    softWrap: false,
                    style: figure,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ApplianceSpacing.tight),
        ExcludeSemantics(child: ExcludeFocus(child: arrow(up: false))),
      ],
    );
  }
}

/// A time picker: hours and minutes lit in a display window, each with an
/// up key over it and a down key under it. The arrows change the figure
/// focused, wrapping round; Page Up and Down change it faster. With
/// [twentyFourHour] false a latching key beside the window chooses the
/// afternoon. Its figures grow with the text up to twice their size, as
/// Material's time picker's do, the window with them.
///
/// ```dart
/// ApplianceTimePicker(value: const RawTimeOfDay(hour: 18, minute: 30), onChanged: (time) {})
/// ```
class ApplianceTimePicker extends StatelessWidget {
  /// A picker of [value].
  const ApplianceTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteStep = 5,
    this.twentyFourHour,
    this.semanticLabel,
    this.style,
    this.errorText,
  }) : assert(minuteStep > 0 && minuteStep <= 30);

  /// The time shown.
  final RawTimeOfDay value;

  /// Called with the new time; null shows it only.
  final ValueChanged<RawTimeOfDay>? onChanged;

  /// How far a minute's key or arrow moves it.
  final int minuteStep;

  /// Whether the hours run 0 to 23; otherwise 1 to 12 with a key for the
  /// afternoon. Null follows the device's 24-hour setting
  /// (`MediaQuery.alwaysUse24HourFormatOf`), else the reader's language's
  /// clock: 12 hours in American English, 24 in German.
  final bool? twentyFourHour;

  /// The picker's name for a screen reader; null leaves it to the field
  /// round it ([ApplianceField]'s label). Its figures are named "Hour" and
  /// "Minute" in the reader's language either way.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.displayStyle]: fill (the window), foreground, textStyle (the figures).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// What is wrong with the time, under the picker beside a red lamp, as a
  /// text field shows it; each figure says it is invalid. Null, the picker is not in error.
  final String? errorText;

  // The figures grow with the text up to 2x, as Material's time picker's
  // do, their cells with them, so they show whole and the keys stay clear.
  @override
  Widget build(BuildContext context) => applianceFieldFrame(
    errorText: errorText,
    enabled: onChanged != null,
    stretch: false,
    control: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: Builder(builder: _picker),
    ),
  );

  Widget _picker(BuildContext context) {
    final look = RawStyleOf(
      [style, ApplianceTheme.of(context).displayStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    // Its own error, or that of a field round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    final hour12 = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final pm = value.hour >= 12;
    // Each figure named in the reader's words ("Hour", "Minute") and set in
    // the reader's digits (Arabic-Indic in Arabic): the figures are text in
    // the window, as Material's time picker sets its hours.
    final words = RawWidgetsLocalizations.of(context);
    // Null follows the device's setting, then the language's clock.
    final twentyFourHour =
        this.twentyFourHour ??
        (MediaQuery.alwaysUse24HourFormatOf(context) ||
            !RegExp('[hK]').hasMatch(words.timeFieldPattern()));
    String two(int n) => n < 10
        ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
        : words.formatDecimal(n);
    final window = look.constrain(
      ApplianceSurface(
        decoration: applianceWindowDecoration(
          theme,
          look.on(
            ApplianceSurfaceDecoration.well(
              c,
              fill: look.backgroundColor ?? c.display,
              radius: theme.radiusWell,
            ),
            colors: c,
          ),
        ),
        child: applianceWindowFigures(
          theme,
          Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: ApplianceSpacing.small,
                  vertical: ApplianceMetrics.windowInset,
                ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TimeDigits(
                  value: value.hour,
                  max: 23,
                  step: 1,
                  shown: twentyFourHour
                      ? two(value.hour)
                      : words.formatDecimal(hour12),
                  semanticLabel: words.timePickerHourLabel,
                  fill: look.backgroundColor ?? c.display,
                  invalid: wrong,
                  onChanged: change == null
                      ? null
                      : (h) => change(value.replacing(hour: h)),
                ),
                ExcludeSemantics(
                  child: Text(
                    ':',
                    style: look
                        .text(theme.textTheme.display)
                        .copyWith(color: look.foregroundColor ?? c.onDisplay),
                  ),
                ),
                _TimeDigits(
                  value: value.minute,
                  max: 59,
                  step: minuteStep,
                  shown: two(value.minute),
                  semanticLabel: words.timePickerMinuteLabel,
                  fill: look.backgroundColor ?? c.display,
                  invalid: wrong,
                  onChanged: change == null
                      ? null
                      : (m) => change(value.replacing(minute: m)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            window,
            if (!twentyFourHour) ...[
              const SizedBox(width: ApplianceSpacing.medium),
              _Meridiem(
                look: look,
                pm: pm,
                onChanged: change == null
                    ? null
                    : (afternoon) => change(
                        value.replacing(
                          hour: value.hour % 12 + (afternoon ? 12 : 0),
                        ),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeOfDay>('value', value))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5));
  }
}

/// Two latching keys, morning and afternoon: one choice of two, each read as
/// a radio of the pair, checked when chosen.
class _Meridiem extends StatelessWidget {
  const _Meridiem({
    required this.look,
    required this.pm,
    required this.onChanged,
  });

  // The time picker's style: the keys' size, target and words.
  final RawStyleOf look;

  final bool pm;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    Widget key(String label, bool afternoon) {
      final on = pm == afternoon;
      final change = onChanged;
      return RawButton(
        onPressed: change == null ? null : () => change(afternoon),
        selected: on,
        // One choice of two: a radio in a group, checked when chosen, as a
        // toggle group's one choice reads.
        checked: on,
        role: RawButtonRole.radio,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final face = applianceKeyDecoration(
            c,
            down: on || states.contains(WidgetState.pressed),
            disabled: change == null,
            focused: states.contains(WidgetState.focused),
            radius: theme.radiusSmallKey,
          );
          return applianceTapTarget(
            context,
            look,
            child: SizedBox.fromSize(
              size: look.sizeOf(const Size(56, 36)),
              child: AnimatedApplianceSurface(
                decoration: face,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Out of use, the chosen key keeps its lamp lit in the
                    // disabled print, as a radio's does.
                    ApplianceLamp(
                      lit: on,
                      size: ApplianceTheme.of(context).lamp.size - 2,
                      color: change == null ? c.textDisabled : null,
                    ),
                    const SizedBox(width: ApplianceSpacing.tight + 2),
                    Text(
                      label,
                      style: look.text(
                        theme.textTheme.legend.copyWith(color: face.foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    // The halves of the day as the reader writes them.
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        key(words.anteMeridiemAbbreviation, false),
        const SizedBox(height: ApplianceSpacing.small),
        key(words.postMeridiemAbbreviation, true),
      ],
    );
  }
}
