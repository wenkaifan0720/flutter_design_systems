# Circular progress in Pixel

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/pixel_art.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/pixel_art.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/pixel_art.md) for a reading that isn’t a task.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Sync a folder

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    spacing: PixelGrid.of(context).art(6),
    children: [
      if (running) const PixelSpinner(semanticLabel: 'Syncing folder'),
      PixelText(running ? 'Syncing folder' : 'Folder ready'),
      PixelButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: What a screen reader hears; the localized "loading" when null.
- `style`: Overrides for the lit and unlit blocks, over the theme's `spinnerStyle`.

API: [PixelSpinner](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
