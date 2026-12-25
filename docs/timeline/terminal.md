# Timeline in Terminal

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/terminal.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/terminal.md) for a value that changes over time.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Track a parcel

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermTimeline(
            entries: [
              const TermTimelineEntry(title: Text('Packed'), time: '10 am'),
              if (delivered)
                const TermTimelineEntry(
                  title: Text('Delivered'),
                  time: '2 pm',
                  tone: TermTone.success,
                ),
            ],
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The events in chronological order.
- `style`: Overrides the component’s themed appearance.

API: [TermTimeline](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
