# Skeleton: `StreamlineSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`StreamlineSpinner`](circular-progress.md) for a task people started.
- [`StreamlineStatusView`](empty-state.md) when there is nothing to load yet.
- [`StreamlineStatusView`](status-view.md) when loading failed.

## How it is made

`StreamlineSkeleton(…)`

- `double? width`: The width; null fills the space it is given, or is 160 in a `Row`, which gives none.
- `double height = 12`: The height.
- `String? semanticLabel`: What is loading, for a screen reader; null says "Loading" in the user's language.

`StreamlineSkeleton.circle(…)`: A circle, `height` across, in place of a picture. Without `width`.

Used with it: [`StreamlineButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
              StreamlineSkeleton(width: 176, height: 14),
              StreamlineSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        StreamlineButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
