# Timeline in Liquid Glass

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/liquid_glass.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md) for a value that changes over time.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Track a parcel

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

void main() => runApp(
  const GlassApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The moments, the first at the top.
- `index`: Which of `entries` is now: those before it have passed, those after it are to come.
- `GlassTimelineEntry`: One moment of a `GlassTimeline`: what happened, and when.

API: [GlassTimeline](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its entries do.
- **Screen readers.** The entries are read in order, each with its time.
- **Direction and type.** The line stands at the reading start. The entries keep their order from top to bottom.
