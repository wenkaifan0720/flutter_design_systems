# Skeleton in Hologram

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hologram.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/hologram.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hologram.md) when loading failed.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Load file details

`HologramSkeleton.text` stands for a line of words and `HologramSkeleton.circle` for an avatar.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (loading) ...[
          const Text('Loading file details'),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              HologramSkeleton(width: 176, height: 16),
              HologramSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        HologramButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `width`: The width; null makes it as wide as possible, or 160 in a `Row`.
- `height`: The height; null is that of a line of text.
- `radius`: The corner radius; null uses `HologramThemeData.controlRadius`.
- `semanticLabel`: What a screen reader says for it; null says nothing.
- `style`: Its style, over `HologramThemeData.skeletonStyle`.

API: [HologramSkeleton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** The grey shapes say nothing. Say in words that something is loading.
- **Direction and type.** Give the shapes the size of what is coming, so that nothing moves when it is there.
