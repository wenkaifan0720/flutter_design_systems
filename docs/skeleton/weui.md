# Skeleton in WeUI

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/weui.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/weui.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/weui.md) when loading failed.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Load file details

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
              WeSkeleton(width: 176, height: 14),
              WeSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        WeButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `width`: How wide it is; null fills the room, and is 160 in a `Row`, which gives none.
- `height`: How high it is.
- `semanticLabel`: What a screen reader says for it; null, nothing.

API: [WeSkeleton](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
