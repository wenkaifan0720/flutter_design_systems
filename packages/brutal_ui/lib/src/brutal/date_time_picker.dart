/// Brutal's date-time picker: [BrutalDateTimePicker], a day and a time typed
/// in one field, or picked on one panel and committed once.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'pickers.dart' show BrutalCalendar, BrutalTime;
import 'shared/field_frame.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

/// A day and a time as one value, such as when a call starts: typed into one
/// ruled field (the day's figures, then the time's), or picked on the panel
/// the calendar cell at the field's end opens: the month above an Enter time
/// field, Cancel and OK under them. It is the date picker's field and panel
/// with figures to type, committed once as MUI X's and Ant Design's are.
///
/// The panel holds a draft: a day picked and a time typed change only the
/// draft, OK (or Enter in the time) sends it to [onChanged] once, Cancel or
/// Escape drops it. The field sends a value once both its day and its time
/// are complete, and null when a figure is cleared. The day is kept between
/// [firstDate] and [lastDate]; one typed outside them puts the field in
/// error.
///
/// Tab goes through the day's figures and the time's, then to the calendar
/// cell; the figure being typed turns over, ink for paper. A screen reader
/// hears the field's label and its value, the panel as a dialog and each day
/// by its date. Right to left the figures and the month's days run from the
/// right; where the field is too narrow the time moves under the day.
///
/// ```dart
/// BrutalDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
///
/// {@category Inputs}
class BrutalDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
  const BrutalDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.initialTime = const BrutalTime(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The day and time; null while there is none.
  final DateTime? value;

  /// A day and a time committed or typed, or null when a figure is cleared;
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// The time the panel offers while [value] is null; null leaves it empty,
  /// so OK waits for one to be typed.
  final BrutalTime? initialTime;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return BrutalFieldFrame(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: theme.motion.overlaySpring.dampingRatio,
          stiffness: theme.motion.overlaySpring.stiffness,
        ),
        // The panel is named for what it is: the field already says its
        // label.
        semanticLabel: words.datePickerHelpText,
        // It meets the field on the field's own rule, below it or above it,
        // as the date picker's calendar does.
        placement: RawPopoverPlacement(
          gap: -theme.borderWidth,
          margin: BrutalSpacing.small,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) => RawDateTimeField(
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? brutalTextOf(label),
          frameBuilder: (context, states, parts) => _field(
            context,
            {...states, if (anchor.isOpen) WidgetState.focused},
            parts,
            wrong: wrong,
            end: _CalendarCell(
              semanticLabel: words.datePickerHelpText,
              onPressed: enabled ? anchor.toggle : null,
              expanded: anchor.isOpen,
              wrong: wrong,
            ),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) =>
              const SizedBox(width: BrutalSpacing.small),
          segmentBuilder: _segment,
        ),
        overlayBuilder: (context, info) => _panel(
          context,
          info,
          RawDateTimePicker(
            initialValue: value,
            initialTime: switch (initialTime) {
              final time? => RawTimeOfDay(hour: time.hour, minute: time.minute),
              null => null,
            },
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            onCommit: (when) {
              info.close();
              onChanged?.call(when);
            },
            onCancel: info.close,
            builder: (context, picker) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrutalCalendar(
                  firstDate: firstDate,
                  lastDate: lastDate,
                  selectedDate: picker.calendar.selectedDate,
                  currentDate: currentDate,
                  autofocus: true,
                  onDateChanged: picker.calendar.select,
                ),
                const SizedBox(height: BrutalSpacing.regular),
                // The time, typed in the field's figures; Enter commits.
                BrutalFieldFrame(
                  labelText: words.timePickerInputHelpText,
                  child: RawTimeField(
                    value: picker.time,
                    onChanged: picker.onTimeChanged,
                    onEditingComplete: picker.commit,
                    alwaysUse24HourFormat: alwaysUse24HourFormat,
                    semanticLabel: words.timePickerInputHelpText,
                    frameBuilder: (context, states, parts) =>
                        _field(context, states, parts, wrong: false),
                    literalBuilder: _literal,
                    segmentBuilder: _segment,
                  ),
                ),
                const SizedBox(height: BrutalSpacing.regular),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: BrutalSpacing.small,
                  runSpacing: BrutalSpacing.small,
                  children: [
                    BrutalButton(
                      onPressed: picker.cancel,
                      child: Text(words.cancelButtonLabel),
                    ),
                    BrutalButton.filled(
                      onPressed: picker.commit,
                      child: Text(words.okButtonLabel),
                    ),
                  ],
                ),
              ],
            ),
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
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// The text field's ruled surface round the figures, and [end] (the calendar
// cell) behind a rule at its end; it grows when the time moves under the day.
Widget _field(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final enabled = !states.contains(WidgetState.disabled);
  final layered = RawStyleOf(
    [theme.textFieldStyle],
    {...states, if (wrong) WidgetState.error},
  );
  final rule =
      layered.ruleColor(c) ??
      (!enabled
          ? c.disabled
          : wrong
          ? c.danger
          : c.foreground);
  final fill = layered.backgroundColor ?? c.surface;
  final height = brutalGrownHeight(
    context,
    layered.minimumSize?.height ?? theme.controlHeight,
  );
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: BrutalRuledSurface(
      states: states,
      motion: theme.motion.color,
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: fill,
          border: rule,
          foreground: c.foreground,
          focus: states.contains(WidgetState.focused)
              ? (wrong ? c.danger : theme.focusColorOn(fill))
              : rule.withValues(alpha: 0),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: BrutalSpacing.small,
                  vertical: BrutalSpacing.tight,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: parts,
                ),
              ),
            ),
            if (end != null) ...[
              SizedBox(
                width: theme.borderWidth,
                child: ColoredBox(color: rule),
              ),
              SizedBox(width: height - 2 * theme.borderWidth, child: end),
            ],
          ],
        ),
      ),
    ),
  );
}

// The calendar's cell at the field's end, as the date picker's: its glyph,
// turned over while held.
class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.semanticLabel,
    required this.onPressed,
    required this.expanded,
    required this.wrong,
  });

  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      expanded: expanded,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      mouseCursor: brutalCursor([theme.textFieldStyle]),
      builder: (context, states, _) {
        final enabled = !states.contains(WidgetState.disabled);
        final held = enabled && states.contains(WidgetState.pressed);
        final rule = !enabled
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground;
        final focused = states.contains(WidgetState.focused);
        return ColoredBox(
          color: held || focused ? rule : rule.withValues(alpha: 0),
          child: Center(
            child: brutalGlyph(
              context,
              RawGlyph.calendar,
              size: 20,
              color: held || focused
                  ? c.surface
                  : enabled
                  ? c.foreground
                  : c.disabled,
            ),
          ),
        );
      },
    );
  }
}

// The date picker's panel: a surface on the rule with its hard shadow, as
// wide as a month.
Widget _panel(BuildContext context, RawPopoverInfo info, Widget child) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final inset = BrutalSpacing.medium + theme.borderWidth;
  // A month's width, growing with the reader's text up to half as wide
  // again, or the field's where that is wider.
  final grow = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
    1.0,
    1.5,
  );
  final width = math.min(
    math.max(info.anchorRect.width, (320.0 + 2 * inset) * grow),
    info.maxSize.width,
  );
  return FadeTransition(
    opacity: info.animation,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: info.maxSize.height,
        minWidth: width,
        maxWidth: width,
      ),
      child: BrutalSurface(
        decoration: BrutalSurfaceDecoration(
          fill: c.surface,
          border: theme.ruleColor,
          foreground: c.foreground,
          shadow: theme.shadowColor,
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(BrutalSpacing.medium),
          child: child,
        ),
      ),
    ),
  );
}

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = BrutalTheme.of(context);
  return Text(
    literal,
    style: theme.textTheme.body.copyWith(
      color: theme.colors.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

// A figure: turned over, ink for paper, while it takes the typing; a
// finger's floor high, the field's whole line its target.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  final touch = RawTapTargets.of(context).touch;
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: touch.height),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: ColoredBox(
        color: on ? c.foreground : c.foreground.withValues(alpha: 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrutalSpacing.tight,
            vertical: 2,
          ),
          child: Text(
            segment.text,
            style: theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: on
                  ? c.surface
                  : !enabled
                  ? c.disabled
                  : segment.isPlaceholder
                  ? c.textMuted
                  : c.foreground,
            ),
          ),
        ),
      ),
    ),
  );
}
