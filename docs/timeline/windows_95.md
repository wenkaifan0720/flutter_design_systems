# Timeline in Windows 95

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/windows_95.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md) for a value that changes over time.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Track a parcel

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Timeline(
            entries: [
              const Win95TimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const Win95TimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: What happened.

API: [Win95Timeline](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Timeline-class.html)

## Parameters of Win95TimelineEntry

- `title`: What happened.
- `time`: When.
- `details`: More about it.
- `status`: How far it is.
- `semanticStatus`: What a screen reader says for the `status`, if the text of the language doesn't fit.

API: [Win95TimelineEntry](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TimelineEntry-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its entries do.
- **Screen readers.** The entries are read in order, each with its time.
- **Direction and type.** The line is at the reading start. The entries keep their order from top to bottom.
