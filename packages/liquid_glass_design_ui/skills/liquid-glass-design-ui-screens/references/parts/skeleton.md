# Skeleton: `GlassRedacted`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`GlassSpinner`](circular-progress.md) for a task people started.
- [`GlassEmptyState`](empty-state.md) when there is nothing to load yet.
- [`GlassEmptyState`](status-view.md) when loading failed.

## How it is made

`GlassRedacted(…)`

- `bool redacted = true`: Whether blocks are shown in place of `child`.
- `String? semanticLabel`: What a screen reader says while `redacted`, such as 'Loading'.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `required Widget child`: The content.

Used with it: [`GlassButton`](icon-button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassRedacted(
          redacted: loading,
          semanticLabel: 'Loading file details',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [Text('Planning notes'), Text('Owner: Mara Chen')],
          ),
        ),
        GlassButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
