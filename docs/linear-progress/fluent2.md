# Linear progress in Fluent 2

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/fluent2.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/fluent2.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/fluent2.md) for an amount that isn’t a task.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Track four uploads

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2ProgressBar(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: Completed files divided by the total.
- `semanticLabel`: Names the task the bar measures.
- `thickness`: Sets the track thickness.

API: [Fluent2ProgressBar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
