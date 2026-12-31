# Timeline: `NeumorphicTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`NeumorphicStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`NeumorphicLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`NeumorphicTimeline(…)`

- `required List<NeumorphicTimelineStop> stops`: The events, in order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NeumorphicTimelineStop(…)`: An event in a `NeumorphicTimeline`.

- `required Widget title`: The title.
- `Widget? time`: The time, usually a `Text`.
- `Widget? body`: A text below the title.
- `NeumorphicStepStatus state = NeumorphicStepStatus.past`: Whether it is over, going on or still to come.
- `Widget? mark`: A small mark in place of the dot, such as a `NeumorphicWorkMark`.

Used with it: [`NeumorphicButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicTimeline(
            stops: [
              const NeumorphicTimelineStop(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const NeumorphicTimelineStop(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
