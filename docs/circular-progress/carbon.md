# Circular progress in IBM Carbon

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/carbon.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/carbon.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/carbon.md) for a reading that isn’t a task.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Sync a folder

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `value`: The share done, 0 to 1; null while it is not known.
- `size`: Its side; null: the style's size, else 28.
- `color`: Its colour; null: `RawStyle.foregroundColor`, else the theme's accent.
- `semanticLabel`: What a screen reader hears; null: the app's "Loading".
- `style`: Overrides, over `CarbonThemeData.spinnerStyle`: its colour (`RawStyle.foregroundColor`), its track (`RawStyle.side`, else `RawStyle.sideColor`; the side's width is the stroke's) and its side (its size). `backgroundColor`, `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't apply: a spinner is a ring, not a box.

API: [CarbonSpinner](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
