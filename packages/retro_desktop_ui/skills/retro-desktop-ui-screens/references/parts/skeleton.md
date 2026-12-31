# Skeleton: `RetroDesktopSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`RetroDesktopCircularProgressIndicator`](circular-progress.md) for a task people started.
- [`RetroDesktopEmptyState`](empty-state.md) when there is nothing to load yet.
- [`RetroDesktopStatusView`](status-view.md) when loading failed.

## How it is made

`RetroDesktopSkeleton(…)`

- `int lines = 3`: The number of bars.
- `String? semanticLabel`: The name for a screen reader; null says "Loading" in the app's language.
- `double? width`: Its width; null takes the width it is given, or 160 in a `Row`.

Has to be true: `lines > 0`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          if (loading) ...[
            const Text('Loading file details'),
            const RetroDesktopSkeleton(lines: 2),
          ] else ...[
            const Text('Planning notes'),
            const Text('Owner: Mara Chen'),
          ],
          RetroDesktopButton(
            Text(loading ? 'Show details' : 'Reload'),
            onPressed: () => setState(() => loading = !loading),
          ),
        ],
      ),
    ),
  );
}
```
