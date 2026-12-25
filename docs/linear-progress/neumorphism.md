# Linear progress in Neumorphism

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/neumorphism.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/neumorphism.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/neumorphism.md) for an amount that isn’t a task.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Track four uploads

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicLinearProgressIndicator(
          value: completed / 4,
          label: Text('Uploading files'),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        NeumorphicButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: Completed files divided by the total.
- `label`: Names the task the bar measures.
- `quiet`: Selects a quieter progress treatment.

API: [NeumorphicLinearProgressIndicator](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicLinearProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
