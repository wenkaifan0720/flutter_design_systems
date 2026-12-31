# Circular progress in HyperOS

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hyper.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hyper.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hyper.md) for a reading that isn’t a task.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Sync a folder

A dot goes round in the ring. With Reduce Motion it stays in one place.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      if (running) const HyperSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      HyperButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `size`: Its width.
- `semanticLabel`: The name for a screen reader; null is "Loading" in the app's language.
- `style`: Its style, over `HyperThemeData.progressStyle`: the colour of the ring (`HyperStyle.foregroundColor`).

API: [HyperSpinner](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
