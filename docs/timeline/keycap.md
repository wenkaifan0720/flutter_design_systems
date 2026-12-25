# Timeline in Keycap

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/keycap.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/keycap.md) for a value that changes over time.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Track a parcel

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapTimeline(
            entries: [
              const KeycapTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const KeycapTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The entries, first to last.

API: [KeycapTimeline](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
