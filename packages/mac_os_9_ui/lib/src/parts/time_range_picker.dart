import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'parts_field.dart';
import 'time_field.dart';

/// A field for a range of times in a day, such as opening hours: the user types
/// both, or changes them with the little arrows and the arrow keys.
///
/// An end before the start is on the next day, such as for a night shift. The field
/// says so below, with the length. A start that passes the end takes it along.
///
/// ```dart
/// MacOs9TimeRangePicker(
///   labelText: 'Opening hours:',
///   value: hours,
///   onChanged: (range) => setState(() => hours = range),
/// )
/// ```
///
/// For two dates with their times use two [MacOs9DatePicker]s.
///
/// {@category Forms}
class MacOs9TimeRangePicker extends StatefulWidget {
  /// A field with the range [value].
  const MacOs9TimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The range; null for none.
  final RawTimeRange? value;

  /// Called with the new range, or with null when a part of it is cleared or both
  /// times are the same, which is no range; null disables the field.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// Whether it has a 24-hour clock; null is as the user's device and language
  /// have it.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Enter.
  final VoidCallback? onEditingComplete;

  /// The label above it.
  final String? labelText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, below the field instead of [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize` and
  /// `textStyle`.
  final MacOs9Style? style;

  @override
  State<MacOs9TimeRangePicker> createState() => _MacOs9TimeRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _MacOs9TimeRangePickerState extends State<MacOs9TimeRangePicker> {
  // Whether the arrows change the end: the time that had the focus last.
  bool _isEnd = false;

  RawTimeRange _stepped(RawTimeRange? range, RawDateSegmentType part, int by) =>
      range == null
      ? const RawTimeRange(
          RawTimeOfDay(hour: 9, minute: 0),
          RawTimeOfDay(hour: 17, minute: 0),
        )
      : _isEnd
      ? RawTimeRange(range.start, macOs9TimeStepped(range.end, part, by))
      : range.withStart(macOs9TimeStepped(range.start, part, by));

  @override
  Widget build(BuildContext context) => RawTimeRangeDraft(
    value: widget.value,
    onChanged: widget.onChanged,
    builder: _build,
  );

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = MacOs9Theme.of(context);
    final words = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    return MacOs9PartsField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText ?? (isWrong ? words.sameTimesLabel : null),
      onStep: change == null
          ? null
          : (part, by) => change(_stepped(range, part, by)),
      style: widget.style,
      // The field itself says it to a screen reader.
      below: range == null || isWrong
          ? null
          : ExcludeSemantics(
              child: macOs9Label(
                Text(
                  [
                    words.durationLabel(range.duration),
                    if (range.endsNextDay) words.nextDayLabel,
                  ].join(' · '),
                ),
                style: theme.textTheme.caption,
                color: change == null
                    ? theme.colors.disabledText
                    : theme.colors.secondaryText,
                maxLines: null,
              ),
            ),
      builder: (context, parts, frame) => RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
        autofocus: widget.autofocus,
        onEditingComplete: widget.onEditingComplete,
        semanticLabel: widget.semanticLabel ?? widget.labelText,
        literalBuilder: parts.literal,
        separatorBuilder: (context) => parts.literal(context, ' – '),
        timeBuilder: (context, isEnd, states, time) {
          if (states.contains(WidgetState.focused)) _isEnd = isEnd;
          return time;
        },
        segmentBuilder: parts.segment,
        frameBuilder: frame,
      ),
    );
  }
}
