# Linear progress in Claymorphism

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/clay.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/clay.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/clay.md) for an amount that isn’t a task.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Track four uploads

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayProgressBar(value: completed / 4, semanticLabel: 'Uploading files'),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        ClayButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How full it is, 0 to 1.
- `semanticLabel`: What a screen reader calls it.
- `height`: Its thickness.

API: [ClayProgressBar](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
