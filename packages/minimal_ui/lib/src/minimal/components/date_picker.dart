/// Pickers for a date and a time.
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

/// What a [MinimalDatePicker] is for.
enum MinimalDatePickerMode {
  /// A date.
  date,

  /// A time.
  time,

  /// A date and a time.
  dateAndTime,
}

/// How a [MinimalDatePicker] stands in the page.
enum MinimalDatePickerPresentation {
  /// A form row that opens the picker, for a form of rows.
  compact,

  /// A box with the label above it that opens the picker, for a form of text
  /// fields. A date and a time stand in two boxes.
  field,

  /// The calendar itself, with the time below it for
  /// [MinimalDatePickerMode.dateAndTime].
  inline,

  /// Columns with the hours and minutes, whatever the [MinimalDatePickerMode].
  wheel,
}

/// A form row that shows a date, a time or both, and opens a picker for each.
/// [presentation] can also make it a boxed field, or put the calendar in the
/// page.
///
/// On a phone, or with [confirmSelection], the picker is a sheet and the choice
/// counts after Done. Elsewhere it is a popover and counts at once.
///
/// ```dart
/// MinimalDatePicker(labelText: 'Reminder', value: remindAt, mode: MinimalDatePickerMode.time, onChanged: setRemindAt)
/// ```
class MinimalDatePicker extends StatefulWidget {
  /// A picker labelled [labelText], at [value].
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
    this.selectable,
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

  /// The label. A calendar or time columns in the page don't show it.
  final String labelText;

  /// Its style, over [MinimalComponentThemes.datePicker]; a boxed field also
  /// takes what [MinimalComponentThemes.textField] sets. The calendar and the
  /// time columns don't use it.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the value is wrong: the border is red, without an error text.
  final bool invalid;

  /// The date and time; null shows [hintText].
  final DateTime? value;

  /// Shown while [value] is null; [MinimalLocalizations.choose] when null.
  final String? hintText;

  /// Called with the new date and time; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// Whether it is for a date, a time or both.
  final MinimalDatePickerMode mode;

  /// How it stands in the page.
  final MinimalDatePickerPresentation presentation;

  /// The earliest date and time; an earlier choice becomes this one.
  final DateTime? firstDate;

  /// The latest date and time; a later choice becomes this one.
  final DateTime? lastDate;

  /// Which days between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// Whether it shows 24 hours instead of AM and PM.
  final bool use24HourFormat;

  /// Whether the choice has to be confirmed with Done. On a phone it always
  /// has.
  final bool confirmSelection;

  /// The day marked as today; null marks none.
  final DateTime? currentDate;

  /// An icon before the label, only in a
  /// [MinimalDatePickerPresentation.compact] row.
  final Widget? icon;

  /// Whether the calendar takes the focus when it first appears, with
  /// [MinimalDatePickerPresentation.inline].
  final bool autofocus;

  /// The focus node of the first value; null creates one. A calendar or time
  /// columns in the page don't use it.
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
        ObjectFlagProperty<bool Function(DateTime day)>.has(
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

/// Sizes of the calendar and the time columns.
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

  /// The day the arrow keys are on; null starts at the chosen day.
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

  /// The date and time it starts from: the value, else [currentDate], else now.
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

  /// The picker for [mode] in the popover or the sheet.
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
    selectable: widget.selectable,
    use24HourFormat: widget.use24HourFormat,
    currentDate: widget.currentDate,
    autofocus: mode != MinimalDatePickerMode.time,
    onChanged: onChanged,
  );

  // What is open: the calendar or the time.
  MinimalDatePickerMode? _opened;

  Future<void> _open(MinimalDatePickerMode mode, BuildContext anchor) async {
    if (widget.onChanged == null) return;
    setState(() => _opened = mode);
    await _choose(mode, anchor);
    if (mounted) setState(() => _opened = null);
  }

  Future<void> _choose(MinimalDatePickerMode mode, BuildContext anchor) async {
    // An unset picker opens with nothing chosen: today is marked as today,
    // and Done with no day picked leaves the value unset.
    final value = widget.value;
    DateTime? draft = value == null ? null : _clamp(value);
    // On a phone's width the anchored calendar would stand over the fields
    // under its pill: the picker rises in the sheet, as with
    // confirmSelection.
    if (!widget.confirmSelection && !MinimalLayout.isCompact(context)) {
      final box = anchor.findRenderObject()! as RenderBox;
      await minimalPopover<void>(
        context,
        opener: anchor,
        isWhole: true,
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
    final result = await minimalFocusBack(
      anchor,
      () => showMinimalBottomSheet<DateTime>(
        context,
        title: Text(widget.labelText),
        leading: MinimalSheetAction.cancel(
          Text(MinimalLocalizations.of(context).cancel),
        ),
        trailing: MinimalSheetAction(
          Text(MinimalLocalizations.of(context).done),
          isDefaultAction: true,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(draft),
        ),
        builder: (_) => StatefulBuilder(
          builder: (context, update) => _InSheet(
            child: _panel(mode, draft, (v) => update(() => draft = v)),
          ),
        ),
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
      // In a sheet, whose width they share, not held to a control's.
      MinimalDatePickerPresentation.wheel =>
        _InSheet.of(context) ? _timeColumns() : _disabledAware(_timeColumns()),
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
                  builder: (pillContext) => RawOpener(
                    isOpen: _opened == mode,
                    child: MinimalPressable(
                      focusNode: first ? widget.focusNode : null,
                      onPressed: () => _open(mode, pillContext),
                      shape: pillShape,
                      style: so.press,
                      invalid: wrong,
                      outset: EdgeInsets.symmetric(vertical: -inset),
                      semanticLabel: label,
                      child: slot,
                    ),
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
              builder: (boxContext) => RawOpener(
                isOpen: _opened == mode,
                child: MinimalPressable(
                  focusNode: first ? widget.focusNode : null,
                  onPressed: () => _open(mode, boxContext),
                  shape: shape,
                  style: so.press,
                  invalid: wrong,
                  semanticLabel: label,
                  child: face,
                ),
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

  /// The day the arrow keys start from.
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

  /// Whether [day] can be chosen.
  bool _isOpen(DateTime day) {
    final min = widget.firstDate;
    final max = widget.lastDate;
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
    return widget.onChanged != null &&
        !(min != null && min.isAfter(end)) &&
        !(max != null && max.isBefore(start)) &&
        (widget.selectable?.call(start) ?? true);
  }

  void _stepMonth(int delta, {int? cursor}) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    _cursor = cursor;
  });

  /// Moves to the day [target], in the next or previous month when it is
  /// outside this one.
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
      if (event is KeyDownEvent && _isOpen(day)) _change(day);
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
    // In a sheet they share its width, as its other parts do.
    if (fill || _InSheet.of(context)) return columns;
    // At most a wheel's measure, on the start edge where every part of the
    // page stands, not centred in what is left of the slot; as high as the
    // columns are, also in a sheet that has more room to give.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _DateMetrics.timeWidth),
        child: columns,
      ),
    );
  }
}

// Says that a picker stands in the sheet it opened.
class _InSheet extends InheritedWidget {
  const _InSheet({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InSheet>() != null;

  @override
  bool updateShouldNotify(_InSheet oldWidget) => false;
}

/// A column with the hours or the minutes, which starts again after the last
/// one.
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

  /// How often the values repeat, so that no scroll reaches an end.
  static const int _laps = 200;

  /// The rows above the middle one.
  static const int _above = _DateMetrics.timeVisible ~/ 2;

  /// The index of the selected value, or of the nearest one.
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

  /// The scroll offset that puts the selected value in the middle, near [near]
  /// when it is given.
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

  /// The value [by] rows after the selected one.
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

/// A field for a date and a time, which can be typed or chosen from a calendar.
/// For a form of rows, or when nothing should be typed, use a
/// [MinimalDatePicker].
///
/// ```dart
/// MinimalDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class MinimalDateTimePicker extends StatefulWidget {
  /// A field labelled [labelText], at [value].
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

  /// The label above it.
  final String labelText;

  /// The date and time; null while a part of it is empty.
  final DateTime? value;

  /// Called with the new date and time, or with null when a field is cleared;
  /// null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time the calendar offers while [value] is null; null leaves it empty.
  final RawTimeOfDay? initialTime;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; the border turns red.
  final String? errorText;

  /// The day marked as today; null marks none.
  final DateTime? currentDate;

  /// Which days between [firstDate] and [lastDate] can be chosen in the
  /// calendar; null for all. A typed date isn't checked.
  final bool Function(DateTime day)? selectable;

  /// Whether it shows 24 hours instead of AM and PM.
  final bool use24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.textField]. The calendar doesn't
  /// use it.
  ///
  /// Doesn't use `foregroundColor`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`. Also uses `iconColor`.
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
  // The button that opens the panel.
  final _button = GlobalKey();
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
              selectable: widget.selectable,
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
      await minimalPopover<void>(
        context,
        opener: _button.currentContext,
        isWhole: true,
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
      await minimalFocusBack(
        _button.currentContext!,
        () => showMinimalBottomSheet<void>(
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
      trailing: RawOpener(
        isOpen: _open,
        child: MinimalIconButton(
          key: _button,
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

/// A step of [by] rows in a time column.
class _WheelStep extends Intent {
  const _WheelStep(this.by);

  final int by;
}
