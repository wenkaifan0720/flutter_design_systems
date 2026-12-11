/// Civic's date-time picker: [CivicDateTimePicker], a day and a time typed
/// in one well, or chosen on a calendar with the time under it and
/// committed once.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/segment_well.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../calendar/calendar.dart';

/// A day and a time as one value, such as when a call starts: the day's
/// figures and the time's typed in one square well, and beside it a
/// "Choose date and time" button that opens the calendar with an Enter
/// time field under it, OK and Cancel. GOV.UK asks for a date and a time
/// as two questions; this one is its date picker and its time input on one
/// surface, committed once, for where the two make one answer.
///
/// The surface holds a draft: a day chosen and a time typed change only
/// the draft, OK (or Enter in the time) sends it to [onChanged] once,
/// Cancel or Escape drops it. The well sends a value once both its day and
/// its time are complete, and null when a figure is cleared. The day is
/// kept between [firstDate] and [lastDate]; one typed outside them puts the
/// well in error.
///
/// Tab goes through the day's figures and the time's, then to the button.
/// A screen reader hears the field's label and its value, the surface as a
/// dialog and each day by its date. Right to left the figures and the
/// month's days run from the right; where the line is too narrow the button
/// moves under the well, and the time under the day.
///
/// ```dart
/// CivicDateTimePicker(labelText: 'When does the call start?', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
///
/// {@category Forms}
class CivicDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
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

  /// The day and time; null while there is none.
  final DateTime? value;

  /// A day and a time committed or typed, or null when a figure is cleared;
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The question.
  final String? labelText;

  /// An example of the answer.
  final String? helperText;

  /// What to fix; null while the answer is fine.
  final String? errorText;

  /// The button's words.
  ///
  /// Null says "Choose date and time" in English, Material's
  /// `datePickerHelpText` in another language.
  final String? chooseLabel;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// The time the surface offers while [value] is null; null leaves it
  /// empty, so OK waits for one to be typed.
  final RawTimeOfDay? initialTime;

  /// Whether the clock runs 0 to 23; null: the platform's or the locale's.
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
    // By night what floats stands on the raised band, and the calendar on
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
            CivicButton.secondary(
              onPressed: enabled ? anchor.toggle : null,
              icon: const CivicGlyph(RawGlyph.calendar),
              expand: false,
              child: Text(choose),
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
              shape: t.shapeScheme.corners.border(RawCorner.small),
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
