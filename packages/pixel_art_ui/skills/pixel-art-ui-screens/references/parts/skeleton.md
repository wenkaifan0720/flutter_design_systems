# Skeleton: `PixelSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`PixelSpinner`](circular-progress.md) for a task people started.
- [`PixelStatusView`](empty-state.md) when there is nothing to load yet.
- [`PixelStatusView`](status-view.md) when loading failed.

## How it is made

`PixelSkeleton(…)`

- `int? width`: The width in art pixels; null fills the space, or is 80 in a `Row`.
- `int height = 8`: The height in art pixels.
- `String? semanticLabel`: The name for a screen reader, such as "Loading tasks"; null for none.

`PixelSkeleton.text(…)`: A placeholder for a line of text. Without `height`.

`PixelSkeleton.circle(…)`: A placeholder for an avatar: a circle `size` art pixels wide. Also takes `int size = 20`. Without `width`, `height`.

Used with it: [`PixelButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
              PixelSkeleton(width: 88, height: 8),
              PixelSkeleton(width: 60, height: 6),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        PixelButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
