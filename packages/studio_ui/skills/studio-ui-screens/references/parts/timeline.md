# Timeline: `StudioTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`StudioStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`StudioLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`StudioTimeline(…)`

- `required List<StudioTimelineEntry> entries`: The entries, in order.

## Its pieces

`StudioTimelineEntry(…)`: One entry of a `StudioTimeline`.

- `required Widget title`: What happens.
- `Widget? time`: The time.
- `Widget? detail`: More about it, below the title.
- `bool done = false`: Whether it is done, with its light on.
- `Widget? mark`: A small widget in place of the light, as a `StudioWorkMark`.

Used with it: [`StudioButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioTimeline(
            entries: [
              const StudioTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const StudioTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
