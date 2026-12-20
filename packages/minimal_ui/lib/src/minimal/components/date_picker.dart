/// Date and time selection: a compact row opening a popover or sheet, and
/// an inline calendar.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../format.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../helpers/today_mark.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'form_field.dart';
import 'button.dart';
import 'icon_button.dart';
import 'menu.dart';
import 'pressable.dart';
import 'sheet.dart';

/// What a [MinimalDatePicker] sets: the day, the clock time, or both.
enum MinimalDatePickerMode {
  /// The day.
  date,

  /// The clock time.
  time,

  /// The day and the clock time.
  dateAndTime,
}

/// How a [MinimalDatePicker] stands on the page: `compact` a form row whose
/// mono value pills open the picker in place; `field` the label over a box,
/// as a text field stands, for a form of boxed fields; `inline` the calendar
/// itself (with the time columns under it for `dateAndTime`); `wheel` the
/// hour and minute columns alone.
enum MinimalDatePickerPresentation {
  /// A form row whose value pills open the picker: for a settings list, or
  /// a form of rows ([MinimalSelect], [MinimalSwitch] rows).
  compact,

  /// The label over a box holding the value, as a `MinimalTextField`
  /// stands, its edges and height the text field's: for a form of boxed
  /// fields. A date and a time stand in two boxes side by side. Each box
  /// opens its picker as a compact pill does.
  field,

  /// The calendar itself, in the page.
  inline,

  /// The hour and minute columns alone.
  wheel,
}

/// Date and time selection in Minimal's grammar. In a form of boxed fields,
/// [MinimalDatePickerPresentation.field] stands as one of them: the label
/// over a box per value. The compact row prints
/// the label in the quiet text colour and the value as bordered mono pills — the
/// date as the app's language writes one in a field (`Aug 28, 2026` in
/// English, `28 Aug 2026` in British English, as
/// [RawWidgetsLocalizations.formatMediumDate] writes it), the clock
/// (`21:30`) — each opening its own picker
/// in an anchored popover: a month calendar with mono day numbers, the
/// chosen day on the accent, [currentDate] a bar under its figure; or two scrolling columns of
/// hours and minutes. Choosing a day closes the calendar. On a phone's
/// width (under [MinimalLayout.compact]), where an anchored calendar would
/// cover the fields under its pill, and with `confirmSelection` at any
/// width, the picker rises in a sheet instead and commits only on Done, as
/// Material's pickers open in a dialog on phones. With no [onChanged] the whole row dims to the theme's [MinimalThemeData.disabledOpacity], its
/// pills' values in the quiet text colour at the regular weight.
///
/// Every pill and every day stands in a slot at the minimum tap target, so each keeps
/// its whole target. At a large text size a pill's value wraps between its
/// words and the pill and its slot grow with it, as a Material text field
/// does. The calendar is one keyboard stop: the arrow keys walk the
/// days (stepping the month at its edges), Page Up and Page Down step the
/// month, Enter or Space picks the day. The time columns' 32 px items abut
/// like a dense list's rows: each takes its whole row of the column.
///
/// Minimal prints the 24-hour clock unless [use24HourFormat] is false. The
/// calendar starts its weeks where the app's language does (Sunday in
/// English, Monday in British English). Nothing here reads the clock: pass
/// [currentDate] to have it marked. [firstDate] and [lastDate] (the earliest and latest
/// moments that can be chosen) grey the days outside them and clamp every
/// change into range.
///
/// [value] may be null: an optional date (a day started, a due date) that is
/// not set yet. Its pill then prints [hintText] in the quiet text colour, and the
/// picker opens on [currentDate]'s month (the clock's when that is null too).
///
/// ```dart
/// MinimalDatePicker(labelText: 'Reminder', value: remindAt, mode: MinimalDatePickerMode.time, onChanged: setRemindAt)
/// ```
class MinimalDatePicker extends StatefulWidget {
  /// A picker of a date, a time or both, showing [value].
  const MinimalDatePicker({
    super.key,
    required this.labelText,
    this.value,
    this.hintText,
    this.onChanged,
    this.mode = MinimalDatePickerMode.dateAndTime,
    this.presentation = MinimalDatePickerPresentation.compact,
    this.firstDate,
    this.lastDate,
    this.use24HourFormat = true,
    this.confirmSelection = false,
    this.currentDate,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// What it picks.
  final String labelText;

  /// The value's style, over `components.datePicker` (the boxed field's over
  /// `components.textField` too), for its state (`error` in a form field
  /// showing one, `disabled` without [onChanged]): `fill` a pill's or box's
  /// surface, `side` (or `edge`) its border, `shape`, `borderRadius` and
  /// `corners` its outline, `shadows` and `depth` a lift, `padding` its
  /// space, `minimumSize`, `maximumSize` and `fixedSize` its size,
  /// `foreground` and `textStyle` the value's colour and text style, `iconColor` and
  /// `iconSize` the row's glyph (the box's calendar or clock), and
  /// `tapTargetSize` the press target. The calendar and the time columns it
  /// opens keep the look's own.
  final MinimalStyle? style;

  /// What is wrong, under the picker in the destructive colour, as a
  /// [MinimalFormField] prints it; the value's edge and focus ring turn
  /// destructive and each value is heard as invalid. Inside a
  /// [MinimalFormField], leave it null and give the field the error.
  final String? errorText;

  /// Whether the value is wrong with no message of its own (shadcn/ui's
  /// `aria-invalid`): the edge and the focus ring in the destructive colour,
  /// heard as invalid.
  final bool invalid;

  /// The moment it shows; null shows [hintText] until one is picked.
  final DateTime? value;

  /// What an unset [value]'s pill says; null takes the localized "Choose".
  final String? hintText;

  /// Null disables the picker.
  final ValueChanged<DateTime>? onChanged;

  /// What it picks: a date, a time or both.
  final MinimalDatePickerMode mode;

  /// Compact pills that open pickers, a boxed field beside text fields, the
  /// calendar inline, or scrolling wheels.
  final MinimalDatePickerPresentation presentation;

  /// The earliest moment it can pick.
  final DateTime? firstDate;

  /// The latest moment it can pick.
  final DateTime? lastDate;

  /// Whether it prints the 24-hour clock.
  final bool use24HourFormat;

  /// Raise the picker in a sheet that commits only on Done at every width
  /// (under [MinimalLayout.compact] it always does).
  final bool confirmSelection;

  /// The day the calendar outlines as today; none when null.
  final DateTime? currentDate;

  /// A glyph before the compact row's label.
  final Widget? icon;

  /// Whether an inline calendar takes the focus as it mounts, on its chosen
  /// day, so the arrow keys walk on from it. The calendar a compact picker
  /// opens, in its popover or its sheet, always does.
  final bool autofocus;

  /// The compact picker's first pill's focus (the date's, or the time's when
  /// it picks a time alone), for a caller that moves focus to it: a
  /// `RawFormField` round it, which a failed submit focuses; null keeps one
  /// of its own. The inline and wheel pickers take none.
  final FocusNode? focusNode;

  @override
  State<MinimalDatePicker> createState() => _MinimalDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        EnumProperty<MinimalDatePickerMode>(
          'mode',
          mode,
          defaultValue: MinimalDatePickerMode.dateAndTime,
        ),
      )
      ..add(
        EnumProperty<MinimalDatePickerPresentation>(
          'presentation',
          presentation,
          defaultValue: MinimalDatePickerPresentation.compact,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'use24HourFormat',
          value: use24HourFormat,
          ifFalse: 'use24HourFormat: false',
        ),
      )
      ..add(
        FlagProperty(
          'confirmSelection',
          value: confirmSelection,
          ifTrue: 'confirmSelection',
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

/// The date picker's geometry: a day's slot around its 32 px mark (the tap
/// minimum tap target in force, never less than the mark with 4 px of space each side),
/// the popovers' widths (a calendar of seven slots inside the card's
/// padding; the two time columns), a time column's 32 px items.
abstract final class _DateMetrics {
  static double dayOf(BuildContext context) =>
      math.max(minimalTapTargetHeight(context), dayMark + MinimalSpacing.s8);
  static const double dayMark = MinimalChromeMetrics.control;
  static const double popoverPad = MinimalSpacing.s8;
  static double calendarWidthOf(BuildContext context) =>
      7 * dayOf(context) + 2 * popoverPad;
  static const double timeWidth = 208;
  static const double timeItem = 32;
  static const int timeVisible = 5;
  static const int minuteStep = 5;
  static const double weekdayType = 11;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _MinimalDatePickerState extends State<MinimalDatePicker> {
  late DateTime _month = DateTime(_seed.year, _seed.month);

  /// The day the keyboard stands on in the shown month; null starts at
  /// the choice (or today, or the 1st).
  int? _cursor;
  final FocusNode _grid = FocusNode(debugLabel: 'Calendar days');

  // Whether the grid shows its focus: the keyboard's day wears the ring.
  late final RawFocusShown _gridShown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void didUpdateWidget(MinimalDatePicker old) {
    super.didUpdateWidget(old);
    final was = old.value;
    final now = widget.value;
    if (now != null &&
        (was == null || was.year != now.year || was.month != now.month)) {
      _month = DateTime(now.year, now.month);
      _cursor = null;
    }
  }

  /// The moment the picker stands on: the value, else [currentDate], else
  /// the clock's (an unset value has to open on some month).
  DateTime get _seed =>
      widget.value ?? widget.currentDate ?? _clamp(DateTime.now());

  @override
  void dispose() {
    _gridShown.dispose();
    _grid.dispose();
    super.dispose();
  }

  DateTime _clamp(DateTime v) {
    final min = widget.firstDate;
    final max = widget.lastDate;
    if (min != null && v.isBefore(min)) return min;
    if (max != null && v.isAfter(max)) return max;
    return v;
  }

  void _change(DateTime v) => widget.onChanged?.call(_clamp(v));

  // The day as the app's language writes a date in a field, as the calendar
  // it opens reads: Material's date field does the same.
  String _dateText(DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(value);

  String _timeText(DateTime value) => widget.use24HourFormat
      ? MinimalFormat.clock(context, value)
      : MinimalFormat.time12(context, value);

  /// A picker for [mode] alone, standing in a popover or a sheet.
  MinimalDatePicker _panel(
    MinimalDatePickerMode mode,
    DateTime? value,
    ValueChanged<DateTime> onChanged,
  ) => MinimalDatePicker(
    labelText: widget.labelText,
    value: value,
    mode: mode,
    presentation: mode == MinimalDatePickerMode.time
        ? MinimalDatePickerPresentation.wheel
        : MinimalDatePickerPresentation.inline,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    use24HourFormat: widget.use24HourFormat,
    currentDate: widget.currentDate,
    autofocus: mode != MinimalDatePickerMode.time,
    onChanged: onChanged,
  );

  Future<void> _open(MinimalDatePickerMode mode, BuildContext anchor) async {
    if (widget.onChanged == null) return;
    // An unset picker opens with nothing chosen: today is marked as today,
    // and Done with no day picked leaves the value unset.
    final value = widget.value;
    DateTime? draft = value == null ? null : _clamp(value);
    // On a phone's width the anchored calendar would stand over the fields
    // under its pill: the picker rises in the sheet, as with
    // confirmSelection.
    if (!widget.confirmSelection && !MinimalLayout.isCompact(context)) {
      final box = anchor.findRenderObject()! as RenderBox;
      await MinimalMenu.popover<void>(
        context,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: widget.labelText,
        width: mode == MinimalDatePickerMode.time
            ? _DateMetrics.timeWidth
            : _DateMetrics.calendarWidthOf(context),
        builder: (popoverContext) => StatefulBuilder(
          builder: (context, update) => Padding(
            padding: const EdgeInsets.all(_DateMetrics.popoverPad),
            child: _panel(mode, draft, (v) {
              update(() => draft = v);
              widget.onChanged?.call(v);
              // A day is one choice: the calendar has done its job.
              if (mode == MinimalDatePickerMode.date) {
                Navigator.of(popoverContext).pop();
              }
            }),
          ),
        ),
      );
      return;
    }
    final result = await showMinimalBottomSheet<DateTime>(
      context,
      title: Text(widget.labelText),
      leading: MinimalSheetAction.cancel(
        Text(MinimalLocalizations.of(context).cancel),
      ),
      trailing: MinimalSheetAction(
        Text(MinimalLocalizations.of(context).done),
        isDefaultAction: true,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(draft),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, update) =>
            _panel(mode, draft, (v) => update(() => draft = v)),
      ),
    );
    if (result != null && mounted) widget.onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    final picker = _picker(context);
    if (errorText == null) return picker;
    // The message under the picker, as a form field prints it; the field
    // keeps the values' own nodes (a date and a time are two).
    return MinimalFormField(
      errorText: errorText,
      group: true,
      enabled: widget.onChanged != null,
      child: picker,
    );
  }

  // Whether its value is wrong: its own error, or a form field's round it.
  bool _wrong(BuildContext context) =>
      widget.invalid ||
      widget.errorText != null ||
      MinimalFieldErrorScope.of(context);

  Widget _picker(BuildContext context) {
    final t = context.minimalTheme;
    return switch (widget.presentation) {
      MinimalDatePickerPresentation.compact => _compact(context),
      MinimalDatePickerPresentation.field => _field(context),
      MinimalDatePickerPresentation.wheel => _disabledAware(_timeColumns()),
      MinimalDatePickerPresentation.inline =>
        widget.mode == MinimalDatePickerMode.time
            ? _disabledAware(_timeColumns())
            : _disabledAware(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _calendar(context),
                    if (widget.mode == MinimalDatePickerMode.dateAndTime) ...[
                      const SizedBox.square(dimension: MinimalSpacing.s8),
                      Container(height: t.hairline, color: t.border),
                      const SizedBox.square(dimension: MinimalSpacing.s8),
                      // The columns take the calendar's measure, so the two
                      // blocks share their edges.
                      _timeColumns(fill: true),
                    ],
                  ],
                ),
              ),
    };
  }

  // An inline calendar or wheel spans a phone's column; from the compact
  // width up it keeps a control's measure, a month's seven columns at the
  // size of a day rather than stretched across a page.
  Widget _disabledAware(Widget child) => MinimalLayout.capControl(
    context,
    widget.onChanged != null
        ? child
        : Opacity(
            opacity: context.minimalTheme.disabledOpacity,
            child: IgnorePointer(child: child),
          ),
  );

  Widget _compact(BuildContext context) {
    final t = context.minimalTheme;
    final icon = widget.icon;
    final value = widget.value;
    final enabled = widget.onChanged != null;
    final so = RawStyleOf([
      widget.style,
      t.components.datePicker,
    ], minimalStates(enabled: enabled, error: _wrong(context)));
    final pillShape = so.outlineOr(
      t,
      RawCorner.small,
      MinimalShapes.inset(t.shapes.small, 1),
    );
    Widget pill(String? text, MinimalDatePickerMode mode) {
      final unset = text == null;
      final first =
          mode == MinimalDatePickerMode.date ||
          widget.mode == MinimalDatePickerMode.time;
      final label =
          '${widget.labelText}, '
          '${mode == MinimalDatePickerMode.time ? MinimalLocalizations.of(context).time : MinimalLocalizations.of(context).date}';
      // In error (its own, or a form field's round it) the pill's edge takes
      // the danger colour, as a text field's does.
      final wrong = _wrong(context);
      final face = Container(
        constraints: so.boxConstraints(
          const BoxConstraints(minHeight: MinimalChromeMetrics.controlSm),
        ),
        padding: so.paddingIn(context) ?? MinimalInsets.horizontal8,
        // A value in a hairline on the ground, as a field's; no grey well.
        decoration: minimalFrame(
          pillShape,
          fill: so.backgroundColor,
          side:
              so.sideIn(wrong ? t.destructive : null) ??
              minimalLineSide(
                so.edgeIn ?? (wrong ? t.destructive : t.border),
                t.hairline,
              ),
          shadows: so.lift(t, null),
        ),
        // Shrink-wrapped: the pill is as wide as its value.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          // Disabled, the value drops to the quiet ink at the regular
          // weight: dimmed, the full ink at medium would still read
          // stronger than an enabled row's label.
          // At a large text size a value too wide for its room wraps
          // between its words ("20 Nov" over "2026") and the pill grows
          // with it, as a Material text field does: never a figure cut off.
          // Unset, the pill says so in the quiet ink, as a field's hint.
          child: minimalCapLabel(
            Text(
              text ??
                  widget.hintText ??
                  MinimalLocalizations.of(context).choose,
              textWidthBasis: TextWidthBasis.longestLine,
              // Words, not figures: unset, the sans at the value's size.
              style: unset
                  ? t.body
                        .copyWith(
                          fontSize: t.monoValue.fontSize,
                          height: t.monoValue.height,
                        )
                        .c(t.mutedForeground)
                  : enabled
                  ? (so.textStyle == null && so.foregroundColor == null
                        ? t.monoValue.medium
                        : so.text(
                            t.monoValue.medium,
                            so.foregroundColor ??
                                t.monoValue.color ??
                                t.foreground,
                          ))
                  : t.monoValue.c(t.mutedForeground),
            ),
          ),
        ),
      );
      // The row's inset above and below the pill, inside its slot: at 100%
      // the 28 px pill stands in the row's 44 px, as it always has, and the
      // whole slot takes the tap. When a large text size makes the pill
      // taller, the slot grows with it and keeps the inset, as the label
      // keeps its gap: never on the row's rule. The wash and the ring stay
      // on the pill.
      final inset = math.max(
        0.0,
        (t.rowHeight - MinimalChromeMetrics.controlSm) / 2,
      );
      final slot = Padding(
        padding: EdgeInsets.symmetric(vertical: inset),
        child: face,
      );
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: t.rowHeight),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: enabled
              ? Builder(
                  builder: (pillContext) => MinimalPressable(
                    focusNode: first ? widget.focusNode : null,
                    onPressed: () => _open(mode, pillContext),
                    shape: pillShape,
                    style: so.press,
                    invalid: wrong,
                    outset: EdgeInsets.symmetric(vertical: -inset),
                    semanticLabel: label,
                    child: slot,
                  ),
                )
              // The row dims as a whole; the pill still says what it is.
              : Semantics(
                  container: true,
                  button: true,
                  enabled: false,
                  label: label,
                  child: slot,
                ),
        ),
      );
    }

    final row = Container(
      constraints: BoxConstraints(minHeight: t.rowHeight),
      // Painted over the row's foot: the label and value are centred on
      // the whole row, the rule's pixel with it. Disabled, the words dim and
      // the rule keeps its neighbours' strength.
      foregroundDecoration: BoxDecoration(border: Border(bottom: t.rule)),
      child: Opacity(
        opacity: enabled ? 1 : t.disabledOpacity,
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              if (icon != null) ...[
                minimalGlyph(
                  icon,
                  size: so.iconSize ?? MinimalIconSize.i18,
                  color: so.iconColor,
                ),
                const SizedBox.square(
                  dimension: MinimalFieldMetrics.rowIconGap,
                ),
              ],
              // Each pill says the label; the words drawn are silent, as the
              // boxed field's are, so it is heard once.
              Expanded(
                child: ExcludeSemantics(
                  child: minimalCapLabel(
                    // In the row's own ink, as a switch row's or a check row's
                    // label: muted, it read as off while the row was live.
                    Text(
                      widget.labelText,
                      style: t.body.c(t.foreground),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s12),
              // The value takes what its pills need (up to 240, and never past
              // two thirds of a narrow row; then they wrap) and the label every
              // pixel left, so a short value never leaves the label wrapping
              // beside empty room.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: box.maxWidth.isFinite
                      ? (box.maxWidth * 2 / 3).clamp(0.0, 240.0)
                      : 240,
                ),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: MinimalChromeMetrics.iconGap,
                  children: [
                    if (widget.mode != MinimalDatePickerMode.time)
                      pill(
                        value == null ? null : _dateText(value),
                        MinimalDatePickerMode.date,
                      ),
                    if (widget.mode != MinimalDatePickerMode.date)
                      pill(
                        value == null ? null : _timeText(value),
                        MinimalDatePickerMode.time,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // A form row spans its column at every width, as a select and a text
    // field do, so a form's rows end on one edge.
    return enabled
        ? row
        // Dimmed, the row says so to a screen reader too: its label is
        // an inactive control's, not text the page asks anyone to read.
        : Semantics(container: true, enabled: false, child: row);
  }

  // The label over a box per value, as a text field stands, the boxes
  // taking the text field's height, rim and corners: a date picker in a
  // form of boxed fields reads as one of them. Each box opens its picker as
  // a compact pill does.
  Widget _field(BuildContext context) {
    final t = context.minimalTheme;
    final value = widget.value;
    final enabled = widget.onChanged != null;
    // In error (its own, or a form field's round it) the boxes' rims take
    // the danger colour, as a text field's does.
    final wrong = _wrong(context);
    final height = minimalGrownHeight(
      context,
      t.density.height(MinimalChromeMetrics.control),
    );
    final so = RawStyleOf([
      widget.style,
      t.components.datePicker,
      t.components.textField,
    ], minimalStates(enabled: enabled, error: wrong));
    final shape = so.outline(t, RawCorner.small);
    Widget box(String? text, MinimalDatePickerMode mode) {
      final unset = text == null;
      final first =
          mode == MinimalDatePickerMode.date ||
          widget.mode == MinimalDatePickerMode.time;
      final label =
          '${widget.labelText}, '
          '${mode == MinimalDatePickerMode.time ? MinimalLocalizations.of(context).time : MinimalLocalizations.of(context).date}';
      final face = Container(
        constraints: so.boxConstraints(BoxConstraints(minHeight: height)),
        padding:
            so.paddingIn(context) ??
            t.density.padding(
              const EdgeInsets.symmetric(horizontal: MinimalFieldMetrics.inset),
            ),
        decoration: minimalFrame(
          shape,
          fill: so.backgroundColor ?? (enabled ? t.card : t.sunken),
          side: so.borderSide(wrong ? t.destructive : t.border, t.borderWidth),
          shadows: so.lift(t, null),
        ),
        child: Row(
          children: [
            Expanded(
              child: minimalCapLabel(
                Text(
                  text ??
                      widget.hintText ??
                      MinimalLocalizations.of(context).choose,
                  // A boxed field's words, as a text field's beside it: the
                  // sans (the mono set "Nov 18, 2026" with its comma in a
                  // cell of its own); unset, in the quiet ink, as a hint.
                  style: so.text(
                    t.body,
                    so.foregroundColor ??
                        (enabled && !unset ? t.foreground : t.mutedForeground),
                  ),
                ),
              ),
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            MinimalGlyph(
              mode == MinimalDatePickerMode.time
                  ? RawGlyph.clock
                  : RawGlyph.calendar,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: so.iconColor ?? t.mutedForeground,
            ),
          ],
        ),
      );
      return enabled
          ? Builder(
              builder: (boxContext) => MinimalPressable(
                focusNode: first ? widget.focusNode : null,
                onPressed: () => _open(mode, boxContext),
                shape: shape,
                style: so.press,
                invalid: wrong,
                semanticLabel: label,
                child: face,
              ),
            )
          : Semantics(
              container: true,
              button: true,
              enabled: false,
              label: label,
              child: face,
            );
    }

    final date = widget.mode != MinimalDatePickerMode.time;
    final time = widget.mode != MinimalDatePickerMode.date;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The boxes carry the name to a screen reader: the label is read
        // once, with each box's value.
        ExcludeSemantics(
          child: Text(
            widget.labelText,
            style: t.caption.medium.c(t.foreground),
          ),
        ),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (date)
              Expanded(
                flex: 3,
                child: box(
                  value == null ? null : _dateText(value),
                  MinimalDatePickerMode.date,
                ),
              ),
            if (date && time)
              const SizedBox.square(dimension: MinimalSpacing.s8),
            if (time)
              Expanded(
                flex: 2,
                child: box(
                  value == null ? null : _timeText(value),
                  MinimalDatePickerMode.time,
                ),
              ),
          ],
        ),
      ],
    );
  }

  int _daysIn(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

  /// Where the keyboard starts in the shown month: the choice, today, or
  /// the 1st.
  int _cursorDay() {
    final days = _daysIn(_month);
    final cursor = _cursor;
    if (cursor != null) return cursor.clamp(1, days);
    bool shown(DateTime? d) =>
        d != null && d.year == _month.year && d.month == _month.month;
    final value = widget.value;
    if (value != null && shown(value)) return value.day;
    final today = widget.currentDate;
    if (today != null && shown(today)) return today.day;
    return 1;
  }

  DateTime _dayAt(int n) {
    final at = _seed;
    return at.isUtc
        ? DateTime.utc(_month.year, _month.month, n, at.hour, at.minute)
        : DateTime(_month.year, _month.month, n, at.hour, at.minute);
  }

  /// Whether [day] can be chosen: the picker is live and the day touches
  /// the allowed range.
  bool _isOpen(DateTime day) {
    final min = widget.firstDate;
    final max = widget.lastDate;
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
    return widget.onChanged != null &&
        !(min != null && min.isAfter(end)) &&
        !(max != null && max.isBefore(start));
  }

  void _stepMonth(int delta, {int? cursor}) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    _cursor = cursor;
  });

  /// Moves the keyboard's day to [target], a day number of the shown month
  /// that may run past either end: the month steps to follow it.
  void _moveCursor(int target) {
    final days = _daysIn(_month);
    if (target < 1) {
      final previous = DateTime(_month.year, _month.month - 1);
      _stepMonth(-1, cursor: _daysIn(previous) + target);
    } else if (target > days) {
      _stepMonth(1, cursor: target - days);
    } else {
      setState(() => _cursor = target);
    }
  }

  KeyEventResult _onGridKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final cursor = _cursorDay();
    final ahead = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final step = switch (key) {
      LogicalKeyboardKey.arrowLeft => -ahead,
      LogicalKeyboardKey.arrowRight => ahead,
      LogicalKeyboardKey.arrowUp => -7,
      LogicalKeyboardKey.arrowDown => 7,
      _ => null,
    };
    if (step != null) {
      _moveCursor(cursor + step);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.pageDown) {
      final delta = key == LogicalKeyboardKey.pageUp ? -1 : 1;
      final month = DateTime(_month.year, _month.month + delta);
      _stepMonth(delta, cursor: cursor.clamp(1, _daysIn(month)));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      final day = _dayAt(cursor);
      if (_isOpen(day)) _change(day);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _calendar(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = widget.onChanged != null;
    final days = _daysIn(_month);
    final words = MinimalLocalizations.of(context);
    // The week starts on the locale's day, as every Minimal calendar's does.
    final firstDay = words.firstDayOfWeek;
    final lead = (DateTime(_month.year, _month.month).weekday - firstDay) % 7;
    final rows = ((days + lead) / 7).ceil();
    final today = widget.currentDate;
    // The keyboard's day wears the focus ring while the grid holds
    // keyboard focus.
    final cursor = _gridShown.value ? _cursorDay() : null;

    Widget cell(int n) {
      final day = _dayAt(n);
      final open = _isOpen(day);
      final value = widget.value;
      final selected = value != null && _sameDay(day, value);
      final isToday = today != null && _sameDay(day, today);
      final ink = selected
          ? t.primaryForeground
          : open
          ? t.foreground
          : t.textTertiary;
      final cell = MinimalShapes.inset(t.shapes.small, 1);
      return SizedBox(
        height: _DateMetrics.dayOf(context),
        child: Center(
          // One keyboard stop for the whole grid: the days are reached by
          // the arrow keys, not by Tab, and say no focus of their own (on
          // the web a day that says it is a Tab stop of the browser's).
          child: MinimalPressable(
            focusable: false,
            onPressed: open
                ? () {
                    setState(() => _cursor = n);
                    _change(day);
                  }
                : null,
            enabled: open,
            selected: selected,
            shape: cell,
            semanticLabel: isToday
                ? '${words.fullDate(day)}, ${words.relativeDay(0)}'
                : words.fullDate(day),
            child: Container(
              width: _DateMetrics.dayMark,
              height: _DateMetrics.dayMark,
              alignment: Alignment.center,
              decoration: minimalFrame(cell, fill: selected ? t.primary : null),
              foregroundDecoration: n == cursor
                  ? minimalRingFrame(
                      cell,
                      ring: t.ring,
                      gapColor: minimalBackgroundColor(context),
                      width: t.focusWidth,
                    )
                  : null,
              child: ExcludeSemantics(
                child: minimalTodayMark(
                  today: isToday,
                  color: ink,
                  figure: Text(
                    words.digits(n),
                    style: (selected ? t.monoValue.medium : t.monoValue).c(ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A day slot's band, so the small month buttons keep their whole
        // target and the row lines up with the weeks under it. At large text
        // a long month takes a second line rather than lose its year.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: _DateMetrics.dayOf(context)),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    MinimalLocalizations.of(context).monthYear(_month),
                    style: t.body.semibold,
                  ),
                ),
              ),
              MinimalTapAlignment(
                // On the end keyline: the target grows toward the start.
                alignment: AlignmentDirectional.centerEnd,
                child: MinimalIconButton(
                  const MinimalGlyph(RawGlyph.chevronStart),
                  semanticLabel: MinimalLocalizations.of(context).previousMonth,
                  size: MinimalButtonSize.small,
                  onPressed: enabled ? () => _stepMonth(-1) : null,
                ),
              ),
              SizedBox.square(dimension: minimalArrowGap(context)),
              MinimalTapAlignment(
                // On the end keyline: the target grows toward the start.
                alignment: AlignmentDirectional.centerEnd,
                child: MinimalIconButton(
                  const MinimalGlyph(RawGlyph.chevronEnd),
                  semanticLabel: MinimalLocalizations.of(context).nextMonth,
                  size: MinimalButtonSize.small,
                  onPressed: enabled ? () => _stepMonth(1) : null,
                ),
              ),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    words.weekdaysShort[(firstDay - 1 + i) % 7],
                    textAlign: TextAlign.center,
                    style: t.mono
                        .copyWith(fontSize: _DateMetrics.weekdayType)
                        .c(t.mutedForeground),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox.square(dimension: MinimalSpacing.s4),
        Focus(
          focusNode: _grid,
          autofocus: widget.autofocus && enabled,
          canRequestFocus: enabled,
          includeSemantics: false,
          onKeyEvent: _onGridKey,
          onFocusChange: _gridShown.onFocusChange,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var row = 0; row < rows; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final n = row * 7 + col - lead + 1;
                            if (n < 1 || n > days) {
                              return SizedBox(
                                height: _DateMetrics.dayOf(context),
                              );
                            }
                            return cell(n);
                          },
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timeColumns({bool fill = false}) {
    final value = _seed;
    final minutes = <int>{
      for (var m = 0; m < 60; m += _DateMetrics.minuteStep) m,
      value.minute,
    }.toList()..sort();
    final words = MinimalLocalizations.of(context);
    // The figures in the reader's digits (Arabic-Indic in Arabic), as
    // Material's time picker sets its hours.
    String hourText(int h) => widget.use24HourFormat
        ? words.digits(h, width: 2)
        : '${words.digits(h % 12 == 0 ? 12 : h % 12)} '
              '${h < 12 ? words.anteMeridiem : words.postMeridiem}';
    DateTime at(int hour, int minute) => value.isUtc
        ? DateTime.utc(value.year, value.month, value.day, hour, minute)
        : DateTime(value.year, value.month, value.day, hour, minute);
    // Hour then minute in every language, as the time itself prints.
    final columns = Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _TimeColumn(
            label: words.hour,
            values: List<int>.generate(24, (h) => h),
            selected: value.hour,
            text: hourText,
            onChanged: widget.onChanged == null
                ? null
                : (h) => _change(at(h, value.minute)),
          ),
        ),
        const SizedBox.square(dimension: MinimalSpacing.s8),
        Expanded(
          child: _TimeColumn(
            label: words.minute,
            values: minutes,
            selected: value.minute,
            text: (m) => words.digits(m, width: 2),
            onChanged: widget.onChanged == null
                ? null
                : (m) => _change(at(value.hour, m)),
          ),
        ),
      ],
    );
    if (fill) return columns;
    // At most a wheel's measure, on the start edge where every part of the
    // page stands, not centred in what is left of the slot.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _DateMetrics.timeWidth),
        child: columns,
      ),
    );
  }
}

/// One scrolling column of the time picker: a small uppercase head centred
/// over five 32 px mono items in view, the chosen one in an colour hairline at
/// medium weight and scrolled to the middle when the column opens. The
/// column loops, as a clock face does (minute 55 stands over 00, hour 23
/// over 00), so both columns are full whatever the time.
class _TimeColumn extends StatefulWidget {
  const _TimeColumn({
    required this.label,
    required this.values,
    required this.selected,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final List<int> values;
  final int selected;
  final String Function(int) text;
  final ValueChanged<int>? onChanged;

  @override
  State<_TimeColumn> createState() => _TimeColumnState();
}

class _TimeColumnState extends State<_TimeColumn> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  /// How many times the values repeat down the column: enough that no
  /// scroll reaches either end, so it reads as a loop.
  static const int _laps = 200;

  /// The rows above the middle one in view.
  static const int _above = _DateMetrics.timeVisible ~/ 2;

  /// The index in [_TimeColumn.values] of the selected value, or of the
  /// nearest one the column lists.
  int get _selectedIndex {
    final values = widget.values;
    final index = values.indexOf(widget.selected);
    if (index >= 0) return index;
    var best = 0;
    for (var i = 1; i < values.length; i++) {
      if ((values[i] - widget.selected).abs() <
          (values[best] - widget.selected).abs()) {
        best = i;
      }
    }
    return best;
  }

  /// The offset that stands the selected value on the middle row: its copy
  /// in the middle lap, or with [near] the copy nearest that offset, so a
  /// pick glides the short way round.
  double _centred({double? near}) {
    final n = widget.values.length;
    const item = _DateMetrics.timeItem;
    final middle = near == null
        ? _laps ~/ 2 * n
        : (near / item).round() + _above;
    final row = middle - (middle - _selectedIndex + n ~/ 2) % n + n ~/ 2;
    return (row - _above) * item;
  }

  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _centred(),
  );

  @override
  void didUpdateWidget(_TimeColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected || !_scroll.hasClients) return;
    // A picked value glides to the middle row, so the pair stays one band.
    final target = _centred(near: _scroll.offset);
    if (context.minimalStill) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: MinimalMotion.of(context).fast,
        curve: MinimalMotion.of(context).curve,
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _focus = false;

  /// The value [by] rows from the selected one, round the loop.
  int _stepped(int by) {
    final values = widget.values;
    final n = values.length;
    return values[((_selectedIndex + by) % n + n) % n];
  }

  void _step(int by) => widget.onChanged?.call(_stepped(by));

  // The wheel takes the tap and picks the row under it.
  void _tapAt(Offset at) {
    final values = widget.values;
    final row = ((_scroll.offset + at.dy) / _DateMetrics.timeItem).floor();
    widget.onChanged?.call(values[row % values.length]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = widget.onChanged;
    final cell = MinimalShapes.inset(t.shapes.small, 1);
    final text = widget.text;
    final list = SizedBox(
      height: _DateMetrics.timeItem * _DateMetrics.timeVisible,
      child: ListView.builder(
        controller: _scroll,
        itemExtent: _DateMetrics.timeItem,
        itemCount: widget.values.length * _laps,
        itemBuilder: (context, i) {
          final v = widget.values[i % widget.values.length];
          final selected = v == widget.selected;
          return Container(
            alignment: Alignment.center,
            // The picked value says so in ink, as a chosen chip does: its
            // hairline and figure in the ink, the figure at medium weight,
            // the rest muted. No wash, and no second accent slab beside the
            // calendar's. The keyboard's ring stands round it.
            decoration: minimalFrame(
              cell,
              side: selected
                  ? minimalLineSide(t.foreground, t.borderWidth)
                  : BorderSide.none,
            ),
            foregroundDecoration: selected && _focus
                ? minimalRingFrame(
                    cell,
                    ring: t.ring,
                    gapColor: minimalBackgroundColor(context),
                    width: t.focusWidth,
                  )
                : null,
            child: Text(
              text(v),
              style: selected
                  ? t.monoValue.medium.c(t.foreground)
                  : t.monoValue.c(t.mutedForeground),
              // A time reads left to right in every language, its period
              // after the hour (5 AM, never AM 5).
              textDirection: TextDirection.ltr,
            ),
          );
        },
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
          child: ExcludeSemantics(
            child: Text(
              upperCaseFor(widget.label, Localizations.maybeLocaleOf(context)),
              style: t.label,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        // The column is one control: a tap picks the row under it, the
        // arrow keys step it, and a screen reader adjusts it.
        Semantics(
          label: widget.label,
          container: true,
          enabled: onChanged != null,
          value: text(widget.selected),
          increasedValue: onChanged == null ? null : text(_stepped(1)),
          decreasedValue: onChanged == null ? null : text(_stepped(-1)),
          onIncrease: onChanged == null ? null : () => _step(1),
          onDecrease: onChanged == null ? null : () => _step(-1),
          child: ExcludeSemantics(
            child: FocusableActionDetector(
              enabled: onChanged != null,
              mouseCursor: onChanged == null
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              onFocusChange: _shown.onFocusChange,
              shortcuts: const <ShortcutActivator, Intent>{
                SingleActivator(LogicalKeyboardKey.arrowDown): _WheelStep(1),
                SingleActivator(LogicalKeyboardKey.arrowUp): _WheelStep(-1),
              },
              actions: <Type, Action<Intent>>{
                _WheelStep: CallbackAction<_WheelStep>(
                  onInvoke: (intent) {
                    _step(intent.by);
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: onChanged == null
                    ? null
                    : (d) => _tapAt(d.localPosition),
                child: list,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A day and a time typed in one box, as a text field stands beside it:
/// the date's figures, then the clock's, each a stop the arrow keys step;
/// the box's calendar button opens the month and the time in a popover
/// (in a sheet on a phone's width), where OK sets both at once and Cancel
/// or Escape leaves the value as it was. For a form of rows, or a choice
/// made with the pointer alone, [MinimalDatePicker] stays the picker.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the clock the panel offers before one is set
/// (null leaves it to be typed). Minimal prints the 24-hour clock unless
/// [use24HourFormat] is false.
///
/// ```dart
/// MinimalDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class MinimalDateTimePicker extends StatefulWidget {
  /// A date-time box showing [value].
  const MinimalDateTimePicker({
    super.key,
    required this.labelText,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectable,
    this.use24HourFormat = true,
    this.autofocus = false,
    this.style,
  });

  /// What it sets, over the box.
  final String labelText;

  /// The moment; null while a figure is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null when a figure is cleared.
  /// Null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The clock the panel offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// Help under the box.
  final String? helperText;

  /// What is wrong, under the box in the destructive colour; its rim turns
  /// destructive too.
  final String? errorText;

  /// The day the calendar marks as today; none when null.
  final DateTime? currentDate;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// Whether it prints the 24-hour clock.
  final bool use24HourFormat;

  /// Whether it takes the focus as it first shows, on its first figure.
  final bool autofocus;

  /// The box's style, over `components.textField`, for its state
  /// (`focused`, `error`, `disabled`): `fill`, `side`, `shape`,
  /// `borderRadius` and `corners` the box, `padding` its space,
  /// `minimumSize` its height, `textStyle` the figures and `iconColor` the
  /// clock's glyph. The calendar and its buttons keep the look's own.
  final MinimalStyle? style;

  @override
  State<MinimalDateTimePicker> createState() => _MinimalDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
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
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        FlagProperty(
          'use24HourFormat',
          value: use24HourFormat,
          ifFalse: 'use24HourFormat: false',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalDateTimePickerState extends State<MinimalDateTimePicker> {
  final _box = GlobalKey();
  bool _open = false;

  // The figures in a text field's box: its height, rim and corners, the
  // focus edge over the rim; the figure the keys are on marked as selected
  // text is. [trailing] at the box's end.
  ({
    RawDateFieldFrameBuilder frame,
    RawDateLiteralBuilder literal,
    RawDateSegmentBuilder segment,
  })
  _boxed(
    BuildContext context, {
    required bool enabled,
    Key? key,
    required Widget trailing,
  }) {
    final t = context.minimalTheme;
    final rest = RawStyleOf([widget.style, t.components.textField], const {});
    final figures = t.body
        .merge(rest.textStyle)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return (
      frame: (context, states, segments) {
        final focused = enabled && states.contains(WidgetState.focused);
        final wrong =
            widget.errorText != null ||
            states.contains(WidgetState.error) ||
            MinimalFieldErrorScope.of(context);
        final so = RawStyleOf([
          widget.style,
          t.components.textField,
        ], minimalStates(enabled: enabled, focused: focused, error: wrong));
        final shape = so.outline(t, RawCorner.small);
        final height = minimalGrownHeight(
          context,
          t.density.height(MinimalChromeMetrics.control),
        );
        return MinimalAnimatedBox(
          key: key,
          constraints: so.boxConstraints(BoxConstraints(minHeight: height)),
          padding:
              so.paddingIn(context) ??
              EdgeInsetsDirectional.only(
                start: t.density
                    .padding(
                      const EdgeInsets.only(left: MinimalFieldMetrics.inset),
                    )
                    .left,
                end: MinimalSpacing.s2,
              ),
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? (enabled ? t.card : t.sunken),
            side: so.borderSide(
              wrong
                  ? t.destructive
                  : focused
                  ? t.ring
                  : t.border,
              t.borderWidth,
            ),
            shadows: so.lift(t, null),
          ),
          foregroundDecoration: minimalFocusEdge(
            t,
            shown: focused,
            invalid: wrong,
            shape: shape,
          ),
          builder: (context, _) => Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: segments,
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s4),
              minimalInlineTargets(
                context,
                height: height - 2 * t.borderWidth,
                trailing,
              ),
            ],
          ),
        );
      },
      literal: (context, literal) =>
          Text(literal, style: figures.c(t.mutedForeground)),
      segment: (context, segment) {
        final on = enabled && segment.states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: t.shapes.mark,
            color: on ? minimalSelectionColor(t) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: minimalCapLabel(
              Text(
                segment.text,
                style: figures.c(
                  !enabled || segment.isPlaceholder
                      ? t.mutedForeground
                      : t.foreground,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // The month, the clock, and Cancel and OK under them ([actions] false in
  // a sheet, whose header holds them): one draft, set at once.
  Widget _panel(
    BuildContext context, {
    required VoidCallback close,
    bool actions = true,
    ValueChanged<RawDateTimePickerDetails>? onBuilt,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final t = context.minimalTheme;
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
        onBuilt?.call(picker);
        final time = _boxed(
          context,
          enabled: true,
          trailing: SizedBox.square(
            dimension: MinimalChromeMetrics.controlSm,
            child: MinimalGlyph(
              RawGlyph.clock,
              size: MinimalIconSize.i16,
              color: t.mutedForeground,
            ),
          ),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MinimalDatePicker(
              labelText: words.datePickerHelpText,
              value: picker.calendar.selectedDate,
              mode: MinimalDatePickerMode.date,
              presentation: MinimalDatePickerPresentation.inline,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              currentDate: widget.currentDate,
              autofocus: true,
              onChanged: picker.calendar.select,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Container(height: t.hairline, color: t.border),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            RawTimeField(
              value: picker.time,
              onChanged: picker.onTimeChanged,
              onEditingComplete: picker.commit,
              alwaysUse24HourFormat: widget.use24HourFormat ? true : null,
              semanticLabel: words.timePickerInputHelpText,
              frameBuilder: time.frame,
              literalBuilder: time.literal,
              segmentBuilder: time.segment,
            ),
            if (actions) ...[
              const SizedBox.square(dimension: MinimalSpacing.s12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: MinimalSpacing.s8,
                runSpacing: MinimalSpacing.s8,
                children: [
                  MinimalButton(
                    variant: MinimalButtonVariant.secondary,
                    size: MinimalButtonSize.small,
                    onPressed: picker.cancel,
                    child: Text(words.cancelButtonLabel),
                  ),
                  MinimalButton(
                    size: MinimalButtonSize.small,
                    onPressed: picker.commit,
                    child: Text(words.okButtonLabel),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _toggle() async {
    if (_open) return;
    setState(() => _open = true);
    if (!MinimalLayout.isCompact(context)) {
      final box = _box.currentContext!.findRenderObject()! as RenderBox;
      await MinimalMenu.popover<void>(
        context,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: widget.labelText,
        width: _DateMetrics.calendarWidthOf(context),
        builder: (popoverContext) => Padding(
          padding: const EdgeInsets.all(_DateMetrics.popoverPad),
          child: _panel(
            popoverContext,
            close: () => Navigator.of(popoverContext).pop(),
          ),
        ),
      );
    } else {
      // On a phone the month rises in the sheet, its header's Cancel and
      // Done the panel's, as the date picker's sheet holds them.
      RawDateTimePickerDetails? latest;
      await showMinimalBottomSheet<void>(
        context,
        title: Text(widget.labelText),
        leading: MinimalSheetAction.cancel(
          Text(MinimalLocalizations.of(context).cancel),
        ),
        trailing: MinimalSheetAction(
          Text(MinimalLocalizations.of(context).done),
          isDefaultAction: true,
          onPressed: () => latest?.commit?.call(),
        ),
        builder: (sheetContext) => _panel(
          sheetContext,
          actions: false,
          close: () => Navigator.of(sheetContext, rootNavigator: true).pop(),
          onBuilt: (picker) => latest = picker,
        ),
      );
    }
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final t = context.minimalTheme;
    final enabled = widget.onChanged != null;
    final so = RawStyleOf([widget.style, t.components.textField], const {});
    final line = _boxed(
      context,
      enabled: enabled,
      key: _box,
      trailing: MinimalIconButton(
        MinimalGlyph(
          RawGlyph.calendar,
          size: MinimalIconSize.i16,
          color: so.iconColor,
        ),
        variant: MinimalIconButtonVariant.ghost,
        size: MinimalButtonSize.small,
        semanticLabel: words.datePickerHelpText,
        selected: enabled ? _open : null,
        onPressed: enabled ? _toggle : null,
      ),
    );
    return MinimalFormField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      group: true,
      child: RawDateTimeField(
        value: widget.value,
        onChanged: widget.onChanged,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        alwaysUse24HourFormat: widget.use24HourFormat ? true : null,
        semanticLabel: widget.labelText,
        autofocus: widget.autofocus,
        frameBuilder: line.frame,
        literalBuilder: line.literal,
        segmentBuilder: line.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: MinimalSpacing.s4,
        separatorBuilder: (context) =>
            const SizedBox.square(dimension: MinimalSpacing.s12),
      ),
    );
  }
}

/// A wheel's step by [by] rows.
class _WheelStep extends Intent {
  const _WheelStep(this.by);

  final int by;
}
