# Circular progress: `GlassSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`GlassProgressBar`](linear-progress.md) when it is known how much is left.
- [`GlassRedacted`](skeleton.md) for a whole part of the page that is loading.
- [`GlassGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`GlassSpinner(…)`

- `GlassSpinnerSize size = GlassSpinnerSize.regular`: How big it is.
- `Widget? label`: What is coming, under it.
- `String? semanticLabel`: What a screen reader says for it; "In progress", in the app's language, without it or a `label`.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassSpinnerSize`: `small`, `regular`, `large`

Used with it: [`GlassButton`](icon-button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      if (running) const GlassSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      GlassButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
