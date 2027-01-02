# Timeline in Mac OS 9

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/mac_os_9.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/mac_os_9.md) for a value that changes over time.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Track a parcel

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Timeline(
            entries: [
              const MacOs9TimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const MacOs9TimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: What happened.

API: [MacOs9Timeline](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Timeline-class.html)

## Parameters of MacOs9TimelineEntry

- `title`: What happened.
- `time`: When.
- `details`: More about it.
- `status`: How far it is.
- `semanticStatus`: What a screen reader says for the `status`; null says it in the user's language.

API: [MacOs9TimelineEntry](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TimelineEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its entries do.
- **Screen readers.** The entries are read in order, each with its time.
- **Direction and type.** The line is at the reading start. The entries keep their order from top to bottom.
