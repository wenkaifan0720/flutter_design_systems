/// Minimal's value pickers and figures drawn from data: a ruler, a dial, a
/// day with its time, a gauge and a scatter chart.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// A weight on a ruler, a step a tick.
class KitRulerDemo extends StatefulWidget {
  /// A ruler from 40 to 120 kg.
  const KitRulerDemo({super.key});

  @override
  State<KitRulerDemo> createState() => _KitRulerDemoState();
}

class _KitRulerDemoState extends State<KitRulerDemo> {
  double _kg = 72;

  @override
  Widget build(BuildContext context) => MinimalRulerPicker(
    value: _kg,
    onChanged: (next) => setState(() => _kg = next),
    min: 40,
    max: 120,
    label: 'Weight',
    valueFormat: const RawChartValueFormat(suffix: ' kg'),
  );
}

/// A thermostat on a dial, in half degrees.
class KitDialDemo extends StatefulWidget {
  /// A dial from 10 to 30 °C.
  const KitDialDemo({super.key});

  @override
  State<KitDialDemo> createState() => _KitDialDemoState();
}

class _KitDialDemoState extends State<KitDialDemo> {
  double _celsius = 21;

  @override
  Widget build(BuildContext context) => MinimalDialPicker(
    value: _celsius,
    onChanged: (next) => setState(() => _celsius = next),
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
  );
}

/// A call's day and time, typed or picked.
class KitDateTimeDemo extends StatefulWidget {
  /// A field holding a moment in 2026.
  const KitDateTimeDemo({super.key});

  @override
  State<KitDateTimeDemo> createState() => _KitDateTimeDemoState();
}

class _KitDateTimeDemoState extends State<KitDateTimeDemo> {
  DateTime? _at = DateTime(2026, 12, 14, 9, 30);

  @override
  Widget build(BuildContext context) => MinimalDateTimePicker(
    labelText: 'Call at',
    value: _at,
    onChanged: (next) => setState(() => _at = next),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
  );
}

/// A speed against its limit.
Widget kitSpecimenGauge() => const MinimalGauge(
  value: 72,
  max: 120,
  high: 100,
  label: 'Speed',
  valueFormat: RawChartValueFormat(suffix: ' km/h'),
);

/// Two kinds of pet by height and weight.
Widget kitSpecimenScatterChart() => const MinimalScatterChart(
  semanticLabel: 'Height and weight',
  series: [
    RawChartSeries(
      label: 'Cats',
      points: [
        RawChartPoint(4.0, 4.1),
        RawChartPoint(2.1, 3.9),
        RawChartPoint(2.6, 4.4),
        RawChartPoint(3.4, 5.2),
        RawChartPoint(4.8, 6.3),
      ],
    ),
    RawChartSeries(
      label: 'Dogs',
      points: [
        RawChartPoint(9.5, 12.0),
        RawChartPoint(7.2, 9.8),
        RawChartPoint(12.4, 15.1),
        RawChartPoint(10.8, 13.0),
      ],
    ),
  ],
);
