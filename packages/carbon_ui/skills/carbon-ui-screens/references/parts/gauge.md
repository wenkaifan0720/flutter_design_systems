# Gauge: `CarbonGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`CarbonMeter`](meter.md) for a small bar in a row or a card.
- [`CarbonDialPicker`](dial-picker.md) for a value people set.
- [`CarbonSpinner`](circular-progress.md) for a task that is running.

## How it is made

`CarbonGauge(…)`

- `required double value`: The value; outside the scale it shows the nearest end.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Where the low part of the scale ends; null for none.
- `double? high`: Where the high part of the scale starts; null for none.
- `double? optimum`: The best value: the part of the scale it is in is the good one.
- `String? label`: The label below the value, also the name for a screen reader.
- `RawChartValueFormat? valueFormat`: How the value and the two ends are written, such as with a unit; null writes the value as a percentage.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader reads as the value; null uses the text that is shown.
- `double size = 168`: Its width; it is a little more than half as high.

Has to be true: `min <= max`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`CarbonButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CarbonGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      CarbonButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
