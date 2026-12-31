# Gauge: `StreamlineGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`StreamlineMeter`](meter.md) for a small bar in a row or a card.
- [`StreamlineDialPicker`](dial-picker.md) for a value people set.
- [`StreamlineSpinner`](circular-progress.md) for a task that is running.

## How it is made

`StreamlineGauge(…)`

- `required double value`: The value.
- `double min = 0`: The least value of the scale.
- `double max = 1`: The largest value of the scale.
- `double? low`: Below this the value is low.
- `double? high`: Above this the value is high.
- `double? optimum`: The best value; null is the middle of the scale.
- `Widget? label`: A label under the value.
- `double size = 180`: The width and height.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value for a screen reader; null reads what is shown.
- `RawChartValueFormat? valueFormat`: How the value is written; null writes it as a percentage of the scale.

Has to be true: `min < max`.

Used with it: [`StreamlineButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const StreamlineChartValueFormat(suffix: ' GB'),
      ),
      StreamlineButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
