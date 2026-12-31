# Skeleton in Retro Desktop

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/retro_desktop.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/retro_desktop.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/retro_desktop.md) when loading failed.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Load file details

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          if (loading) ...[
            const Text('Loading file details'),
            const RetroDesktopSkeleton(lines: 2),
          ] else ...[
            const Text('Planning notes'),
            const Text('Owner: Mara Chen'),
          ],
          RetroDesktopButton(
            Text(loading ? 'Show details' : 'Reload'),
            onPressed: () => setState(() => loading = !loading),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `lines`: The number of bars.
- `semanticLabel`: The name for a screen reader; null says "Loading" in the app's language.

API: [RetroDesktopSkeleton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** The grey shapes say nothing. Say in words that something is loading.
- **Direction and type.** Give the shapes the size of what is coming, so that nothing moves when it is there.
