# Skeleton: `FrostedSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`FrostedCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`FrostedEmptyState`](empty-state.md) when there is nothing to load yet.
- [`FrostedStatusView`](status-view.md) when loading failed.

## How it is made

`FrostedSkeleton(…)`

- `double? width`: The block's width; null takes the space it is given.
- `double height = 16`: The block's height.
- `OutlinedBorder? shape`: The block's outline; null is the theme's small corner (a line of text a capsule).

`FrostedSkeleton.text(…)`: `lines` lines of text, 8 apart, the last at 60%. Also takes `int lines = 3`. Without `width`, `height`, `shape`.

`FrostedSkeleton.circle(…)`: An avatar's round, `size` across. Also takes `double size = 40`. Without `width`, `height`, `shape`.

Used with it: [`FrostedButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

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
