# Timeline: `ClayTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ClayStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ClayLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ClayTimeline(…)`

- `required List<ClayTimelineEntry> entries`: The entries, in order.

## Its pieces

`ClayTimelineEntry(…)`: One entry of a `ClayTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: The time, as text.
- `Widget? body`: A second text below the title.
- `bool done = true`: Whether it has happened.
- `Widget? mark`: A small widget in place of the dot, such as a `ClayWorkMark`, 20 wide at the normal text size.

Used with it: [`ClayButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayTimeline(
            entries: [
              const ClayTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const ClayTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
