# Circular progress: `StreamlineSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`StreamlineProgressBar`](linear-progress.md) when it is known how much is left.
- [`StreamlineSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`StreamlineGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`StreamlineSpinner(…)`

- `double size = 30`: Its width and height.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`StreamlineButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      if (running) const StreamlineSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      StreamlineButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
