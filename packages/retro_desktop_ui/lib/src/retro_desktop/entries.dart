import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'behavior.dart';
import 'acts.dart' show RetroDesktopButton;
import 'component_themes.dart';
import 'controls.dart';
import 'editing.dart';
import 'format.dart';

import 'glyphs.dart';
import 'parts/face.dart';
import 'localizations.dart';
import 'parts/layout.dart';
import 'pickers.dart'
    show
        RetroDesktopTime,
        showRetroDesktopDatePicker,
        showRetroDesktopTimePicker;
import 'pickers_more.dart' show RetroDesktopDateRangePicker;
import 'pixels.dart';
import 'press.dart';
import 'raised.dart';
import 'theme.dart';
import 'shapes.dart';
import 'parts/caps.dart';
import 'parts/common.dart' show retroDesktopEntryHeight;
import 'parts/field_hooks.dart';
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/words.dart';
import 'parts/face_bounds.dart';
import 'parts/named_ranges.dart';

Widget _labelled(
  BuildContext context,
  Widget child, {
  Widget? label,
  Widget? helper,
  Widget? error,
  bool group = false,
  bool said = false,
}) {
  final t = retroDesktopThemeHere(context);
  // The control keeps its focus as an error comes under it.
  final control = KeyedSubtree(key: GlobalObjectKey(context), child: child);
  return RawErrorAnnouncer(
    errorText: error == null ? null : retroDesktopPlainText(error),
    child: label == null && helper == null && error == null
        ? control
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A group of choices is titled as a list section is, as a group box's title headed its buttons; one field's
              // label is set in the reading face.
              if (label != null)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: group
                        ? RetroDesktopSpacing.s8
                        : RetroDesktopSpacing.s6,
                  ),
                  // Silent when the control says it itself (a select's button), so
                  // it is heard once.
                  child: ExcludeSemantics(
                    excluding: said,
                    child: RetroDesktopSlotText(
                      label,
                      style: group ? t.textTheme.small : t.textTheme.body,
                    ),
                  ),
                ),
              control,
              if (error != null || helper != null)
                Padding(
                  padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
                  child: retroDesktopFieldNote(
                    t,
                    error ?? helper!,
                    error: error != null,
                  ),
                ),
            ],
          ),
  );
}

/// A field for a day. Pressing it opens a calendar.
///
/// ```dart
/// RetroDesktopDateField(labelText: 'Started', hintText: 'Not yet', value: started, onChanged: (day) => setState(() => started = day))
/// ```
class RetroDesktopDateField extends StatefulWidget {
  /// A field that shows [value].
  const RetroDesktopDateField({
    super.key,
    required this.value,
    this.onChanged,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// Shown while no day is chosen; null says "Choose a date" in the app's language.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText] and before that of the [validator].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, for a field without a [labelText].
  final String? semanticLabel;

  /// The first day that can be chosen; null is 1 January 1900.
  final DateTime? firstDate;

  /// The last day that can be chosen; null is 31 December 2100.
  final DateTime? lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year. [value] is its first day.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Checks the day in a form and returns an error text, or null when it is right.
  final FormFieldValidator<DateTime>? validator;

  /// Called with the day when the form is saved.
  final FormFieldSetter<DateTime>? onSaved;

  /// When [validator] is called before the form is sent; null follows the form.
  final AutovalidateMode? autovalidateMode;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  @override
  State<RetroDesktopDateField> createState() => _DateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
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
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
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
        ObjectFlagProperty<FormFieldValidator<DateTime>>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<DateTime>>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _DateFieldState extends State<RetroDesktopDateField> {
  FocusNode? _ownFocus;
  bool _opening = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  Future<void> _open(ValueChanged<DateTime> changed) async {
    if (_opening) return;
    _opening = true;
    try {
      final day = await showRetroDesktopDatePicker(
        context,
        value: widget.value,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        unit: widget.unit,
        today: widget.currentDate,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        title: widget.labelText ?? retroDesktopPlainText(widget.label),
      );
      if (mounted && day != null) changed(day);
    } finally {
      _opening = false;
    }
  }

  @override
  // At most a field's measure, at the start of a wider room.
  Widget build(BuildContext context) => retroDesktopMeasured(_build(context));

  Widget _build(BuildContext context) {
    final validator = widget.validator;
    final changed = widget.onChanged;
    if (validator == null && widget.onSaved == null) {
      return _field(context, widget.errorText, changed);
    }
    // In a RawForm: the form's submit checks the day shown, shows its error under the box and puts the focus on the
    // first wrong field; a given errorText wins.
    return RawFormField<DateTime>(
      focusNode: _focus,
      initialValue: widget.value,
      validator: validator == null ? null : (_) => validator(widget.value),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(widget.value),
      autovalidateMode: widget.autovalidateMode,
      enabled: changed != null,
      builder: (state) => _field(
        context,
        widget.errorText ?? state.errorText,
        changed == null
            ? null
            : (day) {
                state.didChange(day);
                changed(day);
              },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<DateTime>? changed,
  ) {
    final day = widget.value;
    return _pickedField(
      context,
      focus: _focus,
      autofocus: widget.autofocus,
      shown: day == null
          ? null
          : widget.unit == RawCalendarUnit.day
          ? RetroDesktopFormat.mediumDate(context, day)
          : RawPeriodWords.of(context).dateLabel(
              day,
              unit: widget.unit,
              firstWeekday: widget.firstWeekday,
              numbersWeeks: widget.showWeekNumbers ?? true,
            ),
      hintText:
          widget.hintText ??
          retroDesktopPlainText(widget.hint) ??
          RetroDesktopLocalizations.of(context).chooseDate,
      hint: widget.hint,
      glyph: RawGlyph.calendar,
      labelText: widget.labelText,
      label: widget.label,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: errorText,
      error: widget.error,
      style: widget.style,
      onPressed: changed == null ? null : () => _open(changed),
    );
  }
}

/// The box of a date or time field, which opens a dialog. [shown] can take up to
/// [lines] lines.
Widget _pickedField(
  BuildContext context, {
  required FocusNode focus,
  required bool autofocus,
  required String? shown,
  int lines = 1,
  required String hintText,
  required Widget? hint,
  required RawGlyph glyph,
  required String? labelText,
  required Widget? label,
  required String? semanticLabel,
  required String? helperText,
  required Widget? helper,
  required String? errorText,
  required Widget? error,
  required RetroDesktopStyle? style,
  required VoidCallback? onPressed,
}) {
  final errorSaid = errorText ?? retroDesktopPlainText(error);
  final errorWords = retroDesktopTextOr(error, errorText);
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final body = t.textTheme.body;
  // As tall as a one-line text field beside it: its line and 6 above and below, and under a finger the whole reach,
  // as the field's.
  final lineHeight =
      MediaQuery.textScalerOf(context).scale(body.fontSize ?? 14) *
      (body.height ?? 1.3);
  final tall = RetroDesktopReach.padsAcross(context)
      ? math.max(lineHeight + 12, RetroDesktopReach.least(context))
      : lineHeight + 14;
  final shape = t.shapes.styled(
    t.textFieldTheme.shape?.resolve(const {}),
    t.shapes.small,
    radius: t.textFieldTheme.borderRadius?.resolve(const {}),
    corners: t.textFieldTheme.corners?.resolve(const {}),
    textDirection: Directionality.of(context),
  );
  final wrong = errorWords != null || RawInputDecorator.isErrorOf(context);
  final press = RetroDesktopPressable(
    focusNode: focus,
    autofocus: autofocus,
    label: labelText ?? retroDesktopPlainText(label) ?? semanticLabel,
    value: shown ?? hintText,
    hint: errorSaid ?? helperText ?? retroDesktopPlainText(helper),
    isError: wrong,
    focusShape: shape,
    onPressed: onPressed,
    builder: (context, states) {
      final face = retroDesktopSurface(
        states: states,
        sunken: true,
        component: t.textFieldTheme.over(
          RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(c.paper)),
        ),
        style: style,
        // Its words start where a field's do (8 in).
        padding: const EdgeInsetsDirectional.fromSTEB(
          RetroDesktopSpacing.s8,
          RetroDesktopSpacing.s6,
          RetroDesktopSpacing.s6,
          RetroDesktopSpacing.s6,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tall - 12),
          child: Row(
            children: [
              // Its capitals on the box's middle, as a text field's line.
              Expanded(
                child: RetroDesktopCaps(
                  RetroDesktopSlotText(
                    shown == null ? hint ?? Text(hintText) : Text(shown),
                    maxLines: shown == null ? 1 : lines,
                    overflow: TextOverflow.ellipsis,
                    style: shown == null
                        ? body.copyWith(color: c.textTertiary)
                        : body.copyWith(color: c.text),
                  ),
                ),
              ),
              const SizedBox(width: RetroDesktopSpacing.s8),
              RetroDesktopGlyph(
                glyph,
                size: MediaQuery.textScalerOf(context).scale(15),
                color: c.text,
              ),
            ],
          ),
        ),
      );
      return Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: retroDesktopErrorEdge(t, shape, on: wrong, child: face),
      );
    },
  );
  final above = retroDesktopTextOr(label, labelText);
  final here = retroDesktopThemeHere(context);
  final note = errorWords ?? retroDesktopTextOr(helper, helperText);
  return RawErrorAnnouncer(
    errorText: errorSaid,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The box speaks its name, so the line above it is drawn only.
        if (above != null)
          Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
            child: ExcludeSemantics(
              child: RetroDesktopSlotText(above, style: here.textTheme.body),
            ),
          ),
        press,
        // The box says it as its hint; an error without words is read itself.
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
            child: ExcludeSemantics(
              excluding: errorWords == null || errorSaid != null,
              child: retroDesktopFieldNote(
                here,
                note,
                error: errorWords != null,
              ),
            ),
          ),
      ],
    ),
  );
}

/// A field for a first and a last day. Pressing it opens a calendar.
///
/// ```dart
/// RetroDesktopDateRangeField(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (span) => setState(() => away = span))
/// ```
class RetroDesktopDateRangeField extends StatefulWidget {
  /// A field that shows [value].
  const RetroDesktopDateRangeField({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    this.onChanged,
    this.currentDate,
    this.unit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The chosen days; null or a range without an end shows [hintText].
  final RawDateRange? value;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Called with the chosen days; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, such as "Last 7 days", to choose beside the calendar.
  final List<RawNamedDateRange> namedRanges;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// Shown while no days are chosen; null says "Select range" in the app's language.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, for a field without a [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  @override
  State<RetroDesktopDateRangeField> createState() => _DateRangeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _DateRangeFieldState extends State<RetroDesktopDateRangeField> {
  FocusNode? _ownFocus;
  bool _opening = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  // The range picker in a dialog on the span shown: its first press there starts a new span, the next ends it, and
  // Choose takes it once both ends are set.
  Future<void> _open(ValueChanged<RawDateRange> changed) async {
    if (_opening) return;
    _opening = true;
    try {
      final words = RetroDesktopLocalizations.of(context);
      final raw = RawWidgetsLocalizations.of(context);
      final title =
          widget.labelText ??
          retroDesktopPlainText(widget.label) ??
          raw.dateRangePickerHelpText;
      var span = widget.value;
      final picked = await showRetroDesktopDialog<RawDateRange>(
        context,
        builder: (context) => StatefulBuilder(
          builder: (context, change) => RetroDesktopDialog(
            title: Text(title),
            // Room for the picker's two months side by side where the screen has it; a phone's takes one.
            constraints: BoxConstraints(
              maxWidth: widget.namedRanges.isEmpty
                  ? 640
                  : 640 + RetroDesktopNamedRanges.room,
            ),
            content: [
              RetroDesktopDateRangePicker(
                value: span,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                currentDate: widget.currentDate,
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
                showWeekNumbers: widget.showWeekNumbers,
                namedRanges: widget.namedRanges,
                onChanged: (next) => change(() => span = next),
              ),
            ],
            actions: [
              RetroDesktopButton(
                Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
                onPressed: () => Navigator.pop(context),
              ),
              RetroDesktopButton(
                Text(words.choose),
                isDefaultAction: true,
                onPressed: span?.end == null
                    ? null
                    : () => Navigator.pop(context, span),
              ),
            ],
          ),
        ),
      );
      if (mounted && picked != null) changed(picked);
    } finally {
      _opening = false;
    }
  }

  @override
  // At most a field's measure, at the start of a wider room.
  Widget build(BuildContext context) {
    final start = widget.value?.start;
    final end = widget.value?.end;
    final changed = widget.onChanged;
    return retroDesktopMeasured(
      _pickedField(
        context,
        focus: _focus,
        autofocus: widget.autofocus,
        shown: start == null || end == null
            ? null
            : widget.unit != RawCalendarUnit.day
            ? RawPeriodWords.of(context).rangeLabel(
                widget.value!,
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
                numbersWeeks: widget.showWeekNumbers ?? true,
              )
            : rangeWords(
                context,
                start.year == end.year
                    ? RawWidgetsLocalizations.of(context)
                          .formatShortMonthDay(start)
                    : RetroDesktopFormat.mediumDate(context, start),
                RetroDesktopFormat.mediumDate(context, end),
              ),
        lines: 4,
        hintText:
            widget.hintText ??
            retroDesktopPlainText(widget.hint) ??
            RawWidgetsLocalizations.of(context).dateRangePickerHelpText,
        hint: widget.hint,
        glyph: RawGlyph.calendar,
        labelText: widget.labelText,
        label: widget.label,
        semanticLabel: widget.semanticLabel,
        helperText: widget.helperText,
        helper: widget.helper,
        errorText: widget.errorText,
        error: widget.error,
        style: widget.style,
        onPressed: changed == null ? null : () => _open(changed),
      ),
    );
  }
}

/// A field for a time. Pressing it opens a dialog to choose it.
///
/// ```dart
/// RetroDesktopTimeField(labelText: 'Reminder', value: reminder, onChanged: (time) => setState(() => reminder = time))
/// ```
class RetroDesktopTimeField extends StatefulWidget {
  /// A field that shows [value].
  const RetroDesktopTimeField({
    super.key,
    required this.value,
    this.onChanged,
    this.use24Hour,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The chosen time; null shows [hintText].
  final RetroDesktopTime? value;

  /// Called with the chosen time; null disables it.
  final ValueChanged<RetroDesktopTime>? onChanged;

  /// Whether the time is written with 24 hours; null follows the device and the language.
  final bool? use24Hour;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// Shown while no time is chosen; null says "Choose a time" in the app's language.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText] and before that of the [validator].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, for a field without a [labelText].
  final String? semanticLabel;

  /// Checks the time in a form and returns an error text, or null when it is right.
  final FormFieldValidator<RetroDesktopTime>? validator;

  /// Called with the time when the form is saved.
  final FormFieldSetter<RetroDesktopTime>? onSaved;

  /// When [validator] is called before the form is sent; null follows the form.
  final AutovalidateMode? autovalidateMode;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  @override
  State<RetroDesktopTimeField> createState() => _TimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        StringProperty(
          'value',
          value == null
              ? null
              : '${value!.hour}:${value!.minute.toString().padLeft(2, '0')}',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RetroDesktopTime>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('use24Hour', use24Hour, defaultValue: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<FormFieldValidator<RetroDesktopTime>>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<RetroDesktopTime>>.has(
          'onSaved',
          onSaved,
        ),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _TimeFieldState extends State<RetroDesktopTimeField> {
  FocusNode? _ownFocus;
  bool _opening = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  Future<void> _open(ValueChanged<RetroDesktopTime> changed) async {
    if (_opening) return;
    _opening = true;
    try {
      final time = await showRetroDesktopTimePicker(
        context,
        value: widget.value,
        use24Hour: widget.use24Hour,
        title: widget.labelText ?? retroDesktopPlainText(widget.label),
      );
      if (mounted && time != null) changed(time);
    } finally {
      _opening = false;
    }
  }

  @override
  // At most a field's measure, at the start of a wider room.
  Widget build(BuildContext context) => retroDesktopMeasured(_build(context));

  Widget _build(BuildContext context) {
    final validator = widget.validator;
    final changed = widget.onChanged;
    if (validator == null && widget.onSaved == null) {
      return _field(context, widget.errorText, changed);
    }
    // In a RawForm: the form's submit checks the time shown, shows its error under the box and puts the focus on the
    // first wrong field; a given errorText wins.
    return RawFormField<RetroDesktopTime>(
      focusNode: _focus,
      initialValue: widget.value,
      validator: validator == null ? null : (_) => validator(widget.value),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(widget.value),
      autovalidateMode: widget.autovalidateMode,
      enabled: changed != null,
      builder: (state) => _field(
        context,
        widget.errorText ?? state.errorText,
        changed == null
            ? null
            : (time) {
                state.didChange(time);
                changed(time);
              },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<RetroDesktopTime>? changed,
  ) {
    final time = widget.value;
    return _pickedField(
      context,
      focus: _focus,
      autofocus: widget.autofocus,
      // On the device's clock, as the dialog it opens runs.
      shown: time == null
          ? null
          : RawWidgetsLocalizations.of(context).formatTimeOfDay(
              RawTimeOfDay(hour: time.hour, minute: time.minute),
              alwaysUse24HourFormat:
                  widget.use24Hour ??
                  MediaQuery.alwaysUse24HourFormatOf(context),
            ),
      hintText:
          widget.hintText ??
          retroDesktopPlainText(widget.hint) ??
          RetroDesktopLocalizations.of(context).chooseTime,
      hint: widget.hint,
      glyph: RawGlyph.clock,
      labelText: widget.labelText,
      label: widget.label,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: errorText,
      error: widget.error,
      style: widget.style,
      onPressed: changed == null ? null : () => _open(changed),
    );
  }
}

/// A search field with a button that empties it.
///
/// ```dart
/// RetroDesktopSearchField(hintText: 'Search documents', onChanged: (_) {})
/// ```
class RetroDesktopSearchField extends StatefulWidget {
  /// A search field that shows [hintText].
  const RetroDesktopSearchField({
    super.key,
    this.style,
    required this.hintText,
    this.hint,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.clearLabel,
    this.name,
    this.autofocus = false,
    this.onEditingComplete,
    this.errorText,
    this.error,
    this.helperText,
    this.helper,
    this.inputFormatters,
    this.keyboardType,
    this.textInputAction = TextInputAction.search,
    this.enabled = true,
  });

  /// Shown while it is empty.
  final String hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// {@macro retro_desktop.controller}
  final TextEditingController? controller;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The name of the button that empties it, for a screen reader; null takes one in the app's language.
  final String? clearLabel;

  /// The name for a screen reader; null reads [hintText].
  final String? name;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction textInputAction;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the keyboard's action button is pressed, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Whether it can be used.
  final bool enabled;
  @override
  State<RetroDesktopSearchField> createState() => _SearchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: TextInputAction.search,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'));
  }
}

class _SearchState extends State<RetroDesktopSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  void _changed() => setState(() {});
  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void didUpdateWidget(RetroDesktopSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _text.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  // No field's measure: a search stands as wide as the list or table it searches, on its keylines.
  Widget build(BuildContext context) {
    final hooks = RetroDesktopFieldHooks.maybeOf(context);
    return RawEscapeClears(
      child: RetroDesktopFieldHooks(
        nameOnly: true,
        decorate:
            hooks?.decorate ??
            (editable) => Semantics(
              label: widget.name ?? widget.hintText,
              // Its error, else its help, read on the text field itself.
              hint:
                  widget.errorText ??
                  retroDesktopPlainText(widget.error) ??
                  widget.helperText ??
                  retroDesktopPlainText(widget.helper),
              child: editable,
            ),
        failureLine: hooks?.failureLine,
        child: _field(context),
      ),
    );
  }

  Widget _field(BuildContext context) => RetroDesktopTextField(
    style: widget.style,
    hintText: widget.hintText,
    hint: widget.hint,
    autofocus: widget.autofocus,
    onEditingComplete: widget.onEditingComplete,
    enabled: widget.enabled,
    controller: _text,
    focusNode: _focus,
    leading: const RetroDesktopGlyph(RawGlyph.search),
    textInputAction: widget.textInputAction,
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    errorText: widget.errorText,
    error: widget.error,
    helperText: widget.helperText,
    helper: widget.helper,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    trailing: _text.text.isEmpty
        ? null
        : retroDesktopFieldButton(
            context,
            icon: const Icon(RetroDesktopGlyphs.close),
            label:
                widget.clearLabel ??
                RawWidgetsLocalizations.of(context).clearButtonTooltip,
            onPressed: !widget.enabled
                ? null
                : () {
                    _text.clear();
                    widget.onChanged?.call('');
                    _focus.requestFocus();
                  },
          ),
  );
}

/// A field for a code, such as one from a text message, with a box for each character.
///
/// A code can be pasted or filled in by the phone.
///
/// ```dart
/// RetroDesktopInputOtp(labelText: 'Verification code', length: 6, onCompleted: (_) {})
/// ```
class RetroDesktopInputOtp extends StatefulWidget {
  /// A field for a code of [length] characters.
  const RetroDesktopInputOtp({
    super.key,
    this.style,
    required this.labelText,
    this.label,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.textInputAction = TextInputAction.done,
    this.onCompleted,
    this.onEditingComplete,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
  }) : assert(length > 0);

  /// The label above it.
  final String labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// Rules for what can be typed, such as only capital letters.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill can offer; a code from a text message unless you set it.
  final Iterable<String> autofillHints;

  /// How many characters the code has.
  final int length;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// The text controller, which holds the code; null creates one.
  final TextEditingController? controller;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// Called with the code after each character.
  final ValueChanged<String>? onChanged;

  /// Called with the code when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the characters are hidden, as for a PIN.
  final bool obscureText;

  /// The keyboard's action button.
  final TextInputAction textInputAction;

  /// Called with the code when its last character is typed.
  final ValueChanged<String>? onCompleted;

  /// Called when the keyboard's action button is pressed. If you set it, the field keeps the focus.
  final VoidCallback? onEditingComplete;

  @override
  State<RetroDesktopInputOtp> createState() => _InputOtpState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.oneTimeCode],
        ),
      )
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: TextInputAction.done,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      );
  }
}

class _InputOtpState extends State<RetroDesktopInputOtp> {
  late RawOtpController _otp = _make();

  // The code lives in the caller's controller when there is one.
  RawOtpController _make() =>
      RawOtpController(length: widget.length, text: widget.controller);

  @override
  void didUpdateWidget(RetroDesktopInputOtp old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller || old.length != widget.length) {
      final was = _otp;
      _otp = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    }
  }

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hooks = RetroDesktopFieldHooks.maybeOf(context);
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final error = widget.errorText ?? retroDesktopPlainText(widget.error),
        helper = widget.helperText ?? retroDesktopPlainText(widget.helper);
    final errorWords = retroDesktopTextOr(widget.error, widget.errorText),
        helperWords = retroDesktopTextOr(widget.helper, widget.helperText);
    final enabled = widget.enabled;
    final digit = t.textTheme.text(16, 20);
    final line = MediaQuery.textScalerOf(context).scale(16) * 1.25;
    // A box is a one-line field's height: drawn 30 tall and reaching the
    // pointer's least on a phone.
    final tall = math.max(line + 12, RetroDesktopReach.least(context));
    final gap = t.chisel ? 4.0 : 6.0;
    final component = t.textFieldTheme.over(
      RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(c.paper)),
    );
    Widget field = RawOtpField(
      length: widget.length,
      controller: _otp,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: enabled,
      isError: errorWords != null || RawInputDecorator.isErrorOf(context),
      obscureText: widget.obscureText,
      semanticLabel: hooks?.decorate != null ? null : widget.labelText,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      contextMenuBuilder: (menu, anchors, items) =>
          RetroDesktopTextContextMenu.forField(
            menu,
            context,
            anchors: anchors,
            buttonItems: items,
          ),
      layoutBuilder: (context, slots) => LayoutBuilder(
        builder: (context, box) {
          // Boxes 36 wide at most; in a column too narrow for that, as wide as
          // fits, so the row never runs past its edge.
          final n = slots.length;
          final room = box.hasBoundedWidth
              ? box.maxWidth
              : 36.0 * n + gap * (n - 1);
          final width = math.max(
            0.0,
            math.min(36.0, (room - gap * (n - 1)) / n),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, slot) in slots.indexed) ...[
                if (i > 0) SizedBox(width: gap),
                SizedBox(width: width, height: tall, child: slot),
              ],
            ],
          );
        },
      ),
      slotBuilder: (context, s) {
        final here = s.focused && s.active;
        final states = {
          if (!s.enabled) WidgetState.disabled,
          if (s.isError) WidgetState.error,
          if (here) WidgetState.focused,
        };
        final box = retroDesktopSurface(
          states: states,
          component: component,
          style: widget.style,
          sunken: true,
          padding: EdgeInsets.zero,
          child: Center(
            child: s.filled
                ? Text(
                    s.obscured ? '•' : s.character,
                    style: digit.copyWith(
                      color: s.enabled ? c.text : c.textTertiary,
                    ),
                  )
                : here
                ? SizedBox(
                    width: 1,
                    height: line * .8,
                    child: ColoredBox(color: c.text),
                  )
                : null,
          ),
        );
        return RetroDesktopHighlight(
          shape: retroDesktopOutlineOf(
            context,
            own: t.shapes.small,
            style: widget.style,
            component: component,
            states: states,
          ),
          focused: here,
          child: box,
        );
      },
    );
    final decorate = hooks?.decorate;
    if (decorate != null) {
      field = decorate(field);
    } else {
      // Its error, else its help, read on the code's own node.
      field = MergeSemantics(
        child: Semantics(hint: error ?? helper, child: field),
      );
    }
    final here = retroDesktopThemeHere(context);
    Widget? message;
    if (errorWords != null || helperWords != null) {
      final drawn = retroDesktopFieldNote(
        here,
        errorWords ?? helperWords!,
        error: errorWords != null,
      );
      message =
          (errorWords == null ? null : hooks?.failureLine?.call(drawn)) ??
          // An error without words is read itself.
          ExcludeSemantics(
            excluding: errorWords == null || error != null,
            child: drawn,
          );
    }
    return RawErrorAnnouncer(
      errorText: hooks?.failureLine == null ? error : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
            child: ExcludeSemantics(
              child: RetroDesktopSlotText(
                widget.label ?? Text(widget.labelText),
                style: here.textTheme.body,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MouseRegion(
              cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
              child: Opacity(opacity: enabled ? 1 : .5, child: field),
            ),
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
              child: message,
            ),
        ],
      ),
    );
  }
}

/// An option of a [RetroDesktopSelect].
@immutable
class RetroDesktopOption<T> {
  /// An option called [label] for [value].
  const RetroDesktopOption(
    this.value,
    this.label, {
    this.icon,
    this.enabled = true,
  });

  /// Its value.
  final T value;

  /// Its label.
  final String label;

  /// The icon before its label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from.
///
/// It takes the width it is given; outside a form, put it into a `SizedBox`. To search a long list, use a
/// [RetroDesktopCombobox].
///
/// ```dart
/// RetroDesktopSelect(labelText: 'Sort by', value: 'name', options: const [RetroDesktopOption('name', 'Name'), RetroDesktopOption('date', 'Date')], onChanged: (_) {})
/// ```
class RetroDesktopSelect<T> extends StatefulWidget {
  /// A field that shows the option for [value].
  const RetroDesktopSelect({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.labelText,
    this.label,
    this.prompt,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The options.
  final List<RetroDesktopOption<T>> options;

  /// The value of the chosen option; null shows [prompt].
  final T? value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? prompt;

  /// A widget in place of [prompt].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  State<RetroDesktopSelect<T>> createState() => _SelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('prompt', prompt, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _SelectState<T> extends State<RetroDesktopSelect<T>> {
  bool _opening = false;
  Future<void> _show(BuildContext anchorContext) async {
    if (_opening) return;
    final box = anchorContext.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    // Open while its list is up: a screen reader hears it expanded.
    setState(() => _opening = true);
    try {
      final picked = await showRetroDesktopMenu<T>(
        anchorContext,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        matchWidth: true,
        label: widget.labelText ?? retroDesktopPlainText(widget.label),
        items: [
          for (final o in widget.options)
            RetroDesktopMenuItem(
              o.value,
              o.label,
              icon: o.icon,
              enabled: o.enabled,
              selected: o.value == widget.value,
            ),
        ],
      );
      if (mounted && picked != null) widget.onChanged?.call(picked);
    } finally {
      if (mounted) {
        setState(() => _opening = false);
      } else {
        _opening = false;
      }
    }
  }

  @override
  // At most a field's measure, at the start of a wider room.
  Widget build(BuildContext context) => retroDesktopMeasured(_build(context));

  Widget _build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final selected = widget.options
        .where((o) => o.value == widget.value)
        .firstOrNull;
    final shown =
        selected?.label ??
        widget.prompt ??
        retroDesktopPlainText(widget.hint) ??
        RetroDesktopLocalizations.of(context).choose;
    Widget choice({EdgeInsetsGeometry padding = EdgeInsets.zero}) =>
        _SelectChoice(
          options: widget.options,
          selected: selected,
          shown: shown,
          shownWords: selected == null ? widget.hint : null,
          padding: padding,
        );
    // As high as a field's one line inside its rim.
    final high = retroDesktopEntryHeight(context);
    // Larger letters make the box as high as a field with them, no higher.
    final less =
        RetroDesktopReach.padsAcross(context) &&
            MediaQuery.textScalerOf(context).scale(14) > 14
        ? 2.0
        : 0.0;
    final press = Builder(
      builder: (context) => RawSelectKeys(
        isOpen: _opening,
        onOpen:
            widget.onChanged == null || !widget.options.any((o) => o.enabled)
            ? null
            : () => _show(context),
        child: RetroDesktopPressable(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          label:
              widget.labelText ?? retroDesktopPlainText(widget.label) ?? shown,
          value: selected?.label,
          expanded: _opening,
          isError:
              widget.errorText != null ||
              widget.error != null ||
              RawInputDecorator.isErrorOf(context),
          onPressed:
              widget.onChanged == null || !widget.options.any((o) => o.enabled)
              ? null
              : () => _show(context),
          // While its value is wrong (its own error, or a field's round it) the box takes the heavier edge, as a field's
          // does.
          builder: (context, states) => retroDesktopErrorEdge(
            t,
            t.chisel ? t.shapes.small : t.shapes.button,
            on: states.contains(WidgetState.error),
            child: t.chisel
                // The PC's: a sunken field holding the choice, with a bevelled
                // arrow button at its end. To the shared checks it is its box, as
                // a Chisel button is: its shade row on top sits barely off the
                // window's grey in dark mode, and read from the pixels the face
                // started a row late.
                ? RetroDesktopFaceBounds(
                    child: retroDesktopSurface(
                      states: states,
                      sunken: true,
                      component: t.optionTheme.over(
                        RetroDesktopStyle(
                          backgroundColor: WidgetStatePropertyAll(
                            t.colors.paper,
                          ),
                        ),
                      ),
                      style: widget.style,
                      // Its words start where a field's do (8 in).
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        RetroDesktopSpacing.s8,
                        RetroDesktopSpacing.s2,
                        RetroDesktopSpacing.s2,
                        RetroDesktopSpacing.s2,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: high - 4),
                        child: IntrinsicHeight(
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              choice(
                                padding: EdgeInsets.symmetric(
                                  vertical: RetroDesktopSpacing.s6 - less,
                                ),
                              ),
                              const SizedBox(width: RetroDesktopSpacing.s6),
                              SizedBox(
                                width: 18,
                                child: RetroDesktopPixelPaint(
                                  painter: RetroDesktopArrowButtonPainter(
                                    t.colors,
                                    states.contains(WidgetState.pressed),
                                    t.strokes.regular,
                                    t.strokes.hairline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                // Platinum's: a popup button, its double arrow at its end.
                : retroDesktopSurface(
                    states: states,
                    scale: RetroDesktopSurfaceScale.button,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: states.contains(WidgetState.pressed)
                          ? [t.colors.platinum, t.colors.platinumDark]
                          : [t.colors.platinumLight, t.colors.platinum],
                    ),
                    component: t.optionTheme,
                    style: widget.style,
                    // Its words start where a field's do (8 in): stacked in one
                    // column, a field and a popup read as one.
                    padding: EdgeInsetsDirectional.fromSTEB(
                      RetroDesktopSpacing.s8,
                      RetroDesktopSpacing.s8 - less,
                      RetroDesktopSpacing.s12,
                      RetroDesktopSpacing.s8 - less,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: high - 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          choice(),
                          const SizedBox(width: RetroDesktopSpacing.s8),
                          const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RetroDesktopTriangleMark(
                                AxisDirection.up,
                                size: 8,
                              ),
                              RetroDesktopTriangleMark(
                                AxisDirection.down,
                                size: 8,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
    return _labelled(
      context,
      press,
      label: retroDesktopTextOr(widget.label, widget.labelText),
      said: true,
      helper: retroDesktopTextOr(widget.helper, widget.helperText),
      error: retroDesktopTextOr(widget.error, widget.errorText),
    );
  }
}

/// The chosen option, as the field shows it.
class _SelectChoice<T> extends StatelessWidget {
  const _SelectChoice({
    required this.options,
    required this.selected,
    required this.shown,
    this.shownWords,
    required this.padding,
  });
  final List<RetroDesktopOption<T>> options;
  final RetroDesktopOption<T>? selected;
  final String shown;
  final Widget? shownWords;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: padding,
      child: Row(
        children: [
          if (selected?.icon != null) ...[
            retroDesktopGlyph(selected!.icon),
            const SizedBox(width: RetroDesktopSpacing.s8),
          ],
          Expanded(
            child: RetroDesktopCaps(
              RetroDesktopSlotText(shownWords ?? Text(shown)),
            ),
          ),
        ],
      ),
    );
    return Expanded(child: row);
  }
}

/// Draws a switch.
class _SwitchFace extends StatelessWidget {
  const _SwitchFace({
    required this.value,
    required this.states,
    required this.onChanged,
    this.style,
  });
  final bool value;
  final Set<WidgetState> states;
  final RetroDesktopStyle? style;
  final ValueChanged<bool>? onChanged;

  // Its own size (48 by 28, or a style's), at the start, even when a stretching column hands it a tight width: a
  // switch never grows into a bar. The lever keeps its share of the track's height.
  Size _track(BuildContext context) => retroDesktopStyleBox(
    [style, RetroDesktopTheme.of(context).switchTheme],
    states,
    const Size(48, 28),
  );

  @override
  Widget build(BuildContext context) {
    final track = _track(context);
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      // The lever is 18 wide in a track 28 high, 4 in at each end.
      travel: track.width - 8 - 18 * track.height / 28,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, RawSwitchThumb thumb) {
    final value = thumb.isOn;
    final t = RetroDesktopTheme.of(context);
    final leverInk = RetroDesktopStyle.first<Color>(
      [style, t.switchTheme],
      (s) => s.foregroundColor,
      states,
    );
    final trackShape = t.shapes.styled(
      RetroDesktopStyle.first<OutlinedBorder>(
        [style, t.switchTheme],
        (s) => s.shape,
        states,
      ),
      t.shapes.full,
      radius: RetroDesktopStyle.first(
        [style, t.switchTheme],
        (s) => s.borderRadius,
        states,
      ),
      corners: RetroDesktopStyle.first(
        [style, t.switchTheme],
        (s) => s.corners,
        states,
      ),
      textDirection: Directionality.of(context),
    );
    final leverShape = RetroDesktopShapes.inset(
      trackShape,
      t.strokes.regular + t.strokes.hairline + 2,
    );
    final track = _track(context);
    final lever = track.height / 28;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        width: track.width,
        height: track.height,
        child: retroDesktopSurface(
          states: states,
          scale: RetroDesktopSurfaceScale.mark,
          sunken: true,
          component: t.switchTheme.over(
            RetroDesktopStyle(
              backgroundColor: WidgetStatePropertyAll(
                value ? t.colors.highlight : t.colors.platinumDark,
              ),
            ),
          ),
          style: style,
          padding: const EdgeInsets.all(RetroDesktopSpacing.s2),
          child: AnimatedAlign(
            duration: thumb.isHeld
                ? Duration.zero
                : RetroDesktopMotion.of(context).state,
            curve: RetroDesktopMotion.of(context).stateCurve,
            alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
            // The lever is a small raised button in the track, concentric
            // with it: Platinum's grey face, Chisel's grey bevelled block.
            // Held, it shows the press its appearance's buttons show: Platinum's
            // face darkens, Chisel's bevel turns over.
            child: SizedBox(
              width: 18 * lever,
              height: 20 * lever,
              child: retroDesktopSurface(
                states: {
                  if (states.contains(WidgetState.pressed)) WidgetState.pressed,
                },
                scale: RetroDesktopSurfaceScale.mark,
                component: RetroDesktopStyle(
                  shape: WidgetStatePropertyAll(leverShape),
                  backgroundColor: leverInk == null
                      ? null
                      : WidgetStatePropertyAll(leverInk),
                ),
                // A grey button's face in both states: only the track lights for on, so an off switch is never
                // tinted as a chosen thing is.
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [t.colors.platinumLight, t.colors.platinum],
                ),
                padding: EdgeInsets.zero,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch without a label. For one with a label, use a [RetroDesktopSwitchRow].
///
/// ```dart
/// RetroDesktopSwitch(value: true, semanticLabel: 'Notifications', onChanged: (_) {})
/// ```
class RetroDesktopSwitch extends StatelessWidget {
  /// A switch, on if [value].
  const RetroDesktopSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => RetroDesktopPressable(
    // A bare lever stands on its column's start edge; its target grows toward the end.
    alignment: AlignmentDirectional.centerStart,
    focusShape: RetroDesktopTheme.of(context).shapes.full,
    label: semanticLabel,
    button: false,
    toggled: value,
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    builder: (context, states) => _SwitchFace(
      value: value,
      states: states,
      style: style,
      onChanged: onChanged,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A switch with its label. One can press the whole row.
///
/// ```dart
/// RetroDesktopSwitchRow(label: Text('Notifications'), value: true, subtitle: 'Show desktop alerts', onChanged: (_) {})
/// ```
class RetroDesktopSwitchRow extends StatelessWidget {
  /// A switch called [label], on if [value].
  const RetroDesktopSwitchRow({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// The label.
  final Widget label;

  /// The text below the label.
  final String? subtitle;

  /// Whether it is on.
  final bool value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<bool>? onChanged;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => RetroDesktopPressable(
    label: retroDesktopPlainText(label),
    focusNode: focusNode,
    autofocus: autofocus,
    hint: subtitle,
    button: false,
    toggled: value,
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    // No surface of its own: alone, its words start on its column's edge and
    // its lever ends on the far one, as a check row's do; among a list's rows
    // (a grouped settings list) it keeps the rows' 12 inset from the group.
    builder: (context, states) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: RetroDesktopRowPlace.maybeOf(context) == null ? 0 : 12,
        vertical: 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                RetroDesktopSlotText(
                  label,
                  style: retroDesktopThemeHere(context).textTheme.body,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: retroDesktopThemeHere(context).textTheme.meta,
                  ),
              ],
            ),
          ),
          const SizedBox(width: RetroDesktopSpacing.s16),
          _SwitchFace(
            value: value,
            states: states,
            style: style,
            onChanged: onChanged,
          ),
        ],
      ),
    ),
  );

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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// An option of a [RetroDesktopRadioGroup].
@immutable
class RetroDesktopRadio<T> {
  /// An option called [label] for [value].
  const RetroDesktopRadio(
    this.value,
    this.label, {
    this.subtitle,
    this.secondary,
    this.enabled = true,
  });

  /// Its value.
  final T value;

  /// Its label.
  final String label;

  /// The text below its label.
  final String? subtitle;

  /// What is after its label, such as the colours of a theme. A screen reader doesn't read it.
  final Widget? secondary;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A button of a [RetroDesktopSegmentedButton].
@immutable
class RetroDesktopButtonSegment<T> {
  /// A button called [label] for [value].
  const RetroDesktopButtonSegment(
    this.value,
    this.label, {
    this.icon,
    this.name,
    this.enabled = true,
  });

  /// Its value.
  final T value;

  /// Its label.
  final String label;

  /// The name for a screen reader; null reads the [label].
  final String? name;

  /// The icon before its label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Radio buttons, of which one can be chosen.
///
/// For two or three short options, a [RetroDesktopSegmentedButton] takes less space.
///
/// ```dart
/// RetroDesktopRadioGroup(labelText: 'Appearance', value: 'day', options: const [RetroDesktopRadio('day', 'Day'), RetroDesktopRadio('night', 'Night')], onChanged: (_) {})
/// ```
class RetroDesktopRadioGroup<T> extends StatelessWidget {
  /// A group of [options].
  const RetroDesktopRadioGroup({
    super.key,
    required this.labelText,
    this.label,
    required this.options,
    this.value,
    this.onChanged,
    this.errorText,
    this.error,
    this.style,
    this.showLabel = true,
    @Deprecated(
      "It has no effect: a radio group's options stand under one another. This was deprecated in retro_desktop_ui 5.11.0.",
    )
    this.rowSegmentWidth = 120,
  });

  /// Whether the label is shown; a screen reader reads it always.
  final bool showLabel;

  /// Has no effect: the options stand under one another.
  @Deprecated(
    "It has no effect: a radio group's options stand under one another. This was deprecated in retro_desktop_ui 5.11.0.",
  )
  final double rowSegmentWidth;

  /// The label above it.
  final String labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// The options.
  final List<RetroDesktopRadio<T>> options;

  /// The value of the chosen option; null for none.
  final T? value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<T>? onChanged;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    assert(
      options.map((o) => o.value).toSet().length == options.length,
      'Radio values must be distinct.',
    );
    final takesChoice = onChanged != null;
    return _labelled(
      context,
      Semantics(
        label: showLabel ? null : labelText,
        container: true,
        explicitChildNodes: true,
        // Flutter's radio group: one Tab stop, on the chosen option or else
        // the first one that can be chosen, and arrows that choose as they
        // move, wrapping and passing over options out of use. ui_core's
        // keyboard fix inside it keeps the Tab stop when the chosen option is
        // out of use, and swaps Left and Right in right-to-left text.
        child: RadioGroup<T>(
          groupValue: value,
          // RadioGroup takes no null: a group that takes no choice is given a
          // change that does nothing, and each option is turned off.
          onChanged: (next) {
            if (next != null && next != value) onChanged?.call(next);
          },
          child: RawRadioGroupTraversal<T>(
            child: _hugged(
              context,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    _RadioOption<T>(
                      key: ObjectKey(option.value),
                      option: option,
                      chosen: option.value == value,
                      enabled: option.enabled && takesChoice,
                      error:
                          errorText != null ||
                          error != null ||
                          RawInputDecorator.isErrorOf(context),
                      style: style,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      label: showLabel ? retroDesktopTextOr(label, labelText) : null,
      error: retroDesktopTextOr(error, errorText),
      group: true,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
        ),
      )
      ..add(
        DoubleProperty('rowSegmentWidth', rowSegmentWidth, defaultValue: 120),
      )
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(IterableProperty<RetroDesktopRadio<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Two or more buttons in one frame, of which one is chosen.
///
/// Where the labels don't fit beside each other, the buttons are below each other.
///
/// ```dart
/// RetroDesktopSegmentedButton(label: Text('View'), value: 'list', segments: const [RetroDesktopButtonSegment('list', 'List'), RetroDesktopButtonSegment('grid', 'Grid')], onChanged: (_) {})
/// ```
class RetroDesktopSegmentedButton<T> extends StatelessWidget {
  /// A row of [segments].
  const RetroDesktopSegmentedButton({
    super.key,
    required this.label,
    required this.segments,
    this.value,
    this.onChanged,
    this.style,
    this.showLabel = true,
    this.rowSegmentWidth = 120,
  });

  /// Whether the label is shown; a screen reader reads it always.
  final bool showLabel;

  /// The least width of each button in a row with other controls.
  final double rowSegmentWidth;

  /// The label above it.
  final Widget label;

  /// The buttons.
  final List<RetroDesktopButtonSegment<T>> segments;

  /// The value of the chosen button; null for none.
  final T? value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<T>? onChanged;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _labelled(
    context,
    Semantics(
      label: retroDesktopPlainText(showLabel ? null : label),
      container: true,
      explicitChildNodes: true,
      child: _ChoiceGroup<T>(
        rowSegmentWidth: rowSegmentWidth,
        options: [
          for (final o in segments)
            _Choice(
              o.value,
              o.label,
              icon: o.icon,
              enabled: o.enabled,
              name: o.name,
            ),
        ],
        value: value,
        onChanged: onChanged,
        style: style,
      ),
    ),
    label: showLabel ? label : null,
    group: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
        ),
      )
      ..add(
        DoubleProperty('rowSegmentWidth', rowSegmentWidth, defaultValue: 120),
      )
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(
        IterableProperty<RetroDesktopButtonSegment<T>>('segments', segments),
      )
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Shows the focus of a radio button around its label, in the Chisel appearance.
class _WordsFocus extends StatelessWidget {
  const _WordsFocus({required this.states, required this.child});

  /// The states of the option.
  final Set<WidgetState> states;

  /// The label of the option.
  final Text child;

  @override
  Widget build(BuildContext context) {
    final claim = RetroDesktopHighlightClaim.maybeOf(context);
    final owns = claim?.claim(context, states) ?? false;
    final ring = RetroDesktopTheme.of(context).focus;
    // The ring stands its gap inside the box it is given, its dots on the line
    // a half stroke further in: a box this much larger leaves one pixel clear.
    final out = ring.gap + ring.width + 1;
    // Room for the dots and their clear pixel at the column's end, held whether
    // or not the option has focus, so a label as wide as the column keeps its
    // rectangle inside the option and its wrapping never moves with focus.
    return Padding(
      padding: EdgeInsetsDirectional.only(end: out - ring.gap),
      child: Align(
        // The words' own width, not the column's: the rectangle hugs them.
        alignment: AlignmentDirectional.centerStart,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            if (owns)
              Positioned(
                left: -out,
                top: -out,
                right: -out,
                bottom: -out,
                child: IgnorePointer(
                  child: RetroDesktopHighlight(
                    // The look's own square outline (Chisel is square everywhere).
                    shape: RetroDesktopTheme.of(context).shapes.small,
                    focused: states.contains(WidgetState.focused),
                    inside: true,
                    // The words' own colour, as a face's dots take its label's.
                    insideColor:
                        child.style?.color ??
                        DefaultTextStyle.of(context).style.color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Makes a choice as wide as its widest option from a width of 600, and as wide as its space below that.
Widget _hugged(BuildContext context, Widget group) => retroDesktopHugs(context)
    ? Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: IntrinsicWidth(child: group),
      )
    : group;

/// An option of a [RetroDesktopRadioGroup], as it is shown.
class _RadioOption<T> extends StatefulWidget {
  const _RadioOption({
    super.key,
    required this.option,
    required this.chosen,
    required this.enabled,
    required this.error,
    this.style,
  });

  /// The option.
  final RetroDesktopRadio<T> option;

  /// Whether it is chosen.
  final bool chosen;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the group shows an error.
  final bool error;

  /// The style of the group.
  final RetroDesktopStyle? style;

  @override
  State<_RadioOption<T>> createState() => _RadioOptionState<T>();
}

// One option: Flutter's RawRadio on the group's registry, which takes the
// focus, the tap and the keys and says the option is checked and one of a
// group, standing the look's press chrome (its reach, focus ring and dimming)
// round the disc and the words.
class _RadioOptionState<T> extends State<_RadioOption<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final option = widget.option;
    final style = widget.style;
    // One node for the option: RawRadio's (checked, one of a group, its focus
    // and its tap), with the words and the note.
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: option.value,
        focusNode: _focusNode,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: widget.enabled,
        builder: (context, radio, radioStates) {
          final chosen = radio.value ?? widget.chosen;
          // RawRadio's states (hovered, focused, selected, disabled), pressed
          // while a press is down on it, and the group's error.
          final states = {
            ...radioStates,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.error) WidgetState.error,
          };
          final Widget words = t.chisel
              ? _WordsFocus(
                  states: states,
                  child: Text(option.label, style: t.textTheme.body),
                )
              : Text(option.label, style: t.textTheme.body);
          return Semantics(
            label: option.label,
            hint: option.subtitle,
            child: ExcludeSemantics(
              // All of it takes a press, its gaps too, as RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: retroDesktopPressChrome(
                  context,
                  states,
                  focusShape: t.shapes.small,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: RetroDesktopSpacing.s8,
                    ),
                    child: Row(
                      // The dot on the label's first line, however many lines
                      // the label or its note take.
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RetroDesktopOnCaps(
                          style: t.textTheme.body,
                          child: SizedBox.fromSize(
                            size: retroDesktopStyleBox(
                              [style, t.radioTheme],
                              states,
                              const Size.square(18),
                            ),
                            // Chisel: a sunken white disc, greyed while the
                            // pointer holds it. Platinum: a raised, bevelled grey
                            // disc. A black dot in either. Platinum's focus ring
                            // follows the disc; Chisel's goes round the words, so
                            // the disc is drawn without it.
                            child: retroDesktopSurface(
                              states: t.chisel
                                  ? states.difference({WidgetState.focused})
                                  : states,
                              sunken: t.chisel,
                              line: retroDesktopChoiceLine(
                                context,
                                round: true,
                              ),
                              component: t.radioTheme.over(
                                RetroDesktopStyle(
                                  shape: WidgetStatePropertyAll(t.shapes.radio),
                                  backgroundColor: WidgetStatePropertyAll(
                                    !t.chisel
                                        ? t.colors.platinumLight
                                        : states.contains(WidgetState.pressed)
                                        ? retroDesktopChiselHeldBox(t.colors)
                                        : t.colors.controlSurface,
                                  ),
                                  foregroundColor: WidgetStatePropertyAll(
                                    t.colors.text,
                                  ),
                                ),
                              ),
                              style: style,
                              padding: const EdgeInsets.all(
                                RetroDesktopSpacing.s2 + RetroDesktopSpacing.px,
                              ),
                              child: Builder(
                                builder: (context) => DecoratedBox(
                                  decoration: ShapeDecoration(
                                    // Round, or concentric in an app's own shape.
                                    shape:
                                        retroDesktopShapeSet([
                                          style,
                                          t.radioTheme,
                                        ], states)
                                        ? RetroDesktopInnerOutline.maybeOf(
                                                context,
                                              ) ??
                                              t.shapes.radio
                                        : t.shapes.radio,
                                    color: chosen
                                        ? DefaultTextStyle.of(context)
                                              .style
                                              .color
                                        : const Color(0x00000000),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: RetroDesktopSpacing.s10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // The secondary right after the words, not at
                              // the row's far end.
                              if (option.secondary case final secondary?)
                                Row(
                                  children: [
                                    Flexible(child: words),
                                    const SizedBox(
                                      width: RetroDesktopSpacing.s8,
                                    ),
                                    secondary,
                                  ],
                                )
                              else
                                words,
                              if (option.subtitle != null)
                                Text(option.subtitle!, style: t.textTheme.meta),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Choice<T> {
  const _Choice(
    this.value,
    this.label, {
    this.name,
    this.icon,
    required this.enabled,
  });
  final T value;
  final String label;
  final String? name;
  final Widget? icon;
  final bool enabled;
}

class _ChoiceGroup<T> extends StatefulWidget {
  const _ChoiceGroup({
    required this.options,
    this.value,
    this.onChanged,
    this.rowSegmentWidth = 120,
    this.style,
  });
  final List<_Choice<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final double rowSegmentWidth;
  final RetroDesktopStyle? style;
  @override
  State<_ChoiceGroup<T>> createState() => _ChoiceState<T>();
}

class _ChoiceState<T> extends State<_ChoiceGroup<T>> {
  final List<FocusNode> _nodes = [];
  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  KeyEventResult _keys(int index, KeyEvent event) {
    if (widget.onChanged == null ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final options = widget.options;
    final enabled = [
      for (var i = 0; i < options.length; i++)
        if (options[i].enabled) i,
    ];
    if (enabled.isEmpty) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    int? target;
    final by = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : key == LogicalKeyboardKey.arrowRight
        ? (rtl ? -1 : 1)
        : key == LogicalKeyboardKey.arrowLeft
        ? (rtl ? 1 : -1)
        : 0;
    if (key == LogicalKeyboardKey.home) {
      target = enabled.first;
    } else if (key == LogicalKeyboardKey.end) {
      target = enabled.last;
    } else if (by != 0) {
      target = enabled[(enabled.indexOf(index) + by) % enabled.length];
    }
    if (target == null) return KeyEventResult.ignored;
    _nodes[target].requestFocus();
    if (options[target].value != widget.value) {
      widget.onChanged!(options[target].value);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints constraints) {
    while (_nodes.length < widget.options.length) {
      _nodes.add(FocusNode());
    }
    // Keep removed nodes alive until the old element has detached from them.
    final selected = widget.options.indexWhere(
      (o) => o.enabled && o.value == widget.value,
    );
    final entry = selected < 0
        ? widget.options.indexWhere((o) => o.enabled)
        : selected;
    final t = RetroDesktopTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Cells: a row of the appearance's buttons sharing edges, the chosen one
    // pressed in. Platinum frames them in one outlined button split by
    // full-height dividers; Chisel sets bevelled buttons side by side.
    final frameShape = t.shapes.styled(
      RetroDesktopStyle.first<OutlinedBorder>(
        [widget.style, t.segmentedButtonTheme],
        (s) => s.shape,
        const {},
      ),
      t.shapes.button,
      radius: RetroDesktopStyle.first(
        [widget.style, t.segmentedButtonTheme],
        (s) => s.borderRadius,
        const {},
      ),
      corners: RetroDesktopStyle.first(
        [widget.style, t.segmentedButtonTheme],
        (s) => s.corners,
        const {},
      ),
      textDirection: Directionality.of(context),
    );
    final rim = t.chisel ? 0.0 : t.strokes.regular;
    final inner = rim == 0
        ? frameShape
        : RetroDesktopShapes.inset(frameShape, rim);
    final count = widget.options.length;
    final labelStyle = t.textTheme.chrome.merge(
      RetroDesktopStyle.first<TextStyle>(
        [widget.style, t.segmentedButtonTheme],
        (s) => s.textStyle,
        const {},
      ),
    );
    final share =
        (constraints.maxWidth - (count + 1) * rim) / math.max(1, count);
    // What each cell's words need, and its glyph.
    final needs = [
      for (final option in widget.options)
        TextPainter.computeWidth(
              text: TextSpan(text: option.label, style: labelStyle),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            ) +
            (option.icon == null ? 0 : 22),
    ];
    // Whether they fit the row with [room] round each, no two of one width.
    bool fits(double room) =>
        needs.fold<double>(0, (sum, need) => sum + need + room) <=
        constraints.maxWidth - (count + 1) * rim;
    // What a cell keeps clear at its words' sides: a style's padding, or [side]
    // at each, more at a looser density, and round it the bevel, and the edge a
    // cell has where the row has no frame.
    final styles = [widget.style, t.segmentedButtonTheme];
    final padding = RetroDesktopStyle.first<EdgeInsetsGeometry>(
      styles,
      (s) => s.padding,
      const {},
    );
    final depth = RetroDesktopStyle.first<double>(
      styles,
      (s) => s.depth,
      const {},
    );
    final edge =
        RetroDesktopStyle.first<BorderSide>(
          styles,
          (s) => s.side,
          const {},
        )?.strokeInset ??
        (rim == 0 ? t.strokes.regular : 0);
    final bevel = retroDesktopBevelWidth(t) * (depth ?? 1);
    double clear(double side) =>
        2 * (edge + bevel.ceilToDouble()) +
        (padding?.horizontal ??
            math.max(
              2 * side,
              t.density
                  .apply(
                    EdgeInsets.symmetric(horizontal: side),
                    TextDirection.ltr,
                  )
                  .horizontal,
            ));
    final wide = clear(RetroDesktopSpacing.s12);
    final narrow = clear(RetroDesktopSpacing.s6);
    final even =
        !constraints.hasBoundedWidth ||
        needs.every((need) => need + wide <= share);
    // Where equal cells would break a word, each is as wide as its own; under
    // each other they stand only where that has no room either.
    final close = !even && !fits(wide);
    final vertical = close && !fits(narrow);
    final beside = close ? narrow : wide;
    // A row of segments shows a button's face height, as every control that
    // stands in a row with buttons does (Platinum's frame round its cells,
    // Chisel's cells whole buttons), in a reach of its own: one top and one
    // bottom beside a push button, a popup or an icon button.
    // A style's sizes set the face's height (each cell's width is its face's own).
    final faceHeight = retroDesktopStyleBox(
      [widget.style, t.segmentedButtonTheme],
      const {},
      Size(0, retroDesktopButtonSurfaceHeight(context)),
    ).height;
    final cellHeight = faceHeight - 2 * rim;
    final reachHeight = math.max(RetroDesktopReach.least(context), faceHeight);
    // Where each cell's press puts its band (the frame's height, its cell
    // inside the rim): the middle, on a whole pixel, as a button's face.
    final frameTop = ((reachHeight - faceHeight) / 2).roundToDouble();
    final cellTop = frameTop + rim;
    final parts = <Widget>[];
    for (var i = 0; i < count; i++) {
      final option = widget.options[i];
      final live = widget.onChanged != null && option.enabled;
      final chosen = option.value == widget.value;
      _nodes[i].skipTraversal = i != entry;
      final cell = _cellShape(
        inner,
        first: i == 0,
        last: i == count - 1,
        rtl: rtl,
        vertical: vertical,
      );
      parts.add(
        RawArrowKeyControl(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: (_, event) => _keys(i, event),
            child: RetroDesktopPressable(
              focusShape: cell,
              label: option.name ?? option.label,
              // One choice: a radio in its group, as ui_core's RawSegmentedButton says it (checked, one of a group).
              checked: chosen,
              inGroup: true,
              focusNode: _nodes[i],
              onPressed: live
                  ? () {
                      if (!chosen) widget.onChanged!(option.value);
                    }
                  : null,
              builder: (context, states) =>
                  // Every cell's face is the button face's height inside the
                  // frame (the press centres it in its reach): one top and one
                  // bottom across the row, the chosen one's sunken face
                  // included. To the shared checks a cell is its band, the
                  // frame's rim above and below it included: what the eye
                  // reads as its top and bottom beside a button, whether a
                  // chosen cell's own top row is ink or shade.
                  RetroDesktopFaceBounds(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: vertical ? 0 : rim,
                      ),
                      child: ConstrainedBox(
                        constraints: vertical
                            ? BoxConstraints(minHeight: reachHeight)
                            : BoxConstraints.tightFor(height: cellHeight),
                        child: retroDesktopSurface(
                          // The chosen cell stays pressed in; its label never moves.
                          states: chosen
                              ? {...states, WidgetState.selected}
                              : states,
                          sunken: chosen,
                          // Flush in the row: an outside ring would cross its
                          // neighbours.
                          ringInside: true,
                          // A row's height is the button face's, its words on
                          // the middle: room of the cell's own above and below
                          // them left less than their line and cut its tails.
                          padding: EdgeInsets.symmetric(
                            horizontal: close && !vertical
                                ? RetroDesktopSpacing.s6
                                : RetroDesktopSpacing.s12,
                            vertical: vertical ? RetroDesktopSpacing.s8 : 0,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: states.contains(WidgetState.pressed)
                                ? [t.colors.platinum, t.colors.platinumDark]
                                : [t.colors.platinumLight, t.colors.platinum],
                          ),
                          component: t.segmentedButtonTheme.over(
                            RetroDesktopStyle(
                              backgroundColor: chosen
                                  ? WidgetStatePropertyAll(t.colors.highlight)
                                  : null,
                              // A segment is a button of a row: its words in
                              // the face every button's are.
                              textStyle: WidgetStatePropertyAll(
                                t.textTheme.chrome,
                              ),
                            ),
                          ),
                          style: (widget.style ?? const RetroDesktopStyle())
                              .over(
                                RetroDesktopStyle(
                                  shape: WidgetStatePropertyAll(cell),
                                  side: rim == 0
                                      ? null
                                      : const WidgetStatePropertyAll(
                                          BorderSide.none,
                                        ),
                                ),
                              ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (option.icon != null) ...[
                                // The glyph grows with the words beside it.
                                IconTheme.merge(
                                  data: const IconThemeData(
                                    applyTextScaling: true,
                                  ),
                                  child: retroDesktopGlyph(option.icon),
                                ),
                                const SizedBox(width: RetroDesktopSpacing.s6),
                              ],
                              Flexible(
                                child: RetroDesktopCaps(
                                  Text(
                                    option.label,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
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
      );
    }
    final divider = vertical
        ? SizedBox(
            height: rim,
            child: ColoredBox(color: t.colors.control),
          )
        : Padding(
            padding: EdgeInsets.only(
              top: cellTop,
              bottom: reachHeight - cellTop - cellHeight,
            ),
            child: SizedBox(
              width: rim,
              child: ColoredBox(color: t.colors.control),
            ),
          );
    final items = <Widget>[
      for (var i = 0; i < count; i++) ...[
        if (i > 0 && rim > 0) divider,
        vertical
            ? parts[i]
            : Expanded(
                flex: even ? 1 : (100 * (needs[i] + beside)).round(),
                child: parts[i],
              ),
      ],
    ];
    final contents = vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          )
        : SizedBox(
            height: reachHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          );
    final cells = rim == 0
        ? contents
        : Stack(
            children: [
              Positioned.fill(
                top: vertical ? 0 : frameTop,
                bottom: vertical ? 0 : reachHeight - frameTop - faceHeight,
                child: retroDesktopSurface(
                  states: const {},
                  scale: RetroDesktopSurfaceScale.button,
                  bevel: false,
                  component: t.segmentedButtonTheme.over(
                    RetroDesktopStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        t.colors.platinum,
                      ),
                      shape: WidgetStatePropertyAll(frameShape),
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: rim,
                  vertical: vertical ? rim : 0,
                ),
                child: contents,
              ),
            ],
          );
    if (!constraints.hasBoundedWidth) {
      // The width an app reserves, unless the words need more.
      final own = needs.fold<double>(0, math.max) + wide;
      return SizedBox(
        width: math.max(
          widget.rowSegmentWidth * count,
          own * count + (count + 1) * rim,
        ),
        child: cells,
      );
    }
    return vertical ? cells : _hugged(context, cells);
  }
}

/// The outline of a button in a row: [inner]'s corners at the two ends, and none between two buttons.
OutlinedBorder _cellShape(
  OutlinedBorder inner, {
  required bool first,
  required bool last,
  required bool rtl,
  required bool vertical,
}) {
  if (inner is! RoundedRectangleBorder) {
    return first && last ? inner : const RetroDesktopBorder.square();
  }
  final r = inner.borderRadius.resolve(TextDirection.ltr);
  final left = rtl ? last : first, right = rtl ? first : last;
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: (vertical ? first : left) ? r.topLeft : Radius.zero,
      bottomLeft: (vertical ? last : left) ? r.bottomLeft : Radius.zero,
      topRight: (vertical ? first : right) ? r.topRight : Radius.zero,
      bottomRight: (vertical ? last : right) ? r.bottomRight : Radius.zero,
    ),
  );
}

/// A slider for a number, such as a volume.
///
/// ```dart
/// RetroDesktopSlider(label: Text('Volume'), value: .5, onChanged: (_) {})
/// ```
class RetroDesktopSlider extends StatefulWidget {
  /// A slider from [min] to [max].
  const RetroDesktopSlider({
    super.key,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChanged,
    this.onChangeEnd,
    this.valueLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.showLabel = true,
    this.rowWidth = 240,
    this.mouseCursor,
  }) : assert(max > min),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Whether the label is shown; a screen reader reads it always.
  final bool showLabel;

  /// Its width in a row with other controls.
  final double rowWidth;

  /// The label above it.
  final Widget label;

  /// The number.
  final double value;

  /// The least number.
  final double min;

  /// The greatest number.
  final double max;

  /// Into how many steps it is divided; null for none.
  final int? divisions;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<double>? onChanged;

  /// Called with the number when the thumb is let go.
  final ValueChanged<double>? onChangeEnd;

  /// Writes the number, for its label and for a screen reader; null writes how far it is between [min] and [max], as a
  /// percentage.
  final String Function(double)? valueLabel;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final RetroDesktopStyle? style;

  /// The mouse pointer over it; null shows a hand.
  final MouseCursor? mouseCursor;

  @override
  State<RetroDesktopSlider> createState() => _SliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
        ),
      )
      ..add(DoubleProperty('rowWidth', rowWidth, defaultValue: 240))
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(double)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _SliderState extends State<RetroDesktopSlider> {
  final WidgetStatesController _states = WidgetStatesController();
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  double? _moved;
  bool _dragging = false;
  double get _span => widget.max - widget.min;
  double get _step => _span / (widget.divisions ?? 20);
  // Page Up and Page Down.
  double get _page => math.max(_step, _span / 10);
  bool get _enabled => widget.onChanged != null;
  double _snap(double raw) {
    final value = raw.clamp(widget.min, widget.max);
    final divisions = widget.divisions;
    return divisions == null
        ? value
        : widget.min +
              ((value - widget.min) / _span * divisions).round() /
                  divisions *
                  _span;
  }

  String _words(double value) =>
      widget.valueLabel?.call(value) ??
      RetroDesktopLocalizations.of(context)
          .formatPercent((value - widget.min) / _span);
  void _set(double raw) {
    final value = _snap(raw);
    if (value != (_moved ?? widget.value)) widget.onChanged?.call(value);
    _moved = value;
  }

  void _settle() {
    final value = _moved ?? widget.value;
    _moved = null;
    widget.onChangeEnd?.call(value);
  }

  void _stepBy(double step) {
    _set(widget.value + step);
    _settle();
  }

  void _pointer(Offset local, double width) {
    final ratio = ((local.dx - 10) / math.max(1, width - 20)).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _set(widget.min + (rtl ? 1 - ratio : ratio) * _span);
  }

  KeyEventResult _keys(FocusNode node, KeyEvent event) {
    if (!_enabled || (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    _pointerPosition = null;
    if (key == LogicalKeyboardKey.home) {
      _set(widget.min);
      _settle();
    } else if (key == LogicalKeyboardKey.end) {
      _set(widget.max);
      _settle();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _stepBy(_step);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _stepBy(-_step);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _stepBy(rtl ? _step : -_step);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _stepBy(rtl ? -_step : _step);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _stepBy(_page);
    } else if (key == LogicalKeyboardKey.pageDown) {
      _stepBy(-_page);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_sayFocus);
  }

  @override
  void didUpdateWidget(RetroDesktopSlider old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_sayFocus);
      _focus.addListener(_sayFocus);
    }
  }

  // The slider's node says whether its thumb holds the focus.
  void _sayFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_sayFocus);
    _ownFocus?.dispose();
    _states.dispose();
    super.dispose();
  }

  // Where _SliderPainter puts the thumb's box on a slider [width] wide.
  double _thumbLeft(double width, double thumb) {
    final ratio = ((widget.value - widget.min) / _span).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return 1 + math.max(0, width - thumb - 2) * (rtl ? 1 - ratio : ratio);
  }

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = _enabled;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _dragging) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    // A style's text style on the label and the reading.
    final words = RetroDesktopStyle.first<TextStyle>(
      [widget.style, t.sliderTheme],
      (s) => s.textStyle,
      const {},
    );
    return LimitedBox(
      maxWidth: widget.rowWidth,
      child: Semantics(
        container: true,
        slider: true,
        label: retroDesktopPlainText(widget.label),
        value: _words(widget.value),
        enabled: _enabled,
        // The node says the focus its thumb holds: a focus that comes through
        // the node (the browser's on the web, a reader's anywhere) reaches
        // the thumb, and its ring shows.
        focusable: _enabled,
        focused: _enabled ? _focus.hasFocus : null,
        onFocus: _enabled && defaultTargetPlatform != TargetPlatform.iOS
            ? _focus.requestFocus
            : null,
        increasedValue: _enabled ? _words(_snap(widget.value + _step)) : null,
        decreasedValue: _enabled ? _words(_snap(widget.value - _step)) : null,
        onIncrease: _enabled ? () => _stepBy(_step) : null,
        onDecrease: _enabled ? () => _stepBy(-_step) : null,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showLabel)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    RetroDesktopSlotText(
                      widget.label,
                      style: t.textTheme.body.merge(words),
                    ),
                    Text(
                      _words(widget.value),
                      style: t.textTheme.meta.merge(words),
                    ),
                  ],
                ),
              RawArrowKeyControl(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onKeyEvent: _keys,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final width = box.hasBoundedWidth
                          ? box.maxWidth
                          : widget.rowWidth;
                      // Taps and keyboard activation use RawButton. Only the drag recognizer lives here.
                      return RawDragEscape<double>(
                        value: widget.value,
                        onEscape: _enabled
                            ? (before) => widget.onChanged!(_moved = before)
                            : null,
                        child: GestureDetector(
                          excludeFromSemantics: true,
                          onHorizontalDragStart: !_enabled
                              ? null
                              : (details) {
                                  _pointerPosition = null;
                                  _focus.requestFocus();
                                  setState(() => _dragging = true);
                                  _states.update(WidgetState.pressed, true);
                                  _pointer(details.localPosition, width);
                                },
                          onHorizontalDragUpdate: !_enabled
                              ? null
                              : (details) =>
                                    _pointer(details.localPosition, width),
                          onHorizontalDragEnd: !_enabled
                              ? null
                              : (_) {
                                  setState(() => _dragging = false);
                                  _states.update(WidgetState.pressed, false);
                                  _settle();
                                },
                          onHorizontalDragCancel: !_enabled
                              ? null
                              : () {
                                  setState(() => _dragging = false);
                                  _states.update(WidgetState.pressed, false);
                                  _moved = null;
                                },
                          child: Listener(
                            onPointerDown: !_enabled
                                ? null
                                : (event) {
                                    _pointerPosition = event.localPosition;
                                  },
                            child: RetroDesktopPressable(
                              button: false,
                              focusNode: _focus,
                              autofocus: widget.autofocus,
                              statesController: _states,
                              cursor: _cursor(thumb: false),
                              onPressed: !_enabled
                                  ? null
                                  : () {
                                      final at = _pointerPosition;
                                      _pointerPosition = null;
                                      if (at == null) {
                                        _stepBy(_step);
                                      } else {
                                        _pointer(at, width);
                                        _settle();
                                      }
                                    },
                              // The thumb is the part you move: it, not the
                              // whole track, takes the focus ring.
                              builder: (context, states) => Builder(
                                builder: (context) {
                                  RetroDesktopHighlightClaim.maybeOf(context)
                                      ?.claim(context, states);
                                  // The thumb takes a style's sizes; the part is its height and the track's.
                                  final thumb = retroDesktopStyleBox(
                                    [widget.style, t.sliderTheme],
                                    states,
                                    const Size(18, 26),
                                  );
                                  return retroDesktopOwnSize(
                                    width: width,
                                    height: thumb.height + 6,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CustomPaint(
                                          painter: _SliderPainter(
                                            thumb: thumb,
                                            ring:
                                                states.contains(
                                                  WidgetState.focused,
                                                )
                                                ? t.focus
                                                : null,
                                            hover: null,
                                            chisel: t.chisel,
                                            hairline: t.strokes.hairline,
                                            ratio:
                                                (widget.value - widget.min) /
                                                _span,
                                            rtl:
                                                Directionality.of(context) ==
                                                TextDirection.rtl,
                                            colors: t.colors,
                                            shapes: t.shapes,
                                            trackShape: t.shapes.full,
                                            stroke: t.strokes.regular,
                                            states: states,
                                            style: widget.style,
                                            theme: t.sliderTheme,
                                          ),
                                        ),
                                        // The thumb grabs: a region over it,
                                        // where _SliderPainter puts it.
                                        Positioned(
                                          left: _thumbLeft(width, thumb.width),
                                          width: thumb.width,
                                          top: 0,
                                          bottom: 0,
                                          child: MouseRegion(
                                            cursor: _cursor(thumb: true),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Offset? _pointerPosition;
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    this.thumb = const Size(18, 26),
    required this.ratio,
    required this.shapes,
    required this.trackShape,
    required this.stroke,
    required this.rtl,
    required this.colors,
    required this.states,
    required this.theme,
    this.style,
    this.ring,
    this.hover,
    this.chisel = false,
    this.hairline = 1,
  });
  final bool chisel;
  final double hairline;
  final RetroDesktopFocusRing? ring;
  final Color? hover;
  final RetroDesktopShapes shapes;
  final OutlinedBorder trackShape;

  /// The size of the thumb.
  final Size thumb;

  /// The outline of the thumb without a style.
  OutlinedBorder get shapeDefault => shapes.small;
  final double stroke;
  final double ratio;
  final bool rtl;
  final RetroDesktopColors colors;
  final Set<WidgetState> states;
  final RetroDesktopStyle theme;
  final RetroDesktopStyle? style;
  @override
  void paint(Canvas canvas, Size size) {
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, theme], get, states);
    final edge = slot((s) => s.sideColor) ?? colors.control;
    final trackHeight = 6 * thumb.height / 26;
    final track = Rect.fromLTWH(
      thumb.width / 2 + 1,
      (size.height - trackHeight) / 2,
      math.max(0, size.width - thumb.width - 2),
      trackHeight,
    );
    final position = rtl ? 1 - ratio : ratio;
    final x = track.left + track.width * position;
    if (chisel && slot((s) => s.shape) == null) {
      _paintChisel(
        canvas,
        size,
        track,
        x,
        slot((s) => s.backgroundColor) ?? colors.highlight,
        slot((s) => s.foregroundColor) ??
            (states.contains(WidgetState.pressed)
                ? retroDesktopChiselHeldBox(colors)
                : colors.platinum),
      );
      return;
    }
    // A style's shape is the thumb's; the track keeps the theme's capsule.
    final trackOutline = trackShape.copyWith(
      side: slot((s) => s.side) ?? BorderSide(color: edge, width: stroke),
    );
    canvas.drawPath(
      trackOutline.getOuterPath(track),
      Paint()..color = colors.paper,
    );
    canvas.save();
    canvas.clipPath(trackOutline.getInnerPath(track));
    final fill = Rect.fromLTRB(
      rtl ? x : track.left + stroke,
      track.top + stroke,
      rtl ? track.right - stroke : x,
      track.bottom - stroke,
    );
    canvas.drawPath(
      RetroDesktopShapes.inset(trackOutline, stroke).getOuterPath(fill),
      Paint()..color = slot((s) => s.backgroundColor) ?? colors.highlight,
    );
    canvas.restore();
    trackOutline.paint(canvas, track);
    final grip = Rect.fromCenter(
      center: Offset(x, size.height / 2),
      width: thumb.width,
      height: thumb.height,
    );
    final shape = shapes
        .styled(
          slot((s) => s.shape),
          shapes.small,
          radius: slot((s) => s.borderRadius),
          corners: slot((s) => s.corners),
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        )
        .copyWith(
          side: slot((s) => s.side) ?? BorderSide(color: edge, width: stroke),
        );
    // Held, Platinum's thumb darkens and loses its lit edge, as its buttons do.
    final held = states.contains(WidgetState.pressed);
    canvas.drawPath(
      shape.getOuterPath(grip),
      Paint()
        ..color =
            slot((s) => s.foregroundColor) ??
            (held
                ? (colors.brightness == Brightness.dark
                      ? colors.platinum
                      : colors.platinumDark)
                : colors.platinumLight),
    );
    shape.paint(canvas, grip);
    canvas.save();
    canvas.clipPath(shape.getInnerPath(grip));
    if (!held) {
      canvas.drawLine(
        grip.topLeft + const Offset(1, 1),
        grip.topRight + const Offset(-1, 1),
        Paint()..color = colors.bevelLight,
      );
    }
    for (var delta = -3; delta <= 3; delta += 3) {
      canvas.drawLine(
        Offset(x + delta, grip.top + 6),
        Offset(x + delta, grip.bottom - 6),
        Paint()..color = colors.bevelDark,
      );
    }
    if (hover != null) {
      canvas.drawPath(shape.getInnerPath(grip), Paint()..color = hover!);
    }
    canvas.restore();
    final ring = this.ring;
    if (ring != null && ring.width > 0) {
      RetroDesktopShapes.outset(shape, ring.gap)
          .copyWith(
            side: BorderSide(
              color: ring.color ?? const Color(0xFF000000),
              width: ring.width,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          )
          .paint(canvas, grip.inflate(ring.gap));
    }
  }

  // The PC's trackbar: a sunken groove, and a grip that points down at it,
  // lit along its top and its start, dark along its end and its point (right
  // to left, the mirror). Focus is a dotted rectangle round the whole control.
  void _paintChisel(
    Canvas canvas,
    Size size,
    Rect groove,
    double x,
    Color fill,
    Color face,
  ) {
    final g = Rect.fromLTWH(
      groove.left,
      groove.top - 1,
      groove.width,
      groove.height + 2,
    );
    canvas.drawRect(g, Paint()..color = colors.paper);
    canvas.drawRect(
      rtl
          ? Rect.fromLTRB(x, g.top + 2, g.right - 2, g.bottom - 2)
          : Rect.fromLTRB(g.left + 2, g.top + 2, x, g.bottom - 2),
      Paint()..color = fill,
    );
    retroDesktopPaintChiselRect(
      canvas,
      g,
      retroDesktopChiselEdge(colors, sunken: true),
      outer: stroke,
      inner: hairline,
      litFromRight: rtl,
    );
    final l = (x - thumb.width / 2).roundToDouble(), r = l + thumb.width;
    final t = (size.height / 2 - thumb.height / 2).roundToDouble();
    final body = t + thumb.height * 18 / 26, point = t + thumb.height;
    final cx = (l + r) / 2;
    final grip = Path()
      ..addPolygon([
        Offset(l, t),
        Offset(r, t),
        Offset(r, body),
        Offset(cx, point),
        Offset(l, body),
      ], true);
    canvas.drawPath(grip, Paint()..color = face);
    // Right to left the grip's light stands at its top right: its lines are
    // drawn mirrored across its middle.
    canvas.save();
    if (rtl) {
      canvas.translate(l + r, 0);
      canvas.scale(-1, 1);
    }
    void line(List<Offset> pts, Color color) {
      canvas.drawPath(
        Path()..addPolygon(pts, false),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..isAntiAlias = false,
      );
    }

    // Held, the grip sinks: its bevel turns over, light below and toward the end.
    final held = states.contains(WidgetState.pressed);
    final light = held ? colors.outline : colors.bevelLight;
    final light2 = held ? colors.bevelDark : colors.platinumLight;
    final dark = held ? colors.bevelLight : colors.outline;
    final dark2 = held ? colors.platinumLight : colors.bevelDark;
    line([
      Offset(l + .5, body),
      Offset(l + .5, t + .5),
      Offset(r - .5, t + .5),
    ], light);
    line([Offset(l + .5, body), Offset(cx, point - .5)], light);
    line([
      Offset(l + 1.5, body - 1),
      Offset(l + 1.5, t + 1.5),
      Offset(r - 1.5, t + 1.5),
    ], light2);
    line([
      Offset(r - .5, t + .5),
      Offset(r - .5, body),
      Offset(cx, point - .5),
    ], dark);
    line([
      Offset(r - 1.5, t + 1.5),
      Offset(r - 1.5, body - .5),
      Offset(cx, point - 1.5),
    ], dark2);
    canvas.restore();
    final ring = this.ring;
    if (ring != null && ring.width > 0) {
      final box = (Offset.zero & size).deflate(ring.width / 2);
      final paint = Paint()
        ..color = ring.color ?? const Color(0xFF000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width
        ..isAntiAlias = false;
      final path = Path()..addRect(box);
      for (final contour in path.computeMetrics()) {
        for (var from = 0.0; from < contour.length; from += 2 * ring.width) {
          canvas.drawPath(
            contour.extractPath(
              from,
              math.min(from + ring.width, contour.length),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.chisel != chisel ||
      old.hairline != hairline ||
      old.ring != ring ||
      old.hover != hover ||
      old.shapes != shapes ||
      old.trackShape != trackShape ||
      old.thumb != thumb ||
      old.stroke != stroke ||
      old.ratio != ratio ||
      old.rtl != rtl ||
      old.colors != colors ||
      !setEquals(old.states, states) ||
      old.style != style ||
      old.theme != theme;
}
