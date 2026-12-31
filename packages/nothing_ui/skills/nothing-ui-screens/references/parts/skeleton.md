# Skeleton: `NothingSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`NothingSpinner`](circular-progress.md) for a task people started.
- [`NothingStatusView`](empty-state.md) when there is nothing to load yet.
- [`NothingStatusView`](status-view.md) when loading failed.

## How it is made

`NothingSkeleton(…)`

- `double? width`: The width; null fills the width there is, or takes 160 in a `Row`.
- `double height = 96`: The height.
- `String? semanticLabel`: The name for a screen reader; null leaves it out.

`NothingSkeleton.text(…)`: A line of text, as high as the text would be. Without `height`.

`NothingSkeleton.circle(…)`: A circle, for an avatar or a round button. Also takes `double size = 36`. Without `width`, `height`.

Used with it: [`NothingButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
              NothingSkeleton(width: 176, height: 14),
              NothingSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        NothingButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
