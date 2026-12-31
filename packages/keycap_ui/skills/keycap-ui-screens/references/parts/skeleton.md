# Skeleton: `KeycapSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`KeycapSpinner`](circular-progress.md) for a task people started.
- [`KeycapEmptyState`](empty-state.md) when there is nothing to load yet.
- [`KeycapStatusView`](status-view.md) when loading failed.

## How it is made

`KeycapSkeleton(…)`

- `double? width`: The width; null fills the width, or is 160 in a `Row`, which sets no limit.
- `double height = 16`: The height.
- `double? radius`: The corner radius; null uses one that fits the `height`.

Used with it: [`KeycapButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const KeycapSkeleton(width: 176, height: 16),
              const KeycapSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        KeycapButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
