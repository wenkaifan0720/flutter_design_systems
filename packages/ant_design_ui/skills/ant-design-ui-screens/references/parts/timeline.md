# Timeline: `AntTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`AntSteps`](step-progress.md) for the steps of a task still to be done.
- [`AntLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`AntTimeline(…)`

- `required List<AntTimelineItem> items`: The events, from top to bottom.

## Its pieces

`AntTimelineItem(…)`: An item of an `AntTimeline`.

- `required Widget child`: The content.
- `Widget? label`: What is on the other side of the line, such as the time.
- `AntStatus status = AntStatus.processing`: The status, which sets the colour of its mark.
- `Widget? icon`: The icon, instead of the mark.
- `bool loading = false`: Whether it is still running.
- `String? semanticLabel`: The name of the mark for a screen reader.

Used with it: [`AntButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        children: [
          AntTimeline(
            items: [
              const AntTimelineItem(
                label: Text('10 am'),
                child: Text('Packed'),
              ),
              if (delivered)
                const AntTimelineItem(
                  label: Text('2 pm'),
                  child: Text('Delivered'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
