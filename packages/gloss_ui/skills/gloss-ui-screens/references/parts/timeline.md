# Timeline: `GlossTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`GlossStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`GlossLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`GlossTimeline(…)`

- `required List<GlossTimelineEntry> entries`: The events, in order.

## Its pieces

`GlossTimelineEntry(…)`: One event of a `GlossTimeline`.

- `required Widget title`: What happened or will.
- `Widget? time`: When it happened, as text.
- `Widget? body`: More about it.
- `bool done = false`: Whether it has happened.
- `Widget? mark`: A mark of your own in place of the dot, 20 px at normal text size, such as a `GlossWorkMark`.

Used with it: [`GlossButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossTimeline(
            entries: [
              const GlossTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const GlossTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
