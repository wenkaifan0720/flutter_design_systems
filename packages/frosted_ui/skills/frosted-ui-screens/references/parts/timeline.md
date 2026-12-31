# Timeline: `FrostedTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`FrostedStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`FrostedLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`FrostedTimeline(…)`

- `required List<FrostedTimelineEntry> entries`: The events.

## Its pieces

`FrostedTimelineEntry(…)`: An event of a `FrostedTimeline`.

- `required Widget title`: What happened.
- `Widget? meta`: The text below the title.
- `Widget? time`: The time, at the end.
- `FrostedHue? hue`: The colour of the dot; null uses the default.
- `Widget? mark`: A mark instead of the dot, 20 wide, such as a `FrostedWorkMark`.
- `bool current = false`: Whether it is the current event.

Used with it: [`FrostedButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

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
