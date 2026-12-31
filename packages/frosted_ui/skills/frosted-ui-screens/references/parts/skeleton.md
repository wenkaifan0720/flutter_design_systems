# Skeleton: `FrostedSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`FrostedCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`FrostedEmptyState`](empty-state.md) when there is nothing to load yet.
- [`FrostedStatusView`](status-view.md) when loading failed.

## How it is made

`FrostedSkeleton(…)`

- `double? width`: The width; null uses the whole width, or 160 in a `Row`.
- `double height = 16`: The height.
- `OutlinedBorder? shape`: The shape; null uses the small corners of the theme, and round ends for text.

`FrostedSkeleton.text(…)`: Several `lines` of text, of which the last is shorter. Also takes `int lines = 3`. Without `width`, `height`, `shape`. Has to be true: `lines > 0`.

`FrostedSkeleton.circle(…)`: A circle for an avatar. Also takes `double size = 40`. Without `width`, `height`, `shape`.

Used with it: [`FrostedButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          const FrostedSkeleton.text(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        FrostedButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
