# Timeline: `AuroraTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`AuroraStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`AuroraLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`AuroraTimeline(…)`

- `required List<AuroraTimelineEntry> entries`: The events, from the top.

## Its pieces

`AuroraTimelineEntry(…)`: An event of an `AuroraTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: When it happened.
- `Widget? details`: More text below the title.
- `AuroraTimelineStatus status = AuroraTimelineStatus.done`: Its state.
- `Widget? mark`: A mark in place of that of the `status`, such as an `AuroraWorkMark`.
- `String? semanticStatus`: The state for a screen reader.

Used with it: [`AuroraButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraTimeline(
            entries: [
              const AuroraTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const AuroraTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
