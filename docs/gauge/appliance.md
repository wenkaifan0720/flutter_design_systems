# Gauge in Appliance

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/appliance.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/appliance.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/appliance.md) for a task that is running.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Check storage use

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

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value, which is kept between `min` and `max`.
- `min`: The least value.
- `max`: The largest value.
- `low`: Where the low part of the scale ends; null for none.
- `high`: Where the high part of the scale begins; null for none.
- `optimum`: The best value, which sets the good part of the scale; null is the middle.
- `label`: The label under the value, as "Speed".
- `valueFormat`: How the value and the ends of the scale are written.
- `size`: The width.

API: [ApplianceGauge](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
