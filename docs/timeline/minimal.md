# Timeline in Minimal

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/minimal.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/minimal.md) for a value that changes over time.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Track a parcel

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTimeline(
            entries: [
              MinimalActivity(
                at: DateTime(2026, 5, 7, 10),
                text: 'Packed',
                stamp: '10 am',
              ),
              if (delivered)
                MinimalActivity(
                  at: DateTime(2026, 5, 7, 14),
                  text: 'Delivered',
                  stamp: '2 pm',
                ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The entries, in the order they print.
- `emptyLabel`: What an empty log says, in the faint colour.

API: [MinimalTimeline](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
