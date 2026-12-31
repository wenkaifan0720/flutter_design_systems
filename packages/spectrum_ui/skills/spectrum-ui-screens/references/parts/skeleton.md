# Skeleton: `SpectrumSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`SpectrumProgressCircle`](circular-progress.md) for a task people started.
- [`SpectrumIllustratedMessage`](empty-state.md) when there is nothing to load yet.
- [`SpectrumIllustratedMessage`](status-view.md) when loading failed.

## How it is made

`SpectrumSkeleton(…)`

- `double? width`: The width; all the available space when null.
- `double height = 96`: The height.
- `String? semanticLabel`: The name for a screen reader, such as "Loading"; null says nothing.

`SpectrumSkeleton.text(…)`: A line of text. Also takes `TextStyle? textStyle`. Without `height`.

`SpectrumSkeleton.circle(…)`: A circle, for an avatar. Also takes `double size = 24`. Without `width`, `height`.

Used with it: [`SpectrumButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
              SpectrumSkeleton(width: 176, height: 14),
              SpectrumSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        SpectrumButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
