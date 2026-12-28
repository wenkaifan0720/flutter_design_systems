# Skeleton in Ant Design

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/ant.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/ant.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/ant.md) when loading failed.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Load file details

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
              AntSkeleton.block(width: 176, height: 16),
              AntSkeleton.block(width: 120, height: 16),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        AntButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `avatar`: Whether a disc stands before the lines.
- `title`: Whether a shorter line stands over them.
- `rows`: How many lines there are.
- `round`: Whether the ends are round.
- `active`: Whether the light goes over it.
- `semanticLabel`: What a screen reader says: "Loading". Say it on one of several.

API: [AntSkeleton](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSkeleton-class.html)

## Parameters of AntSkeleton.block

- `width`: How wide it is; its own width when null.
- `height`: How high a block is.

API: [AntSkeleton.block](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSkeleton/block.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
