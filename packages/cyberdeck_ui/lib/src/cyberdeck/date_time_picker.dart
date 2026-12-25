/// Cyberdeck's date-time picker: [CyberdeckDateTimePicker], a day and a
/// time typed in one field, or picked on one panel and committed once.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'day_scroll.dart';
import 'error_cap.dart';
import 'label.dart';
import 'overlays.dart' show CyberdeckPopover;
import 'pickers.dart' show CyberdeckCalendar;
import 'text_field.dart';
import 'theme.dart';

/// A day and a time as one value, such as when a call starts: the day's
/// figures and the time's typed in one cut well, and a calendar key at its
/// end that opens a panel with the month, an Enter time well, Cancel and
/// OK. It is the date picker's calendar and the time picker's well
/// together, committed once as MUI X's and Ant Design's are.
///
/// The panel holds a draft: a day picked and a time typed change only the
/// draft, OK (or Enter in the time) sends it to [onChanged] once, Cancel or
/// Escape drops it. The field sends a value once both its day and its time
/// are complete, and null when a figure is cleared. The day is kept between
/// [firstDate] and [lastDate]; one typed outside them puts the field in
/// error.
///
/// Tab goes through the day's figures and the time's, then to the key; the
/// figure being typed is set in the fill ink, as the time picker's. A
/// screen reader hears the field's label and its value, the panel as a
/// dialog and each day by its date. Right to left the figures and the
/// month's days run from the right; where the field is too narrow the time
/// moves under the day.
///
/// ```dart
/// CyberdeckDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
class CyberdeckDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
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

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// The time the panel offers while [value] is null; null leaves it empty,
  /// so OK waits for one to be typed.
  final RawTimeOfDay? initialTime;

  /// Whether the clock runs to 24; null follows the platform.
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
          end: CyberdeckIconButton(
            icon: cyberdeckGlyph(context, RawGlyph.calendar, size: 16),
            semanticLabel: words.datePickerHelpText,
            isSelected: anchor.isOpen,
            onPressed: enabled ? anchor.toggle : null,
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
    return RawInputDecorator(
      errorText: errorText,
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
            // The field says its error; the drawn line is silent.
            ExcludeSemantics(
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
                start: CyberdeckSpacing.small,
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
                  ?end,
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
            horizontal: CyberdeckSpacing.tight,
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
