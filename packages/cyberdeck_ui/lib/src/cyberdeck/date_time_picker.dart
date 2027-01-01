/// [CyberdeckDateTimePicker], a field for a day and a time.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'day_scroll.dart';
import 'error_cap.dart';
import 'field_inset.dart';
import 'label.dart';
import 'overlays.dart' show CyberdeckPopover;
import 'pickers.dart' show CyberdeckCalendar;
import 'text_field.dart';
import 'theme.dart';

// The space on both sides of a figure, for its light.
const double _figureRoom = CyberdeckSpacing.tight;

/// A field for a day and a time, such as when a meeting starts. They can be
/// typed, or chosen in a panel with a calendar and the time.
///
/// In the panel, OK takes the new value and Cancel or Escape keeps the old one.
/// A typed day outside [firstDate] and [lastDate] is an error.
///
/// ```dart
/// CyberdeckDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2030), onChanged: (when) {})
/// ```
class CyberdeckDateTimePicker extends StatelessWidget {
  /// A field with the day and time [value].
  const CyberdeckDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helperText,
    this.errorText,
    this.error,
    this.currentDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The day and the time; null for none.
  final DateTime? value;

  /// Called with the new day and time, or with null when a part of it is
  /// deleted; null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// The day that is marked as today; null takes the device's.
  final DateTime? currentDate;

  /// The time the panel has at first, if there is no [value]; null leaves it
  /// empty.
  final RawTimeOfDay? initialTime;

  /// Whether the time has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final isError =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    final picker = CyberdeckPopover(
      // The panel is named for what it is: the field already says its label.
      semanticLabel: words.datePickerHelpText,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: _panelWidth,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText ?? cyberdeckSemanticLabelOf(label),
        frameBuilder: (context, states, parts) => _well(
          context,
          {...states, if (anchor.isOpen) WidgetState.focused},
          parts,
          wrong: isError,
          end: RawOpener(
            isOpen: anchor.isOpen,
            child: CyberdeckIconButton(
              icon: cyberdeckGlyph(context, RawGlyph.calendar, size: 16),
              semanticLabel: words.datePickerHelpText,
              isSelected: anchor.isOpen,
              onPressed: enabled ? anchor.toggle : null,
            ),
          ),
        ),
        literalBuilder: _literal,
        separatorBuilder: (context) =>
            const SizedBox(width: CyberdeckSpacing.medium),
        segmentBuilder: _segment,
      ),
      overlayBuilder: (context, info) => RawDateTimePicker(
        initialValue: value,
        initialTime: initialTime,
        firstDate: firstDate,
        lastDate: lastDate,
        currentDate: currentDate,
        onCommit: (when) {
          info.close();
          onChanged?.call(when);
        },
        onCancel: info.close,
        // The panel scrolls where neither side of the field holds it whole.
        builder: (context, picker) => CyberdeckDayScroll(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The month bare on the panel: the panel is its frame.
              CyberdeckCalendar(
                controller: picker.calendar,
                firstDate: firstDate,
                lastDate: lastDate,
                style: const RawStyle(
                  backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
                  side: WidgetStatePropertyAll(BorderSide.none),
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
              ),
              const SizedBox(height: CyberdeckSpacing.regular),
              // The time in a well of its own; Enter commits.
              ExcludeSemantics(
                child: CyberdeckFieldLabel(Text(words.timePickerInputHelpText)),
              ),
              RawTimeField(
                value: picker.time,
                onChanged: picker.onTimeChanged,
                onEditingComplete: picker.commit,
                alwaysUse24HourFormat: alwaysUse24HourFormat,
                semanticLabel: words.timePickerInputHelpText,
                frameBuilder: (context, states, parts) =>
                    _well(context, states, parts, wrong: false),
                literalBuilder: _literal,
                segmentBuilder: _segment,
              ),
              const SizedBox(height: CyberdeckSpacing.regular),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: CyberdeckSpacing.small,
                runSpacing: CyberdeckSpacing.small,
                children: [
                  CyberdeckButton(
                    onPressed: picker.cancel,
                    child: Text(words.cancelButtonLabel),
                  ),
                  CyberdeckButton.primary(
                    onPressed: picker.commit,
                    child: Text(words.okButtonLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final errorWords = errorText ?? cyberdeckSemanticLabelOf(error);
    return RawInputDecorator(
      errorText: errorWords,
      isError: isError,
      enabled: enabled,
      mergeSemantics: false,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown != null)
            // The field says the label; the drawn one is silent.
            ExcludeSemantics(
              child: CyberdeckFieldLabel(
                shown,
                enabled: enabled,
                isError: isError,
              ),
            ),
          parts.control,
          if (isError || helperText != null)
            // The field says its words; an error without any is read itself.
            ExcludeSemantics(
              excluding: error == null || errorWords != null,
              child: CyberdeckFieldMessage(
                helperText: helperText,
                errorText: parts.errorText,
                error: error,
              ),
            ),
        ],
      ),
      child: picker,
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

// The panel's month as wide as the date picker's, with the panel's padding
// and edge.
const double _panelWidth = 312 + 2 * CyberdeckSpacing.regular + 3;

// The time picker's cut well round the figures, and [end] (the calendar
// key) at its end; it grows when the time moves under the day.
Widget _well(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final enabled = !states.contains(WidgetState.disabled);
  final focused = states.contains(WidgetState.focused);
  final layered = RawStyleOf(
    [theme.timePickerStyle, theme.textFieldStyle],
    {...states, if (wrong) WidgetState.error},
  );
  final border = cyberdeckBorder(theme, RawCorner.medium);
  return CyberdeckPips(
    shown: focused,
    color: c.focus,
    border: border,
    isField: true,
    isError: wrong,
    spec: const CyberdeckPipSpec.cut(10),
    child: CyberdeckSurface(
      style: layered,
      fill: enabled ? c.well : c.disabled,
      edge: cyberdeckStateEdge(
        layered,
        !enabled
            ? c.rule
            : wrong
            ? c.danger
            : focused
            ? c.line
            : c.edge,
        errorColor: c.danger,
      ),
      width: theme.stroke * (focused || wrong ? 1.5 : 1),
      foreground: enabled ? c.text : c.textFaint,
      border: border,
      builder: (context, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: cyberdeckGrownHeight(context, theme.controlHeight),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (wrong) cyberdeckErrorCap(context, border),
            Padding(
              padding: EdgeInsetsDirectional.only(
                // The first figure starts where a text field's text does.
                start: cyberdeckFieldInset(theme) - _figureRoom,
                end: wrong
                    ? cyberdeckErrorCapWidth
                    : end == null
                    ? CyberdeckSpacing.small
                    : CyberdeckSpacing.tight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: parts,
                    ),
                  ),
                  // As high as the field at most, whatever its target.
                  if (end != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: cyberdeckGrownHeight(
                          context,
                          theme.controlHeight,
                        ),
                      ),
                      child: end,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

TextStyle _digits(CyberdeckThemeData theme) => theme.textTheme.mono;

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = CyberdeckTheme.of(context);
  return Text(
    literal,
    style: _digits(theme).copyWith(color: theme.colors.textMuted),
  );
}

// A figure: set in the fill ink while it takes the typing, as the time
// picker's; a finger's floor high, its width its own, so the figures keep
// even gaps.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final focused = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: RawTapTargets.of(context).touch.height - 8,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: focused ? c.fill : c.well.withValues(alpha: 0),
          shape: cyberdeckBorder(theme, RawCorner.extraSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _figureRoom,
            vertical: CyberdeckSpacing.tight,
          ),
          child: Text(
            segment.text,
            style: _digits(theme).copyWith(
              fontWeight: FontWeight.w700,
              color: !enabled
                  ? c.textFaint
                  : focused
                  ? c.onFill
                  : segment.isPlaceholder
                  ? c.textFaint
                  : c.text,
            ),
          ),
        ),
      ),
    ),
  );
}
