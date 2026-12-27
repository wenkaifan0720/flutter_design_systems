# Circular progress in Material 3 Expressive

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material_expressive.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material_expressive.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material_expressive.md) for a reading that isn’t a task.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Sync a folder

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the operation while it is running.
- `wavy`: Selects a wavy animated track.
- `value`: Sets determinate progress when a fraction is known.
- `color`: Overrides the spinner's colour.

API: [ExpressiveCircularProgressIndicator](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveCircularProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
