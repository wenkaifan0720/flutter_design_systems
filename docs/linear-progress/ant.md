# Linear progress in Ant Design

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/ant.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/ant.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/ant.md) for an amount that isn’t a task.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Track four uploads

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          child: AntProgress(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How far it has come, 0 to 1; null when nobody knows.
- `success`: The share of the whole that is done for good, 0 to 1: green, from the start.
- `status`: How it stands; `AntProgressStatus.success` once it is full when null.
- `showInfo`: Whether the share stands beside it, or in it; on a computer when null.
- `steps`: How many pieces a bar is cut in.
- `thickness`: How thick the line is; by its size when null.
- `size`: How large it is.
- `semanticLabel`: What a screen reader calls it; the localized "Loading" when null.

API: [AntProgress](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
