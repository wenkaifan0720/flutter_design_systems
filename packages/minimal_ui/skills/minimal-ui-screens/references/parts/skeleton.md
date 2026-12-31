# Skeleton: `MinimalSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`MinimalCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`MinimalEmptyState`](empty-state.md) when there is nothing to load yet.
- [`MinimalStatusView`](status-view.md) when loading failed.

## How it is made

`MinimalSkeleton(…)`

- `double? width`: Its width; null uses the style's size, or the whole width.
- `double? height`: Its height; null uses the style's size, or 12.
- `OutlinedBorder? shape`: Its shape; null uses the style's, or small corners.

`MinimalSkeleton.text(…)`: Lines of text, the last one shorter. Also takes `int lines = 3`. Without `width`, `height`, `shape`.

`MinimalSkeleton.circle(…)`: A circle as wide as `size`, for an avatar. Also takes `double size = 32`. Without `width`, `height`, `shape`.

Used with it: [`MinimalButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          const MinimalSkeleton.text(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        MinimalButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
