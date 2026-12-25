# Skeleton in Cyberdeck

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cyberdeck.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/cyberdeck.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/cyberdeck.md) when loading failed.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Load file details

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const CyberdeckSkeleton(width: 176, height: 16),
              const CyberdeckSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        CyberdeckButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `width`: Block width; null fills available width.
- `height`: Block height in logical pixels.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckSkeleton](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
