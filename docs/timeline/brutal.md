# Timeline in Brutalism

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/brutal.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/brutal.md) for a value that changes over time.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Track a parcel

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalTimeline(
            entries: [
              const BrutalTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const BrutalTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The stops.
- `style`: Its style, over BrutalThemeData.timelineStyle.

API: [BrutalTimeline](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
