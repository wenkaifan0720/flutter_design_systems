# Skeleton: `CarbonSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`CarbonSpinner`](circular-progress.md) for a task people started.
- [`CarbonStatusView`](empty-state.md) when there is nothing to load yet.
- [`CarbonStatusView`](status-view.md) when loading failed.

## How it is made

`CarbonSkeleton(…)`

- `double? width`: Its width; null uses the style's, or fills the width.
- `double? height`: Its height; null uses the style's, or 16.
- `bool round = false`: Whether it is a circle, such as for an avatar; `height` is its size.
- `String? semanticLabel`: The name for a screen reader; null hides it from one.

Used with it: [`CarbonButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
              const CarbonSkeleton(width: 176, height: 16),
              const CarbonSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        CarbonButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
