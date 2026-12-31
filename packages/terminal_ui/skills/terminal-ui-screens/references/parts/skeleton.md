# Skeleton: `TermSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`TermSpinner`](circular-progress.md) for a task people started.
- [`TermEmptyState`](empty-state.md) when there is nothing to load yet.
- [`TermStatusView`](status-view.md) when loading failed.

## How it is made

`TermSkeleton(…)`

- `int lines = 3`: How many lines there are.
- `int? cols`: Their width in cells; null takes the whole width.
- `String? semanticLabel`: The name for a screen reader; null takes `TermLocalizations.loadingLabel`.

Used with it: [`TermButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          const TermSkeleton(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        TermButton(
          label: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
