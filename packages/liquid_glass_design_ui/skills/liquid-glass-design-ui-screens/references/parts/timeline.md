# Timeline: `GlassTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`GlassStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`GlassLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`GlassTimeline(…)`

- `required List<GlassTimelineEntry> entries`: The moments, the first at the top.
- `int? index`: Which of `entries` is now: those before it have passed, those after it are to come.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTimelineEntry(…)`: One moment of a `GlassTimeline`: what happened, and when.

- `required Widget title`: What happened, in the page's ink; semibold while it is now.
- `Widget? time`: When, above the `title` in the second ink and figures of one width.
- `Widget? subtitle`: More about it, under the `title` in the second ink.
- `VoidCallback? onTap`: Called when the moment is tapped; it is a button when it is set, its words fainter while it is held.

Used with it: [`GlassButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassTimeline(
            index: delivered ? 1 : 0,
            entries: const [
              GlassTimelineEntry(title: Text('Packed'), time: Text('10 am')),
              GlassTimelineEntry(title: Text('Delivered'), time: Text('2 pm')),
            ],
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
