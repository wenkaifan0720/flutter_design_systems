# Circular progress: `RetroDesktopCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`RetroDesktopLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`RetroDesktopSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`RetroDesktopGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`RetroDesktopCircularProgressIndicator(…)`

- `double? value`: How far it is, from 0 to 1; null if it isn't known.
- `String? semanticLabel`: The name for a screen reader.
- `double size = 32`: Its width and height.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (running)
          const RetroDesktopCircularProgressIndicator(
            semanticLabel: 'Syncing folder',
          ),
        Text(running ? 'Syncing folder' : 'Folder ready'),
        RetroDesktopButton(
          Text(running ? 'Finish sync' : 'Start sync'),
          onPressed: () => setState(() => running = !running),
        ),
      ],
    ),
  );
}
```
