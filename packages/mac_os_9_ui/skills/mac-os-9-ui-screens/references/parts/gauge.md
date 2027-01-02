# Gauge: `MacOs9Gauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`MacOs9Meter`](meter.md) for a small bar in a row or a card.
- [`MacOs9DialPicker`](dial-picker.md) for a value people set.
- [`MacOs9CircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`MacOs9Gauge(…)`

- `required double value`: The number.
- `double min = 0`: The start of the scale.
- `double max = 1`: The end of the scale.
- `double? low`: Below it the value is low.
- `double? high`: Above it the value is high.
- `double? optimum`: The best value.
- `Widget? label`: What the number is, below it.
- `double size = 150`: The width of the dial.
- `MacOs9ChartValueFormat? valueFormat`: Writes the number, such as with a unit.
- `String? semanticLabel`: What a screen reader calls it.

Has to be true: `min < max`.

Used with it: [`MacOs9Button`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Gauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const MacOs9ChartValueFormat(suffix: ' GB'),
      ),
      MacOs9Button(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
