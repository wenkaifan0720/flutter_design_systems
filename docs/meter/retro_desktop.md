# Meter in Retro Desktop

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/retro_desktop.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/retro_desktop.md) for one reading shown large.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Check room capacity

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopMeter(
            label: Text('Room capacity'),
            value: people.toDouble(),
            max: 8,
          ),
          const SizedBox(height: 12),
          Text('Using $people of 8 places'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(people == 8 ? 'Reset room' : 'Add two people'),
            onPressed: () =>
                setState(() => people = people == 8 ? 2 : people + 2),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    RawMeterPart('Photos', 84),
    RawMeterPart('Videos', 62),
    RawMeterPart('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(switch (picked) {
            null => '169 of 256 GB used',
            final i when i < parts.length =>
              '${parts[i].label}: ${parts[i].value.round()} GB',
            _ => 'Free: 87 GB',
          }),
          const SizedBox(height: 12),
          RetroDesktopMeter.parts(
            parts,
            label: Text('Storage'),
            total: 256,
            freeLabel: 'Free',
            formatValue: (size) => '${size.round()} GB',
            onActivePartChanged: (i) => setState(() => picked = i),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `max`: The greatest value.
- `label`: The label above it.
- `parts`: The values of a `RetroDesktopMeter.parts`.
- `total`: What the values are a share of; null takes their sum.
- `freeLabel`: The name for what is left of `total`, such as "Free"; null doesn't name it.
- `formatValue`: Writes a value, such as "84.2 GB"; null writes the number.
- `onActivePartChanged`: Called with the place in `parts` of the one that is chosen, with the length of `parts` for what is left, or with null.

API: [RetroDesktopMeter](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
