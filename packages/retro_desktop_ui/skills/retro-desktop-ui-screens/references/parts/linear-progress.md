# Linear progress: `RetroDesktopLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`RetroDesktopCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`RetroDesktopStepProgress`](step-progress.md) for steps people take themselves.
- [`RetroDesktopMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`RetroDesktopLinearProgressIndicator(…)`

- `double? value`: How far it is, from 0 to 1; null moves without an end.
- `required Widget label`: The label beside it.
- `bool quiet = false`: Whether only the bar is shown; a screen reader still reads the `label`.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopLinearProgressIndicator(
            value: completed / 4,
            label: Text('Uploading files'),
          ),
          const SizedBox(height: 12),
          Text('Uploaded $completed of 4 files'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(completed == 4 ? 'Start over' : 'Complete next file'),
            onPressed: () =>
                setState(() => completed = completed == 4 ? 1 : completed + 1),
          ),
        ],
      ),
    ),
  );
}
```
