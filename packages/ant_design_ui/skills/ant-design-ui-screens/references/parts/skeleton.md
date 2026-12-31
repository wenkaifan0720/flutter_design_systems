# Skeleton: `AntSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`AntSpin`](circular-progress.md) for a task people started.
- [`AntEmpty`](empty-state.md) when there is nothing to load yet.
- [`AntResult`](status-view.md) when loading failed.

## How it is made

`AntSkeleton(…)`

- `bool avatar = false`: Whether there is a circle before the lines.
- `bool title = true`: Whether there is a title above the lines.
- `int? rows`: The number of lines.
- `bool round = false`: Whether the corners are fully round.
- `bool active = true`: Whether a light moves over it.
- `String? semanticLabel`: The name for a screen reader, such as "Loading"; null says nothing.

`AntSkeleton.block(…)`: A block, such as for a picture or a card. Also takes `double? width`, `double height = 96`. Without `avatar`, `title`, `rows`, `round`.

`AntSkeleton.text(…)`: A line of text. Also takes `double? width`, `TextStyle? textStyle`. Without `avatar`, `title`, `rows`, `round`.

`AntSkeleton.avatar(…)`: The place of an avatar; a circle, or a square when `round` is false. Also takes `AntSize size = AntSize.middle`, `double? width`. Without `avatar`, `title`, `rows`.

`AntSkeleton.button(…)`: The place of a button. Also takes `AntSize size = AntSize.middle`, `double? width`. Without `avatar`, `title`, `rows`.

`AntSkeleton.input(…)`: The place of a field. Also takes `AntSize size = AntSize.middle`, `double? width`. Without `avatar`, `title`, `rows`, `round`.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
              AntSkeleton.block(width: 176, height: 16),
              AntSkeleton.block(width: 120, height: 16),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        AntButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
