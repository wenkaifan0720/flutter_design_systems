/// A field for a day and a time.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/segment_well.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../calendar/calendar.dart';

/// A field to type a day and a time, with a button that opens a calendar with a
/// field for the time.
///
/// What is chosen in the calendar counts only after "OK". A day outside
/// [firstDate] and [lastDate] shows an error.
///
/// ```dart
/// CivicDateTimePicker(labelText: 'When does the call start?', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
///
/// {@category Forms}
class CivicDateTimePicker extends StatelessWidget {
  /// A field for a day and a time.
  const CivicDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.chooseLabel,
    this.currentDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
    this.autofocus = false,
  });

  /// The day and the time; null for none.
  final DateTime? value;

  /// Called with the day and the time when both are complete, and with null
  /// when one of them is deleted. Null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as an example.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// The label of the button for the calendar; "Choose date and time" in the
  /// app's language when null.
  final String? chooseLabel;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The time in the opened calendar while [value] is null, 9:00 unless you set
  /// it. When null, the user has to type one.
  final RawTimeOfDay? initialTime;

  /// Whether it uses 24 hours; as the device or the language does when null.
  final bool? alwaysUse24HourFormat;

  /// {@macro civic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final enabled = change != null;
    final hasError = errorText != null || RawInputDecorator.isErrorOf(context);
    final framed =
        labelText != null ||
        helperText != null ||
        errorText != null ||
        RawInputDecorator.isErrorOf(context);
    // In dark mode what floats stands on the raised band, and the calendar on
    // it takes that band for its page.
    final face = t.isDark ? t.surface : t.background;
    final choose =
        chooseLabel ??
        civicLocalizedText(
          context,
          'Choose date and time',
          words.datePickerHelpText,
        );
    return RawPopover(
      semanticLabel: choose,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        // A month can't shrink: it opens on the side that holds it whole.
        fit: RawPopoverFit.whole,
        gap: CivicSpacing.s8,
      ),
      // The surface opens from the whole field, its label and help too, so
      // above the field it stands clear of the label.
      anchorBuilder: (context, anchor) {
        final row = Wrap(
          spacing: CivicSpacing.s8,
          runSpacing: CivicSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RawDateTimeField(
              value: value,
              onChanged: change,
              firstDate: firstDate,
              lastDate: lastDate,
              alwaysUse24HourFormat: alwaysUse24HourFormat,
              semanticLabel: labelText,
              autofocus: autofocus,
              segmentBuilder: (context, details) =>
                  CivicDateSegment(details: details),
              literalBuilder: civicSegmentLiteral,
              separatorBuilder: (context) =>
                  const SizedBox(width: CivicSpacing.s12),
              frameBuilder: (context, states, segments) => civicSegmentWell(
                context,
                states,
                segments,
                styles: [t.textFieldStyle],
                isError: hasError,
              ),
            ),
            RawOpener(
              isOpen: anchor.isOpen,
              child: CivicButton.secondary(
                onPressed: enabled ? anchor.toggle : null,
                icon: const CivicGlyph(RawGlyph.calendar),
                expand: false,
                child: Text(choose),
              ),
            ),
          ],
        );
        if (!framed) return row;
        return RawInputDecorator(
          labelText: labelText,
          helperText: helperText,
          errorText: errorText,
          enabled: enabled,
          builder: (context, parts) => CivicFieldFrame(parts: parts),
          child: row,
        );
      },
      overlayBuilder: (context, info) => FadeTransition(
        opacity: info.animation,
        child: SizedBox(
          width: math.min(
            // A month at the reader's text size, and the surface's padding.
            CivicCalendar.monthWidthOf(context) + 2 * CivicSpacing.s16,
            info.maxSize.width,
          ),
          child: DecoratedBox(
            decoration: civicFloating(
              color: face,
              hairline: t.floatingEdge,
              dark: t.isDark,
              shape: civicFieldPanelOutline(
                t,
                RawStyleOf([t.textFieldStyle], const {}),
              ),
            ),
            child: CivicTheme(
              data: t.copyWith(background: face),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(CivicSpacing.s16),
                  child: RawDateTimePicker(
                    initialValue: value,
                    initialTime: initialTime,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                    onCommit: (when) {
                      info.close();
                      change?.call(when);
                    },
                    onCancel: info.close,
                    builder: (context, picker) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CivicCalendar(
                          controller: picker.calendar,
                          autofocus: true,
                        ),
                        const SizedBox(height: CivicSpacing.s24),
                        // Civic's time input; Enter in it commits.
                        RawInputDecorator(
                          labelText: words.timePickerInputHelpText,
                          builder: (context, parts) =>
                              CivicFieldFrame(parts: parts),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: RawTimeField(
                              value: picker.time,
                              onChanged: picker.onTimeChanged,
                              onEditingComplete: picker.commit,
                              alwaysUse24HourFormat: alwaysUse24HourFormat,
                              semanticLabel: words.timePickerInputHelpText,
                              segmentBuilder: (context, details) =>
                                  CivicDateSegment(details: details),
                              literalBuilder: civicSegmentLiteral,
                              frameBuilder: (context, states, segments) =>
                                  civicSegmentWell(
                                    context,
                                    states,
                                    segments,
                                    styles: [t.textFieldStyle],
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: CivicSpacing.s8),
                        // GOV.UK's button group: the main action first.
                        Wrap(
                          spacing: CivicSpacing.s16,
                          runSpacing: CivicSpacing.s8,
                          children: [
                            CivicButton(
                              expand: false,
                              onPressed: picker.commit,
                              child: Text(words.okButtonLabel),
                            ),
                            CivicButton.secondary(
                              expand: false,
                              onPressed: picker.cancel,
                              child: Text(words.cancelButtonLabel),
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
    );
  }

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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}
