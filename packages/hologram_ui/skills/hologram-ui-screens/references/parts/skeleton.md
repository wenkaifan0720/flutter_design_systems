# Skeleton: `HologramSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`HologramSpinner`](circular-progress.md) for a task people started.
- [`HologramStatusView`](empty-state.md) when there is nothing to load yet.
- [`HologramStatusView`](status-view.md) when loading failed.

## How it is made

`HologramSkeleton(…)`

- `double? width`: The width; null makes it as wide as possible, or 160 in a `Row`.
- `double? height = 16`: The height; null is that of a line of text.
- `double? radius`: The corner radius; null uses `HologramThemeData.controlRadius`.
- `String? semanticLabel`: What a screen reader says for it; null says nothing.

`HologramSkeleton.text(…)`: A placeholder for a line of text. Without `height`, `radius`.

`HologramSkeleton.circle(…)`: A round placeholder, `size` wide, as for an avatar. Also takes `double size = 40`. Without `width`, `height`, `radius`.

Used with it: [`HologramButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
              HologramSkeleton(width: 176, height: 16),
              HologramSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        HologramButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
