# Gauge: `PolariscopeGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`PolariscopeMeter`](meter.md) for a small bar in a row or a card.
- [`PolariscopeDialPicker`](dial-picker.md) for a value people set.
- [`PolariscopeSpinner`](circular-progress.md) for a task that is running.

## How it is made

`PolariscopeGauge(…)`

- `required double value`: The value; outside `min` and `max` it is shown at the end.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Below this the value is low; null for no such limit.
- `double? high`: Above this the value is high; null for no such limit.
- `double? optimum`: The best value.
- `Widget? label`: The label under the value.
- `double size = 180`: The diameter.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value for a screen reader; null reads what is shown.
- `PolariscopeChartValueFormat? valueFormat`: How the value is written; as a whole percentage of the scale when null.

Has to be true: `min < max`.

Used with it: [`PolariscopeButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const PolariscopeChartValueFormat(suffix: ' GB'),
      ),
      PolariscopeButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
