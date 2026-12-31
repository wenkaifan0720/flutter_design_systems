# Circular progress: `SketchSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`SketchProgressBar`](linear-progress.md) when it is known how much is left.
- [`SketchSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`SketchGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`SketchSpinner(…)`

- `double? value`: How much is done, from 0 to 1; null if that isn't known.
- `double? size`: The width and height; null uses the style's, or else 28.
- `Color? color`: The colour; null uses the style's `foregroundColor`, or else the accent colour.
- `String? semanticLabel`: The name for a screen reader; null says "Loading" in the user's language.

Used with it: [`SketchButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      if (running) const SketchSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      SketchButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
