# Timeline in Material 3 Expressive

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material_expressive.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md) for a value that changes over time.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Track a parcel

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveTimeline(
            entries: [
              const ExpressiveTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const ExpressiveTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: What happened, in the order it is read.
- `currentStep`: The index of the entry that is current, if any.

API: [ExpressiveTimeline](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
