/// Fluent's date-time picker: [Fluent2DateTimePicker], a day and a time
/// typed in one input, or picked from its calendar's popover.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/measure.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../field/field.dart';
import '../input/field_core.dart';
import '../sheet.dart';
import 'date_picker.dart';

export 'package:ui_core/ui_core.dart' show RawTimeOfDay;

/// A day and a time in one field, as a meeting's start: Fluent's input
/// holding the day's and the time's figures, each typed in its place, and
/// its calendar button at the end. The button opens the date picker's
/// popover (a sheet under a finger on a phone) holding the month, the time
/// in an input of its own, and Cancel and OK: a day picked and a time typed
/// stay a draft until OK (or Enter in the time) commits them together, and
/// Escape or Cancel drops them.
///
/// Typed in the field, the value is sent once both the day and the time are
/// whole: never the day alone. A focused figure is marked in Fluent's
/// selection colour, and the input takes its brand underline. In a
/// [Fluent2FormField] the field's label names it and the field's error
/// gives it the danger stroke ([invalid], or any ui_core field decorator in
/// error, does the same). Right to
/// left the button stands at the left; at large text sizes the time moves
/// under the day.
class Fluent2DateTimePicker extends StatefulWidget {
  /// A date-time picker at [value].
  const Fluent2DateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.today,
    this.initialTime,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.appearance = Fluent2InputAppearance.outline,
    this.invalid = false,
    this.style,
  });

  /// The day and the time; null while none is chosen.
  final DateTime? value;

  /// Called with the day at the time once both are whole; null turns the
  /// field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The earliest day it takes.
  final DateTime firstDate;

  /// The latest day it takes.
  final DateTime lastDate;

  /// The day the calendar marks as today; null: the clock's.
  final DateTime? today;

  /// The time the popover offers with a day while [value] is null; null
  /// leaves it empty, so OK waits for one.
  final RawTimeOfDay? initialTime;

  /// Whether the time is written on a 24-hour clock; null: the platform's.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls the field; null: its form field's label.
  final String? semanticLabel;

  /// The input's appearance, as [Fluent2TextField]'s.
  final Fluent2InputAppearance appearance;

  /// Whether the value is wrong, drawn as the input's error.
  final bool invalid;

  /// The input's style over the theme's text field style.
  final Fluent2Style? style;

  @override
  State<Fluent2DateTimePicker> createState() => _Fluent2DateTimePickerState();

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
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _Fluent2DateTimePickerState extends State<Fluent2DateTimePicker> {
  final _portal = OverlayPortalController();

  void _hide() {
    if (_portal.isShowing) setState(_portal.hide);
  }

  Future<void> _open() async {
    if (Fluent2Layout.popsOver(context)) {
      setState(_portal.isShowing ? _portal.hide : _portal.show);
      return;
    }
    final words = RawWidgetsLocalizations.of(context);
    final picked = await Fluent2Sheet.show<DateTime>(
      context,
      title:
          widget.semanticLabel ??
          Fluent2FieldScope.maybeOf(context)?.label ??
          words.datePickerHelpText,
      builder: (sheetContext) => [
        _panel(
          sheetContext,
          onCommit: (when) => Navigator.of(sheetContext).pop(when),
          onCancel: () => Navigator.of(sheetContext).pop(),
        ),
      ],
    );
    if (mounted && picked != null) widget.onChanged?.call(picked);
  }

  // The month, the time in an input of its own, and Cancel and OK.
  Widget _panel(
    BuildContext context, {
    required ValueChanged<DateTime> onCommit,
    required VoidCallback onCancel,
  }) {
    final t = context.fluent2Theme;
    final words = RawWidgetsLocalizations.of(context);
    return RawDateTimePicker(
      initialValue: widget.value,
      initialTime: widget.initialTime,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.today,
      onCommit: onCommit,
      onCancel: onCancel,
      builder: (context, picker) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Fluent2Calendar(
              value: picker.calendar.selectedDate,
              onChanged: picker.calendar.select,
              today: widget.today,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
            ),
          ),
          SizedBox(height: t.spacing.m),
          // The input says its name; the drawn label is silent.
          ExcludeSemantics(
            child: Fluent2Label(Text(words.timePickerInputHelpText)),
          ),
          SizedBox(height: t.spacing.xxs),
          RawTimeField(
            value: picker.time,
            onChanged: picker.onTimeChanged,
            onEditingComplete: picker.commit,
            alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
            semanticLabel: words.timePickerInputHelpText,
            frameBuilder: (context, states, parts) => _frame(
              context,
              states,
              parts,
              appearance: Fluent2InputAppearance.outline,
              invalid: false,
            ),
            literalBuilder: _literal,
            segmentBuilder: _segment,
          ),
          SizedBox(height: t.spacing.l),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: t.spacing.s,
            runSpacing: t.spacing.s,
            children: [
              Fluent2Button(
                onPressed: picker.cancel,
                child: Text(words.cancelButtonLabel),
              ),
              Fluent2Button(
                appearance: Fluent2ButtonAppearance.primary,
                onPressed: picker.commit,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final words = RawWidgetsLocalizations.of(context);
    final scope = Fluent2FieldScope.maybeOf(context);
    final live = widget.onChanged != null;
    final invalid =
        widget.invalid ||
        (scope?.invalid ?? false) ||
        RawInputDecorator.isErrorOf(context);
    final open = _portal.isShowing;
    final m = Fluent2FieldMetrics.of(Fluent2InputSize.medium);
    // In a form's column, the column's width; elsewhere its figures with
    // their room and the button, at least 250: the day's and the time's
    // figures are never cut, so unlike a select's its own width is not held
    // to a control's widest, and at large text the time moves under the day.
    final figures = _figures(t);
    final content =
        2 +
        m.combined +
        fluent2TextWidth(context, const ['00/00/0000'], figures) +
        fluent2TextWidth(context, const ['00:00 AM'], figures) +
        12 * _segmentRoom +
        t.spacing.m +
        m.height +
        m.inner;
    Widget sized(Widget child) =>
        Fluent2FormColumn.of(context) || !fluent2Roomy(context)
        ? fluent2FieldWidth(context, content: content, child: child)
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.max(250.0, content)),
              child: child,
            ),
          );
    return sized(
      Fluent2FieldPopover(
        controller: _portal,
        width: _monthWidth(context) + 2 * t.spacing.m + 2,
        maxHeight: 640,
        onDismiss: _hide,
        popover: (context) => Fluent2PopoverSurface(
          padding: EdgeInsets.all(t.spacing.m),
          // In a window too short for the whole panel, it scrolls rather
          // than run past the popover.
          child: SingleChildScrollView(
            child: _panel(
              context,
              onCommit: (when) {
                _hide();
                widget.onChanged?.call(when);
              },
              onCancel: _hide,
            ),
          ),
        ),
        child: RawDateTimeField(
          value: widget.value,
          onChanged: widget.onChanged,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
          semanticLabel: widget.semanticLabel ?? scope?.label,
          frameBuilder: (context, states, parts) => _frame(
            context,
            {...states, if (open) WidgetState.focused},
            parts,
            appearance: widget.appearance,
            style: widget.style,
            invalid: invalid,
            end: Fluent2IconButton(
              Icon(Fluent2Icons.calendarLtr, size: m.glyph),
              semanticLabel: words.datePickerHelpText,
              size: Fluent2ButtonSize.small,
              selected: open,
              onPressed: live ? _open : null,
            ),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) => SizedBox(width: t.spacing.m),
          segmentBuilder: _segment,
        ),
      ),
    );
  }
}

// The calendar's month: seven days of the date picker's, growing with the
// text.
double _monthWidth(BuildContext context) {
  final style = context.fluent2Theme.body1Strong;
  final size = style.fontSize!;
  final grow =
      math.max(0.0, MediaQuery.textScalerOf(context).scale(size) - size) *
      (style.height ?? 1);
  return 7 * (32 + grow);
}

// The room either side of a figure, for its selection mark.
const double _segmentRoom = 2;

// Fluent's input round the figures, and [end] (the calendar button) at its
// end.
Widget _frame(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required Fluent2InputAppearance appearance,
  required bool invalid,
  Fluent2Style? style,
  Widget? end,
}) {
  final m = Fluent2FieldMetrics.of(Fluent2InputSize.medium);
  return Fluent2FieldFrame(
    appearance: appearance,
    style: style,
    focused: states.contains(WidgetState.focused),
    enabled: !states.contains(WidgetState.disabled),
    invalid: invalid,
    minHeight: m.height,
    padding: EdgeInsetsDirectional.only(
      start: m.combined - _segmentRoom,
      end: end == null ? m.combined : m.inner,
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
  );
}

TextStyle _figures(Fluent2ThemeData t) =>
    Fluent2FieldMetrics.typeOf(t, Fluent2InputSize.medium).figuresIn(t);

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final t = context.fluent2Theme;
  return Text(literal, style: _figures(t).c(t.colors.neutralForeground3));
}

// A figure: marked in the selection colour while it takes the typing, as
// selected words are in Fluent's input.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final t = context.fluent2Theme;
  final c = t.colors;
  final focused = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  // Each figure a pointer's least target (a finger's under a finger), its
  // mark tight round its figures.
  final least = Fluent2Layout.minTapTargetOf(context);
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: least.width, minHeight: least.height),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: focused
              ? c.brandBackground2Pressed.withValues(alpha: 0.6)
              : c.brandBackground2Pressed.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(t.radiusSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _segmentRoom),
          child: Text(
            segment.text,
            style: _figures(t).c(
              !enabled
                  ? c.neutralForegroundDisabled
                  : segment.isPlaceholder
                  ? c.neutralForeground4
                  : c.neutralForeground1,
            ),
          ),
        ),
      ),
    ),
  );
}
