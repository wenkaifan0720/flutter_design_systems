# Linear progress in IBM Carbon

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/carbon.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/carbon.md) for an amount that isn’t a task.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Track four uploads

```dart
import 'package:carbon_ui/carbon_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: CarbonProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How far, 0 to 1.
- `label`: Carbon's `label`, over the track.
- `helperText`: Carbon's `helperText`, under it.
- `small`: Carbon's `small` size: a 4-high track.
- `semanticLabel`: What it measures, for a screen reader; null: `label`.
- `color`: The fill's colour; the style's `RawStyle.foregroundColor`, else `interactive`, when null.
- `style`: Overrides, over `CarbonThemeData.progressStyle`: the track (`RawStyle.backgroundColor`), a frame (`RawStyle.side` colour, else `RawStyle.sideColor`), the fill's colour (`RawStyle.foregroundColor`), the track's height and width (`RawStyle.fixedSize`, `RawStyle.minimumSize`, `RawStyle.maximumSize`) and the motion the fill grows on (`RawStyle.motion`).

API: [CarbonProgressBar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
