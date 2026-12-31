# Circular progress in Neumorphism

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/neumorphism.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/neumorphism.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md) for a reading that isn’t a task.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Sync a folder

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        const NeumorphicCircularProgressIndicator(
          semanticLabel: 'Syncing folder',
        ),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      NeumorphicButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader; null says "Loading" in the user's language.
- `size`: The width and height.
- `value`: How far it is, from 0 to 1; null if it isn't known.
- `color`: The colour; null uses the style's `backgroundColor`, or else the accent colour.

API: [NeumorphicCircularProgressIndicator](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicCircularProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
