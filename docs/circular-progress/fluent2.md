# Circular progress in Fluent

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/fluent2.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/fluent2.md) for a reading that isn’t a task.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Sync a folder

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      if (running) const Fluent2Spinner(label: Text('Syncing folder')),
      if (!running) const Text('Folder ready'),
      Fluent2Button(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `label`: The text next to the ring; when null, a screen reader says "Loading" in the app's language.
- `size`: Fluent's `size`: how large it turns.
- `below`: Whether the label is below the ring; false puts it after the ring.
- `value`: How far it is, from 0 to 1; null lets it turn.

API: [Fluent2Spinner](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Spinner-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
