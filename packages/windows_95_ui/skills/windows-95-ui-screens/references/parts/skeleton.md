# Skeleton: `Win95Skeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`Win95CircularProgressIndicator`](circular-progress.md) for a task people started.
- [`Win95StatusView`](empty-state.md) when there is nothing to load yet.
- [`Win95StatusView`](status-view.md) when loading failed.

## How it is made

`Win95Skeleton(…)`

- `double? width`: The width; null fills the width there is.
- `double height = 96`: The height; null is that of a line of text.
- `String? semanticLabel`: The name for a screen reader; null leaves it out.

`Win95Skeleton.text(…)`: A line of text, in the line that the text will have. Without `height`.

Used with it: [`Win95Button`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
              Win95Skeleton(width: 176, height: 14),
              Win95Skeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        Win95Button(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
