# Timeline in Cyberpunk

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cyberdeck.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cyberdeck.md) for a value that changes over time.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Track a parcel

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckTimeline(
            items: [
              CyberdeckTimelineItem(
                title: Text('Packed'),
                time: Text('10 am'),
                active: !delivered,
              ),
              if (delivered)
                const CyberdeckTimelineItem(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  active: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `items`: The events, from the top.
- `style`: Its style, over `CyberdeckThemeData.timelineStyle`: `sideColor` or `side` is the line, `backgroundColor` the mark of an active event, `foregroundColor` the others, and `textStyle` is for the titles.

API: [CyberdeckTimeline](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its entries do.
- **Screen readers.** The entries are read in order, each with its time.
- **Direction and type.** The line stands at the reading start. The entries keep their order from top to bottom.
