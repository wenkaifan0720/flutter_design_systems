# Circular progress in Hologram

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hologram.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hologram.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md) for a reading that isn’t a task.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Sync a folder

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

void main() => runApp(
  const HologramApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `value`: The amount done, 0 to 1; null while it is not known.
- `size`: Its size; 20, grown with the text, when null.
- `tone`: A status its light speaks in.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `HologramThemeData.spinnerStyle`.

API: [HologramSpinner](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
