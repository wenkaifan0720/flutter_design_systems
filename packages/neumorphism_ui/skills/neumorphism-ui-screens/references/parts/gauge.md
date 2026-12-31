# Gauge: `NeumorphicGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`NeumorphicMeter`](meter.md) for a small bar in a row or a card.
- [`NeumorphicKnob`](dial-picker.md) for a value people set.
- [`NeumorphicCircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`NeumorphicGauge(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required double value`: The value.
- `double min = 0`: The smallest value of the scale.
- `double max = 100`: The largest value of the scale.
- `double? now`: A second value to mark on the scale, such as the current one; null marks none.
- `required String figure`: The value as a text, in the middle.
- `required String name`: The name below the dial.
- `String? note`: A second text below the name.
- `Widget? noteIcon`: An icon before the `note`.
- `bool live = false`: Whether it has the accent colour, for something that is on.
- `VoidCallback? onPressed`: Called when it is pressed; null for a gauge that can't be pressed.

Has to be true: `min < max`.

Used with it: [`NeumorphicButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicGauge(
        value: used,
        max: 100,
        figure: '${used.round()} GB',
        name: 'Storage',
        note: used > 85
            ? 'Full'
            : used > 60
            ? 'Running low'
            : null,
      ),
      NeumorphicButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
