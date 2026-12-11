/// Carbon's date-time picker: [CarbonDateTimePicker], a day and a time typed
/// in one field, or picked on one floating plane and committed once.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'layer.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/words.dart' show carbonTextOf;
import 'pickers.dart' show CarbonCalendar, CarbonTime;
import 'text_field.dart';
import 'theme.dart';

/// A day and a time as one value, such as when a call starts: typed into one
/// field (the day's figures, then the time's), or picked on a floating plane
/// the calendar key at the field's end opens: the month above an Enter time
/// field, Cancel and OK under them. Carbon has no date-time picker; this one
/// is its date picker and its time input on one plane, committed once as
/// MUI X's and Ant Design's are.
///
/// The plane holds a draft: a day picked and a time typed change only the
/// draft, OK (or Enter in the time) sends it to [onChanged] once, Cancel or
/// Escape drops it. The field sends a value once both its day and its time
/// are complete, and null when a figure is cleared. The day is kept between
/// [firstDate] and [lastDate]; one typed outside them puts the field in
/// error.
///
/// Tab goes through the day's figures and the time's, then to the calendar
/// key. A screen reader hears the field's label and its value, the plane as
/// a dialog and each day by its date. Right to left the figures and the
/// month's days run from the right; where the field is too narrow the time
/// moves under the day.
///
/// ```dart
/// CarbonDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
///
/// {@category Forms}
class CarbonDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
  const CarbonDateTimePicker({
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
    this.initialTime = const CarbonTime(hour: 9, minute: 0),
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

  /// The time the plane offers while [value] is null; null leaves it empty,
  /// so OK waits for one to be typed.
  final CarbonTime? initialTime;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      child: CarbonOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
            stiffness: CarbonMotion.of(context).panelSpring.stiffness,
          ),
          // The plane is named for what it is: the field already says its
          // label.
          semanticLabel: words.datePickerHelpText,
          placement: const RawPopoverPlacement(
            gap: CarbonSpacing.spacing02,
            margin: CarbonSpacing.spacing03,
            matchAnchorWidth: false,
            maxWidth: 760,
            preferredExtent: 380,
          ),
          anchorBuilder: (context, anchor) => RawDateTimeField(
            value: value,
            onChanged: onChanged,
            firstDate: firstDate,
            lastDate: lastDate,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
            semanticLabel: labelText ?? carbonTextOf(label),
            frameBuilder: (context, states, parts) => _box(
              context,
              {...states, if (anchor.isOpen) WidgetState.focused},
              parts,
              wrong: wrong,
              // Carbon's date picker keeps its calendar glyph at the field's
              // end; here it is a key of its own, after the figures.
              end: CarbonIconButton(
                icon: carbonGlyph(context, RawGlyph.calendar),
                semanticLabel: words.datePickerHelpText,
                onPressed: enabled ? anchor.toggle : null,
              ),
            ),
            literalBuilder: _literal,
            separatorBuilder: (context) =>
                const SizedBox(width: CarbonSpacing.spacing03),
            segmentBuilder: _segment,
          ),
          overlayBuilder: (context, info) => CarbonPanelReveal(
            animation: info.animation,
            below: info.side != RawPopoverSide.above,
            child: CarbonPanel(
              style: RawStyleOf([theme.popoverStyle], const {}),
              padding: const EdgeInsets.all(CarbonSpacing.spacing04),
              // On the plane's `layer-01`, its field takes the next field
              // colour, as a modal's do.
              child: SingleChildScrollView(
                child: CarbonLayer(
                  level: 1,
                  child: RawDateTimePicker(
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
                    builder: (context, picker) => ConstrainedBox(
                      // The month's width: the time and the keys under it span
                      // it.
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CarbonCalendar(
                            firstDate: firstDate,
                            lastDate: lastDate,
                            selectedDate: picker.calendar.selectedDate,
                            currentDate: currentDate,
                            autofocus: true,
                            onDateChanged: picker.calendar.select,
                          ),
                          const SizedBox(height: CarbonSpacing.spacing05),
                          // Carbon's time input, Enter in it commits.
                          CarbonField(
                            labelText: words.timePickerInputHelpText,
                            mergeSemantics: false,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: RawTimeField(
                                value: picker.time,
                                onChanged: picker.onTimeChanged,
                                onEditingComplete: picker.commit,
                                alwaysUse24HourFormat: alwaysUse24HourFormat,
                                semanticLabel: words.timePickerInputHelpText,
                                frameBuilder: (context, states, parts) =>
                                    _box(context, states, parts, wrong: false),
                                literalBuilder: _literal,
                                segmentBuilder: _segment,
                              ),
                            ),
                          ),
                          const SizedBox(height: CarbonSpacing.spacing05),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: CarbonSpacing.spacing03,
                            runSpacing: CarbonSpacing.spacing03,
                            children: [
                              CarbonButton.text(
                                small: true,
                                onPressed: picker.cancel,
                                child: Text(words.cancelButtonLabel),
                              ),
                              CarbonButton.primary(
                                small: true,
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
              ),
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
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// A field's box, as the time input's: the figures at its start, [end] (the
// calendar key) at its end; it grows when the time moves under the day.
Widget _box(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = CarbonTheme.of(context);
  return CarbonFieldBox(
    style: RawStyleOf(
      [theme.timeFieldStyle, theme.textFieldStyle],
      {...states, if (wrong) WidgetState.error},
    ),
    enabled: !states.contains(WidgetState.disabled),
    focused: states.contains(WidgetState.focused),
    focusShown: states.contains(WidgetState.focused),
    hovered: states.contains(WidgetState.hovered),
    isError: wrong || states.contains(WidgetState.error),
    padding: const EdgeInsetsDirectional.only(start: 13),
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

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = CarbonTheme.of(context);
  return Text(
    literal,
    style: theme.textTheme.bodyCompact01.tabular.copyWith(
      color: theme.colors.textSecondary,
    ),
  );
}

// A figure, as the time input's: the keys' segment washed in `interactive`,
// each a finger's floor at least.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  final touch = RawTapTargets.of(context).touch;
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: touch.width, minHeight: touch.height),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on ? CarbonColors.mix(c.interactive, 0.18, c.layer01) : null,
          borderRadius: const BorderRadius.all(Radius.circular(3)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Text(
            segment.text,
            style: theme.textTheme.bodyCompact01.tabular.copyWith(
              color: !enabled || segment.isPlaceholder
                  ? c.textDisabled
                  : c.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
