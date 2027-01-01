import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawChartValueFormat;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// How charts write a value: 1.2k from a thousand on, and at most one decimal
/// below.
const RawChartValueFormat minimalChartValues = RawChartValueFormat.custom(
  _figure,
);

String _figure(double value, String figure, RawWidgetsLocalizations words) {
  final size = value.abs();
  if (size >= 10000) {
    return '${words.formatFigure(value / 1000, fractionDigits: 0)}k';
  }
  if (size >= 1000) {
    return '${words.formatFigure(value / 1000, fractionDigits: 1)}k';
  }
  return words.formatFigure(
    value,
    fractionDigits: value == value.roundToDouble() ? 0 : 1,
  );
}

/// [value] as [minimalChartValues] writes it, in the app's language.
String minimalChartFigure(BuildContext context, double value) =>
    minimalChartValues.format(value, RawWidgetsLocalizations.of(context));

/// [value] with at most one decimal, in the app's language.
String minimalPlainFigure(BuildContext context, double value) =>
    const RawChartValueFormat().format(
      value,
      RawWidgetsLocalizations.of(context),
      fractionDigits: value == value.roundToDouble() ? 0 : 1,
    );
