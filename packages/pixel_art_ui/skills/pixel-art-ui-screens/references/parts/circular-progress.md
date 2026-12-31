# Circular progress: `PixelSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`PixelProgressBar`](linear-progress.md) when it is known how much is left.
- [`PixelSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`PixelGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`PixelSpinner(…)`

- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    spacing: PixelGrid.of(context).art(6),
    children: [
      if (running) const PixelSpinner(semanticLabel: 'Syncing folder'),
      PixelText(running ? 'Syncing folder' : 'Folder ready'),
      PixelButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
