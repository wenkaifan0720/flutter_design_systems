# Circular progress: `MinimalCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`MinimalLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`MinimalSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`MinimalGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`MinimalCircularProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `String? semanticLabel`: The name for a screen reader; `MinimalLocalizations.loading` when null.
- `double? size`: Its width and height; null uses the style's size, or 16.
- `double strokeWidth = 2`: How thick the ring is.
- `MinimalTone tone = MinimalTone.primary`: Its colour.

Has to be true: `size == null || size > 0`; `strokeWidth > 0`.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        const MinimalCircularProgressIndicator(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      MinimalButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
