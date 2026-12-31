# Timeline: `ApplianceTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ApplianceStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ApplianceLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ApplianceTimeline(…)`

- `required List<ApplianceTimelineEntry> entries`: The entries, in order.

## Its pieces

`ApplianceTimelineEntry(…)`: An entry of an `ApplianceTimeline`.

- `required Widget title`: The title: a `Text` or any widget.
- `Widget? detail`: A line under the title.
- `Widget? time`: When it happened, as "Mon 16 Nov, 09:40", after the title.
- `ApplianceTimelineState state = ApplianceTimelineState.done`: Whether it is done, current or still to come.
- `Widget? mark`: A small widget in place of the light, 20 wide, as an `ApplianceWorkMark`.

Used with it: [`ApplianceButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceTimeline(
            entries: [
              const ApplianceTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const ApplianceTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
