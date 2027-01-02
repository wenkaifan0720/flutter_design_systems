# Circular progress: `Win95CircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`Win95ProgressBar`](linear-progress.md) when it is known how much is left.
- [`Win95Skeleton`](skeleton.md) for a whole part of the page that is loading.
- [`Win95Gauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`Win95CircularProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1, or null if nobody knows.
- `int size = 16`: Its width and height.
- `String? semanticLabel`: What a screen reader calls the work.

Has to be true: `value == null || value >= 0 && value <= 1`; `size >= 8`.

Used with it: [`Win95Button`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      if (running)
        const Win95CircularProgressIndicator(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      Win95Button(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
