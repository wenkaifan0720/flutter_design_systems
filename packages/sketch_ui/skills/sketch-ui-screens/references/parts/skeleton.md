# Skeleton: `SketchSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`SketchSpinner`](circular-progress.md) for a task people started.
- [`SketchStatusView`](empty-state.md) when there is nothing to load yet.
- [`SketchStatusView`](status-view.md) when loading failed.

## How it is made

`SketchSkeleton(…)`

- `double? width`: The width; null uses the style's, or else fills the width, or is 160 in a `Row`, which sets no limit.
- `double? height`: The height; null uses the style's, or else 16.
- `bool round = false`: Whether it is a circle, such as for an avatar.
- `String? semanticLabel`: What is loading, for a screen reader.

Used with it: [`SketchButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
              const SketchSkeleton(width: 176, height: 16),
              const SketchSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        SketchButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
