# Gauge: `ClayGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`ClayMeter`](meter.md) for a small bar in a row or a card.
- [`ClayDialPicker`](dial-picker.md) for a value people set.
- [`ClaySpinner`](circular-progress.md) for a task that is running.

## How it is made

`ClayGauge(…)`

- `required double value`: The value.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `double? low`: Values below this are low; null has no low range.
- `double? high`: Values above this are high; null has no high range.
- `double? optimum`: The best value, which decides which range is good; null uses the middle of the scale.
- `String? label`: What it measures, below the value.
- `RawChartValueFormat? valueFormat`: Writes the value and the ends of the scale, with their unit; null writes the numbers in the user's language.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: The value as a screen reader says it; null uses `valueFormat`.
- `double size = 168`: The width.

Has to be true: `min <= max`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`ClayButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      ClayButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
