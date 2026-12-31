# Timeline: `StreamlineTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`StreamlineStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`StreamlineLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`StreamlineTimeline(…)`

- `required List<StreamlineTimelineEntry> entries`: The entries, in order.

## Its pieces

`StreamlineTimelineEntry(…)`: One entry of a `StreamlineTimeline`.

- `required String title`: What happens.
- `String? subtitle`: A line under the title.
- `String? time`: The time, as "09:40" or "Yesterday".
- `StreamlineTimelineStatus status = StreamlineTimelineStatus.done`: Its state.
- `Widget? child`: More content below it, as a card or a button.
- `Widget? mark`: A small widget in place of the light, as a `StreamlineWorkMark`.

Used with it: [`StreamlineButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineTimeline(
            entries: [
              const StreamlineTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const StreamlineTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
