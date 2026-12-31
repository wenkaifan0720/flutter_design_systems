# Skeleton: `NeumorphicSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`NeumorphicCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`NeumorphicEmptyState`](empty-state.md) when there is nothing to load yet.
- [`NeumorphicStatusView`](status-view.md) when loading failed.

## How it is made

`NeumorphicSkeleton.lines(lines, …)`

- `int lines`: The number of lines.
- `String? semanticLabel`: The name for a screen reader; null says "Loading" in the user's language.

Has to be true: `lines > 0`.

`NeumorphicSkeleton.box(…)`: A placeholder for a picture, `aspect` times as wide as it is high. Also takes `double? aspect = 16 / 9`. Without `lines`. Has to be true: `aspect != null && aspect > 0`.

`NeumorphicSkeleton.row(…)`: A placeholder for a row of a list, with a picture and two lines of text. Without `lines`.

Used with it: [`NeumorphicButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          const NeumorphicSkeleton.lines(2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        NeumorphicButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
