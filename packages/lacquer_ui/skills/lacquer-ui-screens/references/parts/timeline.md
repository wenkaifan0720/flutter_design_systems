# Timeline: `LacquerTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`LacquerStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`LacquerLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`LacquerTimeline(…)`

- `required List<LacquerTimelineEntry> entries`: The events, the earliest first.

## Its pieces

`LacquerTimelineEntry(…)`: An event of a `LacquerTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: The time or the date.
- `Widget? body`: More about it.
- `bool done = true`: Whether it has happened, which fills its mark.
- `Widget? mark`: A mark of your own, 20 wide at the normal text size, such as a `LacquerWorkMark`.

Used with it: [`LacquerButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerTimeline(
            entries: [
              const LacquerTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const LacquerTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
