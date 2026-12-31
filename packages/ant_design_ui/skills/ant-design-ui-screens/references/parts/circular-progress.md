# Circular progress: `AntSpin`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`AntProgress`](linear-progress.md) when it is known how much is left.
- [`AntSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`AntGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`AntSpin(…)`

- `AntSize size = AntSize.middle`: The size: 14, 20 or 32; on a phone 20, 32 or 48.
- `bool spinning = true`: Whether it is shown.
- `Widget? description`: A text below it.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.
- `Widget? child`: What is loading.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      if (running) const AntSpin(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      AntButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
