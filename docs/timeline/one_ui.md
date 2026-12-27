# Timeline in One UI

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/one_ui.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/one_ui.md) for a value that changes over time.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Track a parcel

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneTimeline(
            entries: [
              const OneTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const OneTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          OneButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The events, from the top down. Each `OneTimelineEntry` has a title, and can have a time, details, a status, and a mark of its own such as `OneWorkMark`.

API: [OneTimeline](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
