# Circular progress: `HologramSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`HologramProgress`](linear-progress.md) when it is known how much is left.
- [`HologramSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`HologramGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`HologramSpinner(…)`

- `double? value`: How much is done, 0 to 1; null while it isn't known.
- `double? size`: The width; null uses 20, or more with a larger text size of the user.
- `HologramTone? tone`: The status whose colour it has.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      if (running) const HologramSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      HologramButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
