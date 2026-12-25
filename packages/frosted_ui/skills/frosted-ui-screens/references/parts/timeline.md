# Timeline: `FrostedTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`FrostedStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`FrostedLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`FrostedTimeline(…)`

- `required List<FrostedTimelineEntry> entries`: The events in chronological order.

## Its pieces

`FrostedTimelineEntry(…)`

- `required Widget title`: What happened.
- `Widget? meta`: A line under it.
- `Widget? time`: When, at the row's end.
- `FrostedHue? hue`: The dot's hue.
- `bool current = false`: Whether the record stands here now.

Used with it: [`FrostedButton`](button.md).

## Track a parcel

Read the packing event, then record delivery. A second dated entry appears. Reset the example to return to the first event.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedTimeline(
            entries: [
              const FrostedTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const FrostedTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
