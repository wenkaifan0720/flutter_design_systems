# Timeline: `PolariscopeTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`PolariscopeStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`PolariscopeLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`PolariscopeTimeline(…)`

- `required List<PolariscopeTimelineEntry> entries`: The entries, in order.

## Its pieces

`PolariscopeTimelineEntry(…)`: An entry of a `PolariscopeTimeline`.

- `required String title`: What happened.
- `String? subtitle`: A line under the title.
- `String? time`: The time or the date, as text.
- `PolariscopeTimelineStatus status = PolariscopeTimelineStatus.done`: Its state.
- `Widget? child`: Something below the text, such as a card.
- `Widget? mark`: A mark of your own in place of the circle, 20 across at the normal text size, such as a `PolariscopeWorkMark`.

Used with it: [`PolariscopeButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeTimeline(
            entries: [
              const PolariscopeTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const PolariscopeTimelineEntry(
                  title: 'Delivered',
                  time: '2 pm',
                ),
            ],
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
