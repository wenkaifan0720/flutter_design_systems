# Circular progress: `StudioSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`StudioProgressBar`](linear-progress.md) when it is known how much is left.
- [`StudioSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`StudioGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`StudioSpinner(…)`

- `double size = 32`: The diameter.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`StudioButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      if (running) const StudioSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      StudioButton(
        Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
