# Skeleton in Civic

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/civic.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/civic.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/civic.md) when loading failed.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Load file details

```dart
import 'package:civic_ui/civic_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      if (loading)
        const CivicSkeleton(
          semanticLabel: 'Loading file details',
          child: CivicSkeletonText(lines: 2),
        )
      else
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Planning notes'), Text('Owner: Mara Chen')],
        ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `child`: The shapes standing in for what is loading (CivicSkeletonBlock, CivicSkeletonText).
- `semanticLabel`: Says what is loading, to a screen reader.

API: [CivicSkeleton](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
