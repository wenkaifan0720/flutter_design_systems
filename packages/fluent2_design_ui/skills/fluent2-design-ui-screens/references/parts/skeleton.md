# Skeleton: `Fluent2Skeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`Fluent2Spinner`](circular-progress.md) for a task people started.
- [`Fluent2EmptyState`](empty-state.md) when there is nothing to load yet.
- [`Fluent2StatusView`](status-view.md) when loading failed.

## How it is made

`Fluent2Skeleton(…)`

- `required Widget child`: The shapes.
- `Fluent2SkeletonAppearance appearance = Fluent2SkeletonAppearance.opaque`: The colour.
- `Fluent2SkeletonAnimation animation = Fluent2SkeletonAnimation.wave`: How it moves.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

## Its pieces

`Fluent2SkeletonAnimation`: `wave`, `pulse`

`Fluent2SkeletonAppearance`: `opaque`, `translucent`

`Fluent2SkeletonItem(…)`: A shape in a `Fluent2Skeleton`.

- `Fluent2SkeletonShape shape = Fluent2SkeletonShape.rectangle`: The shape.
- `double size = 16`: The height of a rectangle, or the width and height of a circle or square.
- `double? width`: The width of a rectangle; when null it fills the parent, or is 160 in a `Row`.

Has to be true: `size > 0`; `width == null || width >= 0`.

Used with it: [`Fluent2Button`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          const Fluent2Skeleton(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Fluent2SkeletonItem(width: 176),
                Fluent2SkeletonItem(width: 120),
              ],
            ),
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        Fluent2Button(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
