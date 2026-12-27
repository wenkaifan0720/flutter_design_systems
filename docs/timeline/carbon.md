# Timeline in IBM Carbon

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md) for a value that changes over time.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Track a parcel

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonTimeline(
            entries: [
              const CarbonTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const CarbonTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: Its entries.
- `style`: Overrides, over `CarbonThemeData.timelineStyle`: the filled dots (`RawStyle.backgroundColor`), the line and the rings of what is to come (`RawStyle.side`, else `RawStyle.sideColor`; the side's width is the stroke's), each title's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the padding round it and its size.

API: [CarbonTimeline](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
