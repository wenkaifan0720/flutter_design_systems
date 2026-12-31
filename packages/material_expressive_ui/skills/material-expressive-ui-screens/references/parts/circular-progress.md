# Circular progress: `ExpressiveCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`ExpressiveLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`ExpressiveSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`ExpressiveGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`ExpressiveCircularProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `bool wavy = false`: Whether it is a wave.
- `Color? color`: The colour; the theme's when null.
- `Color? trackColor`: The colour of what isn't done yet; the theme's when null.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`ExpressiveFilledButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        const ExpressiveCircularProgressIndicator(
          semanticLabel: 'Syncing folder',
        ),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ExpressiveFilledButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
