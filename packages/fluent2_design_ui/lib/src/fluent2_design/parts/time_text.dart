import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';

/// Writes a time in the app's language, such as "9:30 AM", or "09:30" with [use24Hour]; the device's setting when that
/// is null.
String Function(RawTimeOfDay time) fluent2TimeText(
  BuildContext context, {
  bool? use24Hour,
}) {
  final words = Fluent2Localizations.of(context);
  final figures = RawWidgetsLocalizations.of(context);
  final clock24 = use24Hour ?? MediaQuery.alwaysUse24HourFormatOf(context);
  return (time) {
    final mm = figures.formatMinute(time);
    if (clock24) {
      return '${figures.formatHour(time, alwaysUse24HourFormat: true)}:$mm';
    }
    final h = figures.formatDecimal(time.hourOfPeriod);
    return '$h:$mm ${time.isPm ? words.pm : words.am}';
  };
}
