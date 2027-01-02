import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'spin.dart';
import 'time_parts.dart';

/// A field for a range of times in a day, such as working hours: the user types
/// both, or changes them with the buttons and the arrow keys.
///
/// An end before the start is on the next day, such as for a night shift. The field
/// says so below, with the length. A start that passes the end takes it along.
///
/// ```dart
/// Win95TimeRangePicker(
///   labelText: 'Working hours:',
///   value: hours,
///   onChanged: (range) => setState(() => hours = range),
/// )
/// ```
///
/// For two dates with their times use two [Win95DatePicker]s.
///
/// {@category Forms}
class Win95TimeRangePicker extends StatefulWidget {
  /// A field with the range [value].
  const Win95TimeRangePicker({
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

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style of its two buttons, over [Win95ThemeData.numberFieldStyle]. The
  /// field itself has [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95TimeRangePicker> createState() => _Win95TimeRangePickerState();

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

class _Win95TimeRangePickerState extends State<Win95TimeRangePicker> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'Win95TimeRangePicker',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // What the buttons change: what had the focus last.
  RawDateSegmentType _at = RawDateSegmentType.hour;
  bool _isEnd = false;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  void _focus() {
    if (_parts.hasFocus) return;
    _parts.traversalDescendants.firstOrNull?.requestFocus();
  }

  RawTimeRange _stepped(RawTimeRange? range, int by) => range == null
      ? const RawTimeRange(
          RawTimeOfDay(hour: 9, minute: 0),
          RawTimeOfDay(hour: 17, minute: 0),
        )
      : _isEnd
      ? RawTimeRange(range.start, Win95TimeParts.step(range.end, _at, by))
      : range.withStart(Win95TimeParts.step(range.start, _at, by));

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
    final theme = Win95Theme.of(context);
    final enabled = change != null;
    final parts = Win95TimeParts.of(context, enabled: enabled);
    final words = RawPeriodWords.of(context);
    Widget button(int by) => Win95SpinButton(
      isIncrement: by > 0,
      onStep: enabled ? () => change(_stepped(range, by)) : null,
      mouseCursor: win95Cursor([widget.style, theme.numberFieldStyle]),
    );
    final isWrong = range != null && range.isEmpty;
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText ?? (isWrong ? words.sameTimesLabel : null),
      enabled: enabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Win95Spin(
            onPressed: enabled ? _focus : null,
            decrement: button(-1),
            increment: button(1),
            field: Focus(
              focusNode: _parts,
              includeSemantics: false,
              child: RawTimeRangeField(
                value: range,
                onChanged: change,
                alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
                autofocus: widget.autofocus,
                onEditingComplete: widget.onEditingComplete,
                semanticLabel: widget.semanticLabel,
                literalBuilder: parts.literal,
                separatorBuilder: (context) => parts.literal(context, ' – '),
                timeBuilder: (context, isEnd, states, time) {
                  if (states.contains(WidgetState.focused)) _isEnd = isEnd;
                  return time;
                },
                segmentBuilder: (context, part) {
                  if (part.states.contains(WidgetState.focused)) {
                    _at = part.type;
                  }
                  return parts.segment(context, part);
                },
                frameBuilder: parts.frame,
              ),
            ),
          ),
          // The field itself says it to a screen reader.
          if (range != null && !isWrong)
            ExcludeSemantics(
              child: win95Padding(
                context,
                win95Label(
                  context,
                  Text(
                    [
                      words.durationLabel(range.duration),
                      if (range.endsNextDay) words.nextDayLabel,
                    ].join(' · '),
                  ),
                  style: theme.textTheme.caption,
                  color: enabled
                      ? theme.colors.secondaryText
                      : theme.colors.disabledText,
                  maxLines: null,
                ),
                top: 3,
              ),
            ),
        ],
      ),
    );
  }
}
