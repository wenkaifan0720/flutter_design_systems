# Timeline: `NothingTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`NothingStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`NothingLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`NothingTimeline(…)`

- `required List<NothingTimelineEntry> entries`: The events, from the top.

## Its pieces

`NothingTimelineEntry(…)`: An event of a `NothingTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: When it happened.
- `Widget? details`: More text below the title.
- `NothingTimelineStatus status = NothingTimelineStatus.done`: Its state.
- `Widget? mark`: A mark in place of that of the `status`, such as a `NothingWorkMark`.
- `String? semanticStatus`: The state for a screen reader.

Used with it: [`NothingButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingTimeline(
            entries: [
              const NothingTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const NothingTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
