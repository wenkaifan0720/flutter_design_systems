/// Keycap's dates and times: [KeycapCalendar] (a month printed on the
/// case, the chosen day a small accent key), [KeycapDatePicker] and
/// [KeycapDateRangePicker] (a key that lays a month over the keyboard) and
/// [KeycapTimePicker] (a key that lays hours and minutes over it, turning
/// in a well).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'choices.dart';
import 'parts/small_key.dart';
import 'overlays.dart' show KeycapSheet, showKeycapSheet;
import 'select.dart';
import 'sliders.dart';
import 'fields.dart' show KeycapField;
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show RawCalendarController, RawCalendarMode, RawDateRange;
export 'package:ui_core/ui_core.dart' show RawTimeOfDay;

/// A date as a picker key shows it: the short month and day with the year,
/// in the locale's order.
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
  return full;
}

// Whether the reader's language is English, where Keycap keeps its own
// words; another language takes ui_core's or Material's.
bool _english(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

/// Keycap's formats: a day as its date key shows it.
abstract final class KeycapFormat {
  /// [date] with its year, as a [KeycapDatePicker]'s key shows it: the
  /// short month and the day, then the year, in the locale's order
  /// ('Jan 4, 2026'; '4 Jan 2026' where the day comes first).
  ///
  /// ```dart
  /// Text('Started ${KeycapFormat.date(context, book.started)}')
  /// ```
  static String date(BuildContext context, DateTime date) =>
      _dateLabel(RawWidgetsLocalizations.of(context), date);
}

/// A day's least width and height: the minimum touch target, on every input (as
/// Material's day grid keeps its cells on a desk), so a month keeps one shape.
double _dayExtent(BuildContext context) =>
    RawTapTargets.of(context).touch.height;

/// A day's cell height: the minimum touch target (so a bordered grid closes up), or
/// taller as the text grows.
double _dayHeightOf(BuildContext context) {
  final theme = KeycapTheme.of(context);
  final painter = TextPainter(
    text: TextSpan(text: '28', style: theme.textTheme.body),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final floor = math.max(
    _dayExtent(context),
    RawTapTargets.of(context).sizeOn().height,
  );
  final height = math.max(floor, painter.height + 2 * KeycapSpacing.tight);
  painter.dispose();
  return height;
}

/// A month's header: its name, and small keys to the month before and
/// after.
Widget _header(BuildContext context, RawCalendarHeaderDetails header) {
  final theme = KeycapTheme.of(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: KeycapSpacing.small),
    child: Row(
      children: [
        KeycapSmallKey(
          icon: keycapGlyph(context, RawGlyph.chevronStart),
          semanticLabel: RawWidgetsLocalizations.of(context)
              .previousMonthTooltip,
          onPressed: header.previous,
          side: 36,
        ),
        Expanded(
          child: Text(
            header.label,
            textAlign: TextAlign.center,
            style: theme.textTheme.label.copyWith(color: theme.colors.text),
          ),
        ),
        KeycapSmallKey(
          icon: keycapGlyph(context, RawGlyph.chevronEnd),
          semanticLabel: RawWidgetsLocalizations.of(context).nextMonthTooltip,
          onPressed: header.next,
          side: 36,
        ),
      ],
    ),
  );
}

/// A weekday's heading, in the legend's small capitals.
Widget _weekday(BuildContext context, int weekday, String label) {
  final theme = KeycapTheme.of(context);
  final style = theme.textTheme.legend.copyWith(color: theme.colors.textMuted);
  return SizedBox(
    height: 28,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, softWrap: false, style: style),
      ),
    ),
  );
}

/// A day: printed on the case; the chosen day (a range's ends) a small
/// accent key, the days between them a well the keys stand in; today
/// underlined in the accent's colour. A pointer over a day changes nothing; a
/// press sinks a small well under its figure, which dims.
Widget _day(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states, [
  KeycapStyle? style,
]) {
  final theme = KeycapTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.calendarStyle], states);
  final pressed = states.contains(WidgetState.pressed);
  final focused = states.contains(WidgetState.focused);
  final previewEnd = day.inPreview && day.isPreviewEnd;
  final end = day.selected || day.isRangeStart || day.isRangeEnd || previewEnd;
  final band = day.inMonth && (day.inRange || day.inPreview);
  final own = _dayHeightOf(context);
  // A day's mark at the style's size; the row grows to hold a larger one.
  final cap = keycapControlSize(layered, Size.square(own - 2));
  final height = math.max(own, cap.height + 2);
  final side = cap.height;
  // The style's outline (its edge, depth and shadows on a chosen day's
  // key), the range band's ends rounded to match it.
  final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
  final direction = Directionality.of(context);
  final radius = outline == null
      ? theme.radius(RawCorner.extraSmall)
      : keycapRadii(outline, direction).topLeft.x;
  final ink = !day.enabled
      ? c.textDisabled
      // A neighbouring month's day takes a tap: its figure stands in a quiet
      // tone of its own ([KeycapColors.textOutsideMonth]).
      : !day.inMonth
      ? c.textOutsideMonth
      : pressed
      ? c.textMuted
      : layered.foregroundColor ?? c.text;
  // At a large text size the figures shrink to keep 6 px inside their cell:
  // where a month is narrow a day's touch target overhangs its seventh, and
  // the figures still keep apart, so a row's days never run together.
  Widget figure(Color color) => Padding(
    padding:
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 6),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: RawCapCenter(
        child: Text(
          // The reader's digits: Arabic-Indic in Arabic, as the month is named.
          day.label,
          maxLines: 1,
          softWrap: false,
          style: theme.textTheme.body
              .merge(layered.textStyle)
              .copyWith(
                color: color,
                fontWeight: day.isToday || end
                    ? FontWeight.w600
                    : layered.textStyle?.fontWeight ?? FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ),
    ),
  );
  final Widget mark;
  if (end && day.enabled) {
    var face = keycapKeyDecoration(
      theme,
      previewEnd && !day.selected ? KeycapKind.alpha : KeycapKind.accent,
      states,
      radius: radius,
    );
    final keyOutline = keycapWellStyle(layered);
    if (keyOutline != null) {
      face = RawStyleOf([
        keyOutline,
      ], states).on(face, theme.shapeScheme.corners, RawCorner.extraSmall);
    }
    if (layered.depth case final deep?) face = face.copyWith(depth: deep);
    if (layered.shadows case final cast?) face = face.copyWith(shadows: cast);
    mark = SizedBox(
      width: cap.width,
      height: side,
      child: AnimatedKeycapCap(
        motion: layered.motion,
        decoration: face,
        walls: theme.profile.walls(side),
        seated: false,
        child: Center(child: figure(face.legend)),
      ),
    );
  } else {
    // Held, the day is a small well pressed into the case, as a row's
    // background darkens under the finger. By night a well is lighter than
    // the case (the plastic's wall shade): a darker one vanished into it.
    final down = c.brightness == Brightness.dark ? c.alpha.wall : c.wellPressed;
    final floor = pressed && day.enabled ? down : down.withValues(alpha: 0);
    mark = SizedBox(
      width: cap.width,
      height: side,
      child: DecoratedBox(
        // The keyboard's focus: the floor lit under the day.
        decoration: KeycapLitFloor(
          color: floor,
          light: keycapFocusLight(c).withValues(alpha: focused ? 1 : 0),
          borderRadius: BorderRadius.circular(radius),
          shape: outline,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            figure(ink),
            if (day.isToday && day.inMonth)
              Positioned(
                bottom: 5,
                child: SizedBox(
                  width: 14,
                  height: 2,
                  child: ColoredBox(color: c.accentText),
                ),
              ),
          ],
        ),
      ),
    );
  }
  return MouseRegion(
    cursor: day.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
    child: SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (band)
            Positioned.fill(
              top: 1,
              bottom: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: day.inRange ? c.well : c.well.withValues(alpha: 0.6),
                  borderRadius: BorderRadiusDirectional.horizontal(
                    start: day.isRangeStart
                        ? Radius.circular(radius)
                        : Radius.zero,
                    end: day.isRangeEnd || previewEnd
                        ? Radius.circular(radius)
                        : Radius.zero,
                  ).resolve(Directionality.of(context)),
                ),
              ),
            ),
          mark,
        ],
      ),
    ),
  );
}

/// A month of days printed on the case, with keys to the months either
/// side: the chosen day a small accent key, a range's days a well its two
/// ends stand in, today underlined. The arrows move by day and week, Page
/// Up and Page Down by month. Built on ui_core's `RawCalendarDatePicker`.
///
/// ```dart
/// KeycapCalendar(controller: RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2027)))
/// ```
class KeycapCalendar extends StatelessWidget {
  /// A calendar over [controller].
  const KeycapCalendar({
    super.key,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.maxTextScale = 2,
  });

  /// The most the reader's text size grows the days: past it the grid would
  /// outgrow a phone. Null lets them grow in full.
  final double? maxTextScale;

  /// What is chosen, and which month shows.
  final RawCalendarController controller;

  /// Called with each day chosen.
  final ValueChanged<DateTime>? onChanged;

  /// How many months show side by side.
  final int months;

  /// The grid's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [KeycapThemeData.calendarStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: maxTextScale ?? double.infinity,
    child: Builder(
      builder: (context) => RawCalendarDatePicker(
        controller: controller,
        onChanged: onChanged,
        months: months,
        focusNode: focusNode,
        autofocus: autofocus,
        minDayWidth: _dayExtent(context),
        headerBuilder: _header,
        weekdayBuilder: _weekday,
        dayBuilder: (context, day, states) => _day(context, day, states, style),
        monthsBuilder: (context, grids) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, grid) in grids.indexed) ...[
              if (i > 0) const SizedBox(width: KeycapSpacing.large),
              Expanded(child: grid),
            ],
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('months', months, defaultValue: 1));
  }
}

/// The key every date and time picker shows its value on: an alpha key, as
/// a select's is, that lays its [panel] over the keyboard and stays part
/// way down while it is open.
class _PickerKey extends StatefulWidget {
  const _PickerKey({
    required this.text,
    required this.empty,
    required this.enabled,
    required this.error,
    required this.hasErrorWidget,
    required this.icon,
    required this.semanticLabel,
    required this.title,
    required this.semanticValue,
    required this.panel,
    required this.style,
    this.well = false,
  });

  final String text;
  final bool empty;
  final bool enabled;
  final bool error;
  final bool hasErrorWidget;
  final RawGlyph icon;
  // The key's own name, only when it has no field label: the KeycapField
  // round it names it with its label, read once.
  final String? semanticLabel;
  // The panel's name: the field's label, or [semanticLabel].
  final String? title;
  final String? semanticValue;
  final Widget Function(BuildContext context, VoidCallback close) panel;
  final KeycapStyle? style;
  // Whether it is drawn as a text field's well, not a key.
  final bool well;

  @override
  State<_PickerKey> createState() => _PickerKeyState();
}

/// How wide a month stands in a phone's sheet at most: about Material's
/// phone date picker, so a wide sheet's days don't grow past a key.
const double _sheetMonthWidth = 400;

class _PickerKeyState extends State<_PickerKey> {
  bool _sheetOpen = false;

  // Below 600 wide the panel rises in a sheet, as Keycap's choices do on a
  // phone and as Material's pickers open full width there: an anchored
  // panel narrower than the field would stand over the labels round it.
  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showKeycapSheet<void>(
      context: context,
      semanticLabel: widget.title,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return KeycapSheet(
          title: widget.title == null ? null : Text(widget.title!),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: widget.panel(context, close),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  // A text field's well: its outline, its height and its words' start, the
  // day in the field's words and the glyph at the end; focused or open, the
  // field's focus band.
  Widget _well(Set<WidgetState> states, {required bool open}) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final enabled = widget.enabled;
    final layered = RawStyleOf(
      [widget.style, theme.textFieldStyle],
      {...states, if (widget.error || widget.hasErrorWidget) WidgetState.error},
    );
    final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
    return RawTapTargetPadding(
      minSize: layered.tapTargetSize,
      child: SizedBox(
        height: KeycapMetrics.grown(
          context,
          layered.minimumSize?.height ?? theme.controlHeight,
          theme.textTheme.body,
        ),
        child: KeycapWell(
          outlineStyle: layered,
          radius: BorderRadius.circular(theme.radius(RawCorner.small)),
          backgroundColor:
              layered.backgroundColor ??
              (enabled ? null : Color.lerp(c.well, c.background, 0.6)),
          borderColor: enabled && (open || states.contains(WidgetState.focused))
              ? keycapFocusLight(c)
              : null,
          clip: false,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                EdgeInsets.symmetric(horizontal: pad),
            child: Row(
              children: [
                Expanded(
                  child: RawCapCenter(
                    child: Text(
                      widget.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body
                          .merge(layered.textStyle)
                          .copyWith(
                            color: !enabled
                                ? c.textDisabled
                                : widget.empty
                                ? c.textMuted
                                : layered.foregroundColor ?? c.text,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: KeycapSpacing.small),
                keycapGlyph(
                  context,
                  widget.icon,
                  size: 20,
                  color: enabled ? c.textMuted : c.textDisabled,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final empty = widget.empty;
    final enabled = widget.enabled;
    final error = widget.error;
    final icon = widget.icon;
    final semanticLabel = widget.semanticLabel;
    final style = widget.style;
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final h = theme.controlHeight;
    Widget key({VoidCallback? onPressed, bool open = false}) {
      return RawButton(
        mouseCursor: keycapCursor([style, theme.selectStyle]),
        onPressed: onPressed,
        expanded: onPressed == null ? null : open,
        semanticLabel: semanticLabel,
        semanticValue: widget.semanticValue,
        excludeSemantics: true,
        isError: error || widget.hasErrorWidget,
        builder: (context, states, _) {
          if (widget.well) return _well(states, open: open);
          final layered = RawStyleOf(
            [style, theme.selectStyle],
            {...states, if (error || widget.hasErrorWidget) WidgetState.error},
          );
          var face = keycapKeyDecoration(theme, KeycapKind.alpha, states);
          if (open && !states.contains(WidgetState.pressed)) {
            face = face.copyWith(travel: keycapLatchTravel);
          }
          if (open) {
            face = face.copyWith(
              focus: keycapFocusLight(c).withValues(alpha: 0),
            );
          }
          // Wrong: the key's own plastic takes the danger tint.
          if (error && enabled) face = keycapWrongFace(face, c);
          face = layered.on(face, theme.shapeScheme.corners);
          final words = !enabled
              ? c.textDisabled
              : empty
              // The hint in its own quiet tone ([KeycapColors.hintOnKey]).
              ? c.hintOnKey
              : face.legend;
          return RawTapTargetPadding(
            minSize: layered.tapTargetSize,
            child: ConstrainedBox(
              constraints: keycapConstraints(layered, minHeight: h),
              child: AnimatedKeycapCap(
                motion: layered.motion,
                decoration: face,
                walls: theme.profile.walls(h),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.only(
                        start:
                            KeycapSpacing.medium +
                            theme.density.paddingDelta / 2,
                        end: KeycapSpacing.medium,
                        top: KeycapSpacing.tight,
                        bottom: KeycapSpacing.tight,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: RawCapCenter(
                          child: Text(
                            text,
                            style: theme.textTheme.body
                                .merge(layered.textStyle)
                                .copyWith(color: words),
                          ),
                        ),
                      ),
                      const SizedBox(width: KeycapSpacing.small),
                      keycapGlyph(
                        context,
                        icon,
                        size: 18,
                        color: enabled ? c.textMuted : c.textDisabled,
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

    final Widget box = !enabled
        ? key()
        : MediaQuery.widthOf(context) < 600
        ? key(onPressed: _openSheet, open: _sheetOpen)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: KeycapTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
            ),
            semanticLabel: widget.title,
            // The calendar wants its whole month (two, side by side, for a
            // range on a desk) before it picks a side: low on a phone it
            // opens above the field rather than below in a sliver.
            placement: const RawPopoverPlacement(
              gap: KeycapSpacing.tight + 2,
              margin: KeycapSpacing.small,
              fit: RawPopoverFit.whole,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            anchorBuilder: (context, anchor) =>
                key(onPressed: anchor.toggle, open: anchor.isOpen),
            overlayBuilder: (context, info) => KeycapMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: KeycapMenuPanel(
                maxHeight: info.maxSize.height,
                child: Padding(
                  padding: const EdgeInsets.all(KeycapSpacing.small),
                  child: widget.panel(context, info.close),
                ),
              ),
            ),
          );
    return box;
  }
}

class _CalendarPanel extends StatefulWidget {
  const _CalendarPanel({required this.make, required this.onChanged});

  final RawCalendarController Function() make;
  final void Function(RawCalendarController controller) onChanged;

  @override
  State<_CalendarPanel> createState() => _CalendarPanelState();
}

class _CalendarPanelState extends State<_CalendarPanel> {
  late final RawCalendarController _controller = widget.make();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calendar = KeycapCalendar(
      controller: _controller,
      autofocus: true,
      onChanged: (_) => widget.onChanged(_controller),
    );
    // A popover's month is seven days at the floor; a phone's sheet gives it
    // the sheet's width.
    return MediaQuery.widthOf(context) < 600
        ? calendar
        : SizedBox(width: 7 * _dayExtent(context), child: calendar);
  }
}

/// A day picked from a month: a key that shows the day and, pressed, lays
/// a [KeycapCalendar] over the keyboard; choosing a day closes it. The key
/// takes its column's width, as a text field does, and shows the day as
/// [KeycapFormat.date] writes it.
///
/// ```dart
/// KeycapDatePicker(labelText: 'Remind me on', value: day, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => day = d))
/// ```
class KeycapDatePicker extends StatelessWidget {
  /// A date picker.
  const KeycapDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.selectable,
    this.currentDate,
    this.style,
  });

  /// The day chosen.
  final DateTime? value;

  /// Called with the day chosen; null turns it off.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last.
  final DateTime lastDate;

  /// The text over the key.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the key says before a day is chosen; null says "Choose a day" in
  /// English and ui_core's `datePickerHelpText` in another language.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name, for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Which days can be chosen; every day when null.
  final bool Function(DateTime day)? selectable;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Overrides for the key, over [KeycapThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => _dayField(
    context,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    label: label,
    helper: helper,
    error: error,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    semanticLabel: semanticLabel,
    selectable: selectable,
    currentDate: currentDate,
    style: style,
    well: false,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null));
  }
}

/// A day in a form's well: the [KeycapTextField]'s well, label and words'
/// start, the day as [KeycapDatePicker] writes it with a calendar glyph at
/// the end. A press lays the same [KeycapCalendar] over the keyboard (in a
/// sheet on a phone); choosing a day closes it. Among text fields it stands
/// as one of them, where the picker's raised key would stand out.
///
/// ```dart
/// KeycapDateField(labelText: 'Due date', value: due, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => due = d))
/// ```
class KeycapDateField extends StatelessWidget {
  /// A field for a day between [firstDate] and [lastDate].
  const KeycapDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.selectable,
    this.currentDate,
    this.style,
  });

  /// The day chosen, or null.
  final DateTime? value;

  /// Called with the day chosen; null turns the field off.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last.
  final DateTime lastDate;

  /// The text over the well.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the well says before a day is chosen; null says "Choose a day" in
  /// English and ui_core's `datePickerHelpText` in another language.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name, for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Which days can be chosen; every day when null.
  final bool Function(DateTime day)? selectable;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Overrides for the well, over [KeycapThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `textStyle`,
  /// `mouseCursor` and `tapTargetSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => _dayField(
    context,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    label: label,
    helper: helper,
    error: error,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    semanticLabel: semanticLabel,
    selectable: selectable,
    currentDate: currentDate,
    style: style,
    well: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>(
          'onChanged',
          onChanged,
          ifNull: 'disabled',
        ),
      );
  }
}

// A day picked from a month, as a key ([KeycapDatePicker]) or in a form's
// well ([KeycapDateField]).
Widget _dayField(
  BuildContext context, {
  required DateTime? value,
  required ValueChanged<DateTime>? onChanged,
  required DateTime firstDate,
  required DateTime lastDate,
  required String? labelText,
  required Widget? label,
  required Widget? helper,
  required Widget? error,
  required String? hintText,
  required String? helperText,
  required String? errorText,
  required String? semanticLabel,
  required bool Function(DateTime day)? selectable,
  required DateTime? currentDate,
  required KeycapStyle? style,
  required bool well,
}) {
  final enabled = onChanged != null;
  final chosen = value;
  final words = RawWidgetsLocalizations.of(context);
  return KeycapField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    helper: helper,
    error: error,
    enabled: enabled,
    child: _PickerKey(
      text: chosen == null
          ? hintText ??
                (_english(context) ? 'Choose a day' : words.datePickerHelpText)
          : _dateLabel(words, chosen),
      empty: chosen == null,
      enabled: enabled,
      error: errorText != null || RawInputDecorator.isErrorOf(context),
      hasErrorWidget: error != null,
      icon: RawGlyph.calendar,
      semanticLabel: semanticLabel,
      title: semanticLabel ?? labelText ?? keycapTextOf(label),
      semanticValue: chosen == null ? null : words.formatFullDate(chosen),
      style: style,
      well: well,
      panel: (context, close) => _CalendarPanel(
        make: () => RawCalendarController(
          firstDate: firstDate,
          lastDate: lastDate,
          selectedDate: chosen,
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

/// A day and a time typed in one well, as a text field is, a small
/// calendar key at its end: the date's figures, then the time's. The key
/// lays the month and the time over the keyboard (in a sheet on a phone);
/// OK sets both at once, Cancel or Escape leaves the value as it was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the panel offers before one is set
/// (null makes it typed).
///
/// ```dart
/// KeycapDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class KeycapDateTimePicker extends StatefulWidget {
  /// A date-time field at [value].
  const KeycapDateTimePicker({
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
    this.selectable,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The moment; null while a part is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null turns it off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last.
  final DateTime lastDate;

  /// The time the panel offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// The text over the well.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name, for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Which days can be chosen; every day when null.
  final bool Function(DateTime day)? selectable;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides for the well, over [KeycapThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners` and
  /// `textStyle`.
  final KeycapStyle? style;

  @override
  State<KeycapDateTimePicker> createState() => _KeycapDateTimePickerState();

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
          'selectable',
          selectable,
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

class _KeycapDateTimePickerState extends State<KeycapDateTimePicker> {
  bool _sheetOpen = false;

  String? get _title => widget.labelText ?? widget.semanticLabel;

  // The month, the time and Cancel and OK: one draft, set at once.
  Widget _panel(
    BuildContext context,
    VoidCallback close, {
    required bool sheet,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final c = KeycapTheme.of(context).colors;
    return RawDateTimePicker(
      initialValue: widget.value,
      initialTime: widget.initialTime,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      selectable: widget.selectable,
      onCancel: close,
      onCommit: (when) {
        close();
        widget.onChanged?.call(when);
      },
      builder: (context, picker) {
        final time = _segmentWell(
          context,
          style: widget.style,
          enabled: true,
          error: false,
          trailing: keycapGlyph(
            context,
            RawGlyph.clock,
            size: 18,
            color: c.textMuted,
          ),
        );
        final column = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KeycapCalendar(controller: picker.calendar, autofocus: true),
            const SizedBox(height: KeycapSpacing.small),
            RawTimeField(
              value: picker.time,
              onChanged: picker.onTimeChanged,
              onEditingComplete: picker.commit,
              alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
              semanticLabel: words.timePickerInputHelpText,
              frameBuilder: time.frame,
              literalBuilder: time.literal,
              segmentBuilder: time.segment,
            ),
            const SizedBox(height: KeycapSpacing.medium),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: KeycapSpacing.small,
              runSpacing: KeycapSpacing.small,
              children: [
                KeycapButton(
                  onPressed: picker.cancel,
                  child: Text(words.cancelButtonLabel),
                ),
                KeycapButton.accent(
                  onPressed: picker.commit,
                  child: Text(words.okButtonLabel),
                ),
              ],
            ),
          ],
        );
        // A popover's month is seven days at the floor; a phone's sheet gives
        // it the sheet's width.
        return sheet
            ? column
            : SizedBox(width: 7 * _dayExtent(context) + 40, child: column);
      },
    );
  }

  // Below 600 wide the month rises in a sheet, as Keycap's date picker does.
  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showKeycapSheet<void>(
      context: context,
      semanticLabel: _title,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return KeycapSheet(
          title: _title == null ? null : Text(_title!),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: _panel(context, close, sheet: true),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = widget.onChanged != null;
    final height = KeycapTheme.of(context).controlHeight;
    Widget field({VoidCallback? toggle, bool open = false}) {
      final well = _segmentWell(
        context,
        style: widget.style,
        enabled: enabled,
        error: widget.errorText != null,
        trailingSide: (height - 32) / 2,
        trailing: KeycapSmallKey(
          icon: keycapGlyph(context, RawGlyph.calendar, size: 18),
          semanticLabel: words.datePickerHelpText,
          toggled: toggle == null ? null : open,
          onPressed: toggle,
        ),
      );
      return RawDateTimeField(
        value: widget.value,
        onChanged: widget.onChanged,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
        semanticLabel: _title,
        autofocus: widget.autofocus,
        frameBuilder: well.frame,
        literalBuilder: well.literal,
        segmentBuilder: well.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: KeycapSpacing.tight,
        separatorBuilder: (context) =>
            const SizedBox(width: KeycapSpacing.small),
      );
    }

    final Widget box = !enabled
        ? field()
        : MediaQuery.widthOf(context) < 600
        ? field(toggle: _openSheet, open: _sheetOpen)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: KeycapTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
            ),
            semanticLabel: _title,
            placement: const RawPopoverPlacement(
              gap: KeycapSpacing.tight + 2,
              margin: KeycapSpacing.small,
              fit: RawPopoverFit.whole,
              matchAnchorWidth: false,
              maxWidth: 360,
            ),
            anchorBuilder: (context, anchor) =>
                field(toggle: anchor.toggle, open: anchor.isOpen),
            overlayBuilder: (context, info) => KeycapMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: KeycapMenuPanel(
                maxHeight: info.maxSize.height,
                child: Padding(
                  padding: const EdgeInsets.all(KeycapSpacing.small),
                  child: _panel(context, info.close, sheet: false),
                ),
              ),
            ),
          );
    return KeycapField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      child: box,
    );
  }
}

// The well a day and a time are typed in, as a text field's: cut into the
// case, as tall as a key, a band lit inside its edge while the keys are in
// it; the figure the keys are on is marked as selected text is. [trailing]
// sits at its end with equal room round it (a small key; the clock's glyph).
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentWell(
  BuildContext context, {
  required KeycapStyle? style,
  required bool enabled,
  required bool error,
  required Widget trailing,
  double trailingSide = KeycapSpacing.medium,
}) {
  final theme = KeycapTheme.of(context);
  final c = theme.colors;
  final height = KeycapMetrics.grown(
    context,
    theme.controlHeight,
    theme.textTheme.body,
  );
  final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
  final figures = theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  return (
    frame: (context, states, segments) {
      final focused = enabled && states.contains(WidgetState.focused);
      // Its own error, a day out of range, or the error of a field round it.
      final wrong =
          error ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      final layered = RawStyleOf(
        [style, theme.textFieldStyle],
        {...states, if (wrong) WidgetState.error},
      );
      return MouseRegion(
        cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: KeycapWell(
            outlineStyle: layered,
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor: focused ? keycapFocusLight(c) : null,
            clip: false,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: pad - KeycapSpacing.tight,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: segments,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: trailingSide),
                  child: trailing,
                ),
              ],
            ),
          ),
        ),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: figures.copyWith(color: c.textMuted)),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: on ? c.accent.top.withValues(alpha: 0.28) : null,
              borderRadius: BorderRadius.circular(
                theme.radius(RawCorner.extraSmall),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.tight,
                vertical: 2,
              ),
              child: Text(
                segment.text,
                style: figures.copyWith(
                  color: !enabled
                      ? c.textDisabled
                      : segment.isPlaceholder
                      ? c.textMuted
                      : c.text,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A stretch of days: a key that shows them and, pressed, lays a month over
/// the keyboard; the first day chosen starts the range, the second ends it
/// and closes the month.
///
/// ```dart
/// KeycapDateRangePicker(labelText: 'Show notes from', value: range, firstDate: DateTime(2025), lastDate: DateTime(2027), onChanged: (r) => setState(() => range = r))
/// ```
class KeycapDateRangePicker extends StatelessWidget {
  /// A date range picker.
  const KeycapDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.currentDate,
    this.style,
  });

  /// The days chosen.
  final RawDateRange? value;

  /// Called with a whole range; null turns it off.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last.
  final DateTime lastDate;

  /// The text over the key.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the key says before days are chosen; null says "Choose the days"
  /// in English and ui_core's `dateRangePickerHelpText` in another language.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name, for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Overrides for the key, over [KeycapThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
  final KeycapStyle? style;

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

    return KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: _PickerKey(
        text: range == null
            ? hintText ??
                  (_english(context)
                      ? 'Choose the days'
                      : Localizations.of<RawWidgetsLocalizations>(
                              context,
                              RawWidgetsLocalizations,
                            )?.dateRangePickerHelpText ??
                            'Choose the days')
            : rangeText(range),
        empty: range == null,
        enabled: enabled,
        error: errorText != null || RawInputDecorator.isErrorOf(context),
        hasErrorWidget: error != null,
        icon: KeycapGlyph.dateRange,
        semanticLabel: semanticLabel,
        title: semanticLabel ?? labelText ?? keycapTextOf(label),
        semanticValue: range == null
            ? null
            : end == null
            ? words.formatFullDate(range.start)
            : words.chartRangeLabel(
                words.formatFullDate(range.start),
                words.formatFullDate(end),
              ),
        style: style,
        panel: (context, close) => _CalendarPanel(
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
    properties.add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

/// A time of day: a key that shows it and, pressed, lays its hours and
/// minutes over the keyboard, turning in a well ([KeycapWheelPicker]), with
/// a key that sets it. In the locale's 12 or 24 hour clock.
///
/// ```dart
/// KeycapTimePicker(labelText: 'Remind me at', value: const RawTimeOfDay(hour: 9, minute: 0), onChanged: (t) => setState(() => at = t))
/// ```
class KeycapTimePicker extends StatelessWidget {
  /// A time picker.
  const KeycapTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.minuteStep = 5,
    this.style,
  }) : assert(60 % minuteStep == 0);

  /// The time chosen.
  final RawTimeOfDay? value;

  /// Called with the time set; null turns it off.
  final ValueChanged<RawTimeOfDay>? onChanged;

  /// The text over the key.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the key says before a time is chosen; null says "Choose a time" in
  /// English and ui_core's `timePickerDialHelpText` in another language.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name, for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The minutes' step.
  final int minuteStep;

  /// Overrides for the key, over [KeycapThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final t = value;
    final h24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final local = RawWidgetsLocalizations.of(context);
    String words(RawTimeOfDay v) => _clock(local, v, h24: h24);
    return KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: _PickerKey(
        text: t == null
            ? hintText ??
                  (_english(context)
                      ? 'Choose a time'
                      : local.timePickerDialHelpText)
            : words(t),
        empty: t == null,
        enabled: enabled,
        error: errorText != null || RawInputDecorator.isErrorOf(context),
        hasErrorWidget: error != null,
        icon: RawGlyph.clock,
        semanticLabel: semanticLabel,
        title: semanticLabel ?? labelText ?? keycapTextOf(label),
        semanticValue: t == null ? null : words(t),
        style: style,
        panel: (context, close) => _TimePanel(
          initial: t ?? const RawTimeOfDay(hour: 9, minute: 0),
          minuteStep: minuteStep,
          h24: h24,
          onSet: (v) {
            close();
            onChanged?.call(v);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

// [t]'s hour in the app's digits on the face the picker shows: the
// locale's 24-hour figure ("09", Arabic's "٠٩", Persian's "۹"), or the hour
// of the half day ("9", "٩"). The face is the platform's choice
// (MediaQuery's alwaysUse24HourFormat); formatHour alone follows the
// locale's clock, which is a 24-hour one in Persian.
String _hourFigure(
  RawWidgetsLocalizations words,
  RawTimeOfDay t, {
  required bool h24,
}) => h24
    ? words.formatHour(t, alwaysUse24HourFormat: true)
    : words.formatDecimal(t.hourOfPeriod);

// [t] as the key writes it: "09:05" on the 24-hour face, "9:05 AM" on the
// 12-hour one, in the app's digits and day-period words.
String _clock(
  RawWidgetsLocalizations words,
  RawTimeOfDay t, {
  required bool h24,
}) {
  final clock = '${_hourFigure(words, t, h24: h24)}:${words.formatMinute(t)}';
  if (h24) return clock;
  final half = t.isPm
      ? words.postMeridiemAbbreviation
      : words.anteMeridiemAbbreviation;
  return '$clock $half';
}

class _TimePanel extends StatefulWidget {
  const _TimePanel({
    required this.initial,
    required this.minuteStep,
    required this.h24,
    required this.onSet,
  });

  final RawTimeOfDay initial;
  final int minuteStep;
  final bool h24;
  final ValueChanged<RawTimeOfDay> onSet;

  @override
  State<_TimePanel> createState() => _TimePanelState();
}

class _TimePanelState extends State<_TimePanel> {
  late int _hour = widget.initial.hour;
  late int _minute =
      (widget.initial.minute ~/ widget.minuteStep) % (60 ~/ widget.minuteStep);

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final step = widget.minuteStep;
    final h24 = widget.h24;
    final columns = <RawPickerColumn>[
      RawPickerColumn(
        itemCount: h24 ? 24 : 12,
        // Row i is hour i of the day, or of the half day (row 0 is 12).
        itemLabel: (i) =>
            _hourFigure(words, RawTimeOfDay(hour: i, minute: 0), h24: h24),
        semanticLabel: words.timePickerHourLabel,
        looping: true,
      ),
      RawPickerColumn(
        itemCount: 60 ~/ step,
        itemLabel: (i) =>
            words.formatMinute(RawTimeOfDay(hour: 0, minute: i * step)),
        semanticLabel: words.timePickerMinuteLabel,
        looping: true,
      ),
    ];
    final selection = [if (h24) _hour else _hour % 12, _minute];
    final done = KeycapButton.accent(
      onPressed: () =>
          widget.onSet(RawTimeOfDay(hour: _hour, minute: _minute * step)),
      child: Text(words.doneButtonLabel),
    );
    // Hours and minutes turn on wheels; the half of the day is a pair of
    // keys, one held down, as a keyboard's lock keys are.
    // A popover's wheels stand at their own width; a phone's sheet gives
    // them the sheet's width, as it gives the month.
    return SizedBox(
      width: MediaQuery.widthOf(context) < 600 ? null : (h24 ? 200 : 240),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hours stand before minutes, left to right, in either direction,
          // as Material's time picker keeps them and as the key above reads
          // them ("٩:٠٥"); the half day's keys keep the reading side.
          Directionality(
            textDirection: TextDirection.ltr,
            child: KeycapWheelPicker(
              columns: (_) => columns,
              selection: selection,
              separator: const Text(':'),
              onChanged: (s) => setState(() {
                _minute = s[1];
                _hour = h24 ? s[0] : s[0] + (_hour < 12 ? 0 : 12);
              }),
            ),
          ),
          const SizedBox(height: KeycapSpacing.small),
          // The half day's two keys share the row equally, as the done key
          // takes the row under them.
          if (!h24) ...[
            KeycapSegmentedButton<bool>(
              semanticLabel: words.timeFieldDayPeriodLabel,
              expand: true,
              segments: [
                KeycapSegment(
                  value: false,
                  label: Text(words.anteMeridiemAbbreviation),
                ),
                KeycapSegment(
                  value: true,
                  label: Text(words.postMeridiemAbbreviation),
                ),
              ],
              selected: {_hour >= 12},
              onSelectionChanged: (s) =>
                  setState(() => _hour = _hour % 12 + (s.first ? 12 : 0)),
            ),
            const SizedBox(height: KeycapSpacing.small),
          ],
          done,
        ],
      ),
    );
  }
}
