# Gauge in Neumorphism

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/neumorphism.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/neumorphism.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/neumorphism.md) for a task that is running.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Check storage use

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

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading, between min and max.
- `max`: The scale's greatest value.
- `figure`: The reading as written in the middle ("72 GB").
- `name`: What it measures; a screen reader hears it as the name.
- `note`: A line under the figure ("Running low"), heard after the figure.

API: [NeumorphicGauge](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
