# Linear progress: `NeumorphicLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`NeumorphicCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`NeumorphicStepProgress`](step-progress.md) for steps people take themselves.
- [`NeumorphicMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`NeumorphicLinearProgressIndicator(…)`

- `double? value`: How far it is, from 0 to 1; null moves without an end.
- `required Widget label`: The label.
- `Widget? note`: A second text with the label; null shows the percentage.
- `bool quiet = false`: Whether only the bar is shown; a screen reader still reads the `label`.

Has to be true: `(value ?? 0) >= 0 && (value ?? 0) <= 1`.

Used with it: [`NeumorphicButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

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
```
