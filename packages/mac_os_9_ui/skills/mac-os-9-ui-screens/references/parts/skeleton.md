# Skeleton: `MacOs9Skeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`MacOs9CircularProgressIndicator`](circular-progress.md) for a task people started.
- [`MacOs9StatusView`](empty-state.md) when there is nothing to load yet.
- [`MacOs9StatusView`](status-view.md) when loading failed.

## How it is made

`MacOs9Skeleton(…)`

- `double? width`: The width; null fills the width there is.
- `double height = 96`: The height; null is that of a line of text.
- `String? semanticLabel`: The name for a screen reader; null leaves it out.

`MacOs9Skeleton.text(…)`: A line of text, as high as the text around it. Without `height`.

Used with it: [`MacOs9Button`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
              MacOs9Skeleton(width: 176, height: 14),
              MacOs9Skeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        MacOs9Button(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
