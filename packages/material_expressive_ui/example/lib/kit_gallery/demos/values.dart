/// Expressive's value pickers and figures drawn from data: a ruler, a dial,
/// a day with its time, a gauge, a heatmap and a scatter chart.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

/// A weight on a ruler, a step a tick.
class KitRulerSection extends StatefulWidget {
  /// The ruler's section.
  const KitRulerSection({super.key});

  @override
  State<KitRulerSection> createState() => _KitRulerSectionState();
}

class _KitRulerSectionState extends State<KitRulerSection> {
  double _kg = 72;

  @override
  Widget build(BuildContext context) => kitSection(
    'Ruler',
    children: [
      ExpressiveRulerPicker(
        value: _kg,
        onChanged: (next) => setState(() => _kg = next),
        min: 40,
        max: 120,
        label: 'Weight',
        valueFormat: const RawChartValueFormat(suffix: ' kg'),
      ),
    ],
  );
}

/// A thermostat on a dial, in half degrees.
class KitDialSection extends StatefulWidget {
  /// The dial's section.
  const KitDialSection({super.key});

  @override
  State<KitDialSection> createState() => _KitDialSectionState();
}

class _KitDialSectionState extends State<KitDialSection> {
  double _celsius = 21;

  @override
  Widget build(BuildContext context) => kitSection(
    'Dial',
    children: [
      ExpressiveDialPicker(
        value: _celsius,
        onChanged: (next) => setState(() => _celsius = next),
        min: 10,
        max: 30,
        step: .5,
        label: 'Thermostat',
        valueFormat: const RawChartValueFormat(
          suffix: ' °C',
          fractionDigits: 1,
        ),
      ),
    ],
  );
}

/// A call's day and time, typed or picked.
class KitDateTimeSection extends StatefulWidget {
  /// The date-time picker's section.
  const KitDateTimeSection({super.key});

  @override
  State<KitDateTimeSection> createState() => _KitDateTimeSectionState();
}

class _KitDateTimeSectionState extends State<KitDateTimeSection> {
  DateTime? _at = DateTime(2026, 12, 14, 9, 30);
  DateTime _month = DateTime(2026, 10);
  RawTimeRange? _hours = const RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => kitSection(
    'Day and time',
    children: [
      ExpressiveDateTimePicker(
        label: 'Call at',
        value: _at,
        onChanged: (next) => setState(() => _at = next),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
      ),
      ExpressiveDockedDatePicker(
        label: 'Invoice month',
        unit: RawCalendarUnit.month,
        value: _month,
        onChanged: (next) => setState(() => _month = next),
      ),
      ExpressiveTimeRangePicker(
        label: 'Opening hours',
        value: _hours,
        onChanged: (next) => setState(() => _hours = next),
      ),
    ],
  );
}

/// A gauge, a heatmap and a scatter chart.
class KitFiguresSection extends StatelessWidget {
  /// The figures' section.
  const KitFiguresSection({super.key});

  @override
  Widget build(BuildContext context) => kitSection(
    'Gauge, heatmap and scatter',
    children: const [
      ExpressiveGauge(
        value: 72,
        max: 120,
        high: 100,
        label: 'Speed',
        valueFormat: RawChartValueFormat(suffix: ' km/h'),
      ),
      ExpressiveHeatmap(
        semanticLabel: 'Commits',
        values: [
          [1, 0, 4, 2, 3],
          [2, 6, null, 1, 0],
          [0, 3, 5, 7, 2],
        ],
        rowLabels: ['Mon', 'Tue', 'Wed'],
        columnLabels: ['9 AM', '10 AM', '11 AM', '12 PM', '1 PM'],
      ),
      ExpressiveScatterChart(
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
      ),
    ],
  );
}
