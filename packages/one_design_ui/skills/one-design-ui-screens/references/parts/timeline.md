# Timeline: `OneTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`OneStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`OneLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`OneTimeline(…)`

- `required List<OneTimelineEntry> entries`: The events, from the top.

## Its pieces

`OneTimelineEntry(…)`: An event of a `OneTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: When it happened.
- `Widget? details`: More text below the title.
- `OneTimelineStatus status = OneTimelineStatus.done`: Its state.
- `Widget? mark`: A mark in place of that of the `status`, such as a `OneWorkMark`.
- `String? semanticStatus`: The state for a screen reader.

Used with it: [`OneButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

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
```
