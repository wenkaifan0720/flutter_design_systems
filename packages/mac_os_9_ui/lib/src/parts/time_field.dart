import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'parts_field.dart';

/// A time of the day.
typedef MacOs9TimeOfDay = RawTimeOfDay;

/// A field for a time with two little arrows beside it.
///
/// The hour and the minute are separate: click one and type it, or change
/// it with the little arrows or the arrow keys.
///
/// ```dart
/// MacOs9TimeField(
///   labelText: 'Remind me at:',
///   value: reminder,
///   onChanged: (time) => setState(() => reminder = time),
/// )
/// ```
///
/// {@category Forms}
class MacOs9TimeField extends StatelessWidget {
  /// A time field with [value].
  const MacOs9TimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The time; null for none.
  final MacOs9TimeOfDay? value;

  /// Called with the new time, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<MacOs9TimeOfDay?>? onChanged;

  /// Whether it has a place for the seconds.
  final bool showSeconds;

  /// Whether the hours go from 0 to 23; null for what the device and the
  /// language use.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Return.
  final VoidCallback? onEditingComplete;

  /// The label before it.
  final String? labelText;

  /// What helps to fill it in, in small letters under the field.
  final String? helperText;

  /// What is wrong with the time, in red under the field.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize` and
  /// `textStyle`.
  final MacOs9Style? style;

  void _step(RawDateSegmentType part, int by) {
    final old = value;
    if (old == null) {
      final now = MacOs9TimeOfDay.fromDateTime(DateTime.now());
      return onChanged?.call(showSeconds ? now : now.replacing(second: 0));
    }
    onChanged?.call(macOs9TimeStepped(old, part, by));
  }

  @override
  Widget build(BuildContext context) => MacOs9PartsField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    onStep: onChanged == null ? null : _step,
    style: style,
    builder: (context, parts, frame) => RawTimeField(
      value: value,
      onChanged: onChanged,
      showSeconds: showSeconds,
      alwaysUse24HourFormat:
          alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context),
      autofocus: autofocus,
      onEditingComplete: onEditingComplete,
      semanticLabel: semanticLabel ?? labelText,
      literalBuilder: parts.literal,
      segmentBuilder: parts.segment,
      frameBuilder: frame,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MacOs9TimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// [time] with its [part] changed by [by], each part round its own circle.
RawTimeOfDay macOs9TimeStepped(
  RawTimeOfDay time,
  RawDateSegmentType part,
  int by,
) => switch (part) {
  RawDateSegmentType.minute => time.replacing(minute: (time.minute + by) % 60),
  RawDateSegmentType.second => time.replacing(second: (time.second + by) % 60),
  RawDateSegmentType.dayPeriod => time.replacing(hour: (time.hour + 12) % 24),
  _ => time.replacing(hour: (time.hour + by) % 24),
};
