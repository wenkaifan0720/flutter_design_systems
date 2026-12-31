# Circular progress in Retro Desktop

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/retro_desktop.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/retro_desktop.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/retro_desktop.md) for a reading that isn’t a task.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Sync a folder

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (running)
          const RetroDesktopCircularProgressIndicator(
            semanticLabel: 'Syncing folder',
          ),
        Text(running ? 'Syncing folder' : 'Folder ready'),
        RetroDesktopButton(
          Text(running ? 'Finish sync' : 'Start sync'),
          onPressed: () => setState(() => running = !running),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader.
- `size`: Its width and height.
- `value`: How far it is, from 0 to 1; null if it isn't known.

API: [RetroDesktopCircularProgressIndicator](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCircularProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
