# Skeleton: `CivicSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`CivicSpinner`](circular-progress.md) for a task people started.
- [`CivicEmptyState`](empty-state.md) when there is nothing to load yet.
- [`CivicEmptyState`](status-view.md) when loading failed.

## How it is made

`CivicSkeleton(…)`

- `required Widget child`: The shapes, in the layout of the content.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

## Its pieces

`CivicSkeletonText(…)`: Grey lines in a `CivicSkeleton`, for a text.

- `int lines = 3`: The number of lines.

Has to be true: `lines > 0`.

Used with it: [`CivicButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:civic_ui/civic_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      if (loading)
        const CivicSkeleton(
          semanticLabel: 'Loading file details',
          child: CivicSkeletonText(lines: 2),
        )
      else
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Planning notes'), Text('Owner: Mara Chen')],
        ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ),
    ],
  );
}
```
