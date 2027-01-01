/// The desktop's value pickers and figures drawn from data: a ruler, a dial,
/// a date with its time, a gauge, a heatmap and a scatter chart.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';

/// A weight on a ruler, a step a tick.
Widget kitSpecimenRulerPicker() => kitValue(
  72.0,
  (value, change) => RetroDesktopRulerPicker(
    value: value,
    onChanged: change,
    min: 40,
    max: 120,
    label: 'Weight',
    valueFormat: const RawChartValueFormat(suffix: ' kg'),
  ),
);

/// A thermostat on a dial, in half degrees.
Widget kitSpecimenDialPicker() => kitValue(
  21.0,
  (value, change) => RetroDesktopDialPicker(
    value: value,
    onChanged: change,
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
  ),
);

/// The month of a bill.
Widget kitSpecimenMonthPicker() => kitValue<DateTime>(
  DateTime(2026, 11),
  (value, change) => RetroDesktopDateField(
    labelText: 'Bill for',
    unit: RawCalendarUnit.month,
    value: value,
    onChanged: change,
    firstDate: DateTime(2024),
    lastDate: DateTime(2027),
    currentDate: DateTime(2026, 11, 6),
  ),
);

/// A shop's hours, typed or picked.
Widget kitSpecimenTimeRangePicker() => kitValue<RawTimeRange?>(
  const RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  ),
  (value, change) => RetroDesktopTimeRangePicker(
    labelText: 'Opening hours',
    value: value,
    onChanged: change,
  ),
);

/// A call's day and time, typed or picked.
Widget kitSpecimenDateTimePicker() => kitValue<DateTime?>(
  DateTime(2026, 12, 14, 9, 30),
  (value, change) => RetroDesktopDateTimePicker(
    labelText: 'Call at',
    value: value,
    onChanged: change,
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
  ),
);

/// A speed against its limit.
Widget kitSpecimenGauge() => const RetroDesktopGauge(
  value: 72,
  max: 120,
  high: 100,
  label: 'Speed',
  valueFormat: RawChartValueFormat(suffix: ' km/h'),
);

/// Commits by weekday and hour.
Widget kitSpecimenHeatmap() => const RetroDesktopHeatmap(
  semanticLabel: 'Commits',
  values: [
    [1, 0, 4, 2, 3],
    [2, 6, null, 1, 0],
    [0, 3, 5, 7, 2],
  ],
  rowLabels: ['Mon', 'Tue', 'Wed'],
  columnLabels: ['9 AM', '10 AM', '11 AM', '12 PM', '1 PM'],
);

/// Two kinds of pet by height and weight.
Widget kitSpecimenScatterChart() => const RetroDesktopScatterChart(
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
