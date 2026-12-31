# Gauge: `TermGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`TermMeter`](meter.md) for a small bar in a row or a card.
- [`TermDialPicker`](dial-picker.md) for a value people set.
- [`TermSpinner`](circular-progress.md) for a task that is running.

## How it is made

`TermGauge(…)`

- `required double value`: The value.
- `double min = 0`: The start of the scale.
- `double max = 1`: The end of the scale.
- `double? low`: Below it a value is low; null for no such limit.
- `double? high`: Above it a value is high; null for no such limit.
- `double? optimum`: The best value, which says whether low, middle or high is good; null takes the middle of the scale.
- `String? label`: What is measured, before the value.
- `RawChartValueFormat? valueFormat`: How the value and the ends of the scale are written, with their unit; null writes a percentage.
- `int cols = 20`: The length of the bar in cells, if there is room.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `String? semanticValue`: The value for a screen reader; null reads it as it is written.

Has to be true: `min <= max`; `cols > 0`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`TermButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      TermGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      TermButton(
        label: const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}
```
