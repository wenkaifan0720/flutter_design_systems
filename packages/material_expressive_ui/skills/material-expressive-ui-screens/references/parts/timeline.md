# Timeline: `ExpressiveTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ExpressiveStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ExpressiveLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ExpressiveTimeline(…)`

- `required List<ExpressiveTimelineEntry> entries`: The events, in order.
- `int? currentStep`: The index of the event where things are now, whose mark stands out.

Has to be true: `currentStep == null || currentStep >= 0`.

## Its pieces

`ExpressiveTimelineEntry(…)`: One event of an `ExpressiveTimeline`.

- `required Widget title`: The title.
- `Widget? time`: The time or the date.
- `Widget? description`: More about it, below the title.
- `Widget? icon`: The icon of its mark; a dot when null.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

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
```
