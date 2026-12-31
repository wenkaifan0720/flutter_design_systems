# Timeline: `HyperTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`HyperStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`HyperLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`HyperTimeline(…)`

- `required List<HyperTimelineEntry> entries`: The events, from the top.

## Its pieces

`HyperTimelineEntry(…)`: An event of a `HyperTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: When it happened.
- `Widget? details`: More text below the title.
- `HyperTimelineStatus status = HyperTimelineStatus.done`: Its state.
- `Widget? mark`: A mark in place of that of the `status`, such as a `HyperWorkMark`.
- `String? semanticStatus`: The state for a screen reader.

Used with it: [`HyperButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperTimeline(
            entries: [
              const HyperTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const HyperTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
