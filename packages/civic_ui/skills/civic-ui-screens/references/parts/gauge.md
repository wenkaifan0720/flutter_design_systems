# Gauge: `CivicGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`CivicMeter`](meter.md) for a small bar in a row or a card.
- [`CivicDialPicker`](dial-picker.md) for a value people set.
- [`CivicSpinner`](circular-progress.md) for a task that is running.

## How it is made

`CivicGauge(…)`

- `required double value`: The value; outside `min` and `max` it is shown at the end.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Below this the value is low; null for no such limit.
- `double? high`: Above this the value is high; null for no such limit.
- `double? optimum`: The best value.
- `String? label`: The label under the value.
- `RawChartValueFormat? valueFormat`: How the value, `min` and `max` are written; as plain numbers when null.
- `String? semanticLabel`: The name for a screen reader; `label` when null.
- `String? semanticValue`: What a screen reader says for the value; when null, the value as `valueFormat` writes it, or a percentage.
- `double size = 168`: The width.

Has to be true: `min <= max`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`CivicButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      CivicGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      CivicButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
