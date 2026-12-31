# Linear progress: `CivicProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`CivicSpinner`](circular-progress.md) for a wait of unknown length.
- [`CivicStepIndicator`](step-progress.md) for steps people take themselves.
- [`CivicMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`CivicProgressBar(…)`

- `required Widget label`: The label, such as "Uploading proof of address".
- `double? value`: How far it is, from 0 to 1; null when that isn't known.
- `String? valueLabel`: The text under the bar; when null, a percentage, or nothing when `value` is null.

Used with it: [`CivicButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:civic_ui/civic_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        CivicProgressBar(
          label: Text('Uploading files'),
          value: completed / 4,
          valueLabel: 'Uploaded $completed of 4 files',
        ),
        Align(
          child: CivicButton.secondary(
            expand: false,
            onPressed: () =>
                setState(() => completed = completed == 4 ? 1 : completed + 1),
            child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          ),
        ),
      ],
    ),
  );
}
```
