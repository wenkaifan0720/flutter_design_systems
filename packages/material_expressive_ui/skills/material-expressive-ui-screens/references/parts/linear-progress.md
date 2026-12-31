# Linear progress: `ExpressiveLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`ExpressiveCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`ExpressiveStepProgress`](step-progress.md) for steps people take themselves.
- [`ExpressiveMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`ExpressiveLinearProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `bool wavy = false`: Whether it is a wave.
- `bool expand = false`: Whether it fills the width.
- `Color? color`: The colour; the theme's when null.
- `Color? trackColor`: The colour of what isn't done yet; the theme's when null.
- `String? semanticLabel`: The name for a screen reader, such as "Upload".

Used with it: [`ExpressiveFilledButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveLinearProgressIndicator(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        ExpressiveFilledButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```
