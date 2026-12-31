# Circular progress: `LedgerProgressRing`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`LedgerProgressBar`](linear-progress.md) when it is known how much is left.
- [`LedgerSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`LedgerGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`LedgerProgressRing(…)`

- `required Widget label`: What is going on; it is read by a screen reader and isn't shown.
- `double? value`: How far it is, from 0 to 1; null when that isn't known.
- `double size = 40`: Its size.
- `bool showValue = false`: Whether the percentage is inside.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`LedgerButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (running) const LedgerProgressRing(label: Text('Syncing folder')),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      LedgerButton(
        Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
