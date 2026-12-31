# Gauge: `FrostedGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`FrostedMeter`](meter.md) for a small bar in a row or a card.
- [`FrostedDialPicker`](dial-picker.md) for a value people set.
- [`FrostedCircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`FrostedGauge(…)`

- `required double value`: The value, between `min` and `max`.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Where the low zone ends; null for none.
- `double? high`: Where the high zone begins; null for none.
- `double? optimum`: The best value, whose zone is the good one; null for the middle.
- `String? label`: The text below the value.
- `RawChartValueFormat? valueFormat`: How the value and the ends of the scale are written.
- `String? semanticLabel`: Its name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader reads instead of the value.
- `double size = 168`: Its width.

Has to be true: `min <= max`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`FrostedButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      FrostedButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
