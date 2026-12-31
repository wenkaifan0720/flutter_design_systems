# Circular progress: `CarbonSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`CarbonProgressBar`](linear-progress.md) when it is known how much is left.
- [`CarbonSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`CarbonGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`CarbonSpinner(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `double? size`: Its width and height; null uses the style's size, or 88.
- `Color? color`: Its colour; null uses the style's `foregroundColor`, or the accent colour.
- `String? semanticLabel`: The name for a screen reader; "Loading" when null.

Used with it: [`CarbonButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      if (running) const CarbonSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      CarbonButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
