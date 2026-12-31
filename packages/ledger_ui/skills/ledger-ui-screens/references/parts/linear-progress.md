# Linear progress: `LedgerProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`LedgerProgressRing`](circular-progress.md) for a wait of unknown length.
- [`LedgerStepProgress`](step-progress.md) for steps people take themselves.
- [`LedgerGauge`](meter.md) for an amount that isn’t a task.

## How it is made

`LedgerProgressBar(…)`

- `required Widget label`: What is going on; it is read by a screen reader and isn't shown.
- `double? value`: How far it is, from 0 to 1; null when that isn't known.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`LedgerButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerProgressBar(value: completed / 4, label: Text('Uploading files')),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        LedgerButton(
          Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```
