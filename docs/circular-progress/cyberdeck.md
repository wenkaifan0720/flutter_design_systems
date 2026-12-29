# Circular progress in Cyberpunk

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cyberdeck.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cyberdeck.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cyberdeck.md) for a reading that isn’t a task.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Sync a folder

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      if (running) const CyberdeckSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      CyberdeckButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `size`: Outer square side in logical pixels.
- `color`: Segment colour; defaults to `CyberdeckColors.fill` in the dark theme or `CyberdeckColors.fillEdge` in the light theme.
- `semanticLabel`: Screen-reader label; defaults to localized loading text.
- `style`: Overrides, over `CyberdeckThemeData.progressStyle`.

API: [CyberdeckSpinner](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
