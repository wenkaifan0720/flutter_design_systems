# Timeline in Fluent 2

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/fluent2.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/fluent2.md) for a value that changes over time.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Track a parcel

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});
  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2Timeline(
            entries: [
              const Fluent2TimelineEntry(title: 'Packed', time: Text('10 am')),
              if (delivered)
                const Fluent2TimelineEntry(
                  title: 'Delivered',
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The events, in order.

API: [Fluent2Timeline](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Timeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
