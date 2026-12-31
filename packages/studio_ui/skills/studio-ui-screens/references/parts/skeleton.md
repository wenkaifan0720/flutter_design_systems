# Skeleton: `StudioSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`StudioSpinner`](circular-progress.md) for a task people started.
- [`StudioStatusView`](empty-state.md) when there is nothing to load yet.
- [`StudioStatusView`](status-view.md) when loading failed.

## How it is made

`StudioSkeleton(…)`

- `double? width`: The width; null fills the available width, or is 160 in a `Row`, which sets no limit.
- `double height = 16`: The height.
- `double? radius`: The radius of its corners; null uses `StudioThemeData.radiusSmall`.

Used with it: [`StudioButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
              const StudioSkeleton(width: 176, height: 16),
              const StudioSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        StudioButton(
          Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
