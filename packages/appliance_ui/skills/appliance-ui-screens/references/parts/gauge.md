# Gauge: `ApplianceGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`ApplianceMeter`](meter.md) for a small bar in a row or a card.
- [`ApplianceDialPicker`](dial-picker.md) for a value people set.
- [`ApplianceProgressRing`](circular-progress.md) for a task that is running.

## How it is made

`ApplianceGauge(…)`

- `required double value`: The value, which is kept between `min` and `max`.
- `double min = 0`: The least value.
- `double max = 1`: The largest value.
- `double? low`: Where the low part of the scale ends; null for none.
- `double? high`: Where the high part of the scale begins; null for none.
- `double? optimum`: The best value, which sets the good part of the scale; null is the middle.
- `String? label`: The label under the value, as "Speed".
- `RawChartValueFormat? valueFormat`: How the value and the ends of the scale are written.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader reads in place of the value.
- `double size = 168`: The width.

Has to be true: `min <= max`.

## Its pieces

`RawChartValueFormat(…)`: How a chart writes its values, such as with a unit: on the axis, for a screen reader and in its table.

- `String prefix = ''`: The text before the number.
- `String suffix = ''`: The text after the number, such as a unit, with a space before it if it needs one.
- `int? fractionDigits`: The number of decimals; null uses as many as the ticks of the axis have, or up to 3.

Has to be true: `fractionDigits == null || fractionDigits >= 0`.

`RawChartValueFormat.custom(…)`: Writes what `builder` returns, such as "1.2k". Also takes `RawChartValueBuilder builder`. Without `prefix`, `suffix`.

Used with it: [`ApplianceButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      ApplianceButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
