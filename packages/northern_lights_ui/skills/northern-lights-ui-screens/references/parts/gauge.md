# Gauge: `AuroraGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`AuroraMeter`](meter.md) for a small bar in a row or a card.
- [`AuroraDialPicker`](dial-picker.md) for a value people set.
- [`AuroraSpinner`](circular-progress.md) for a task that is running.

## How it is made

`AuroraGauge(…)`

- `required double value`: The value.
- `double min = 0`: The lowest value of the scale.
- `double max = 1`: The highest value of the scale.
- `double? low`: A value below this is low.
- `double? high`: A value above this is high.
- `double? optimum`: The best value.
- `Widget? label`: What is below the value.
- `double size = 168`: Its width.
- `AuroraChartValueFormat? valueFormat`: How the value is written; null writes it in percent of the scale.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value for a screen reader; null reads the one that is shown.

Has to be true: `min < max`.

Used with it: [`AuroraButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const AuroraChartValueFormat(suffix: ' GB'),
      ),
      AuroraButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
