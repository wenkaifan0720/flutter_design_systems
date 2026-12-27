# Skeleton in Northern Lights

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/northern_lights.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/northern_lights.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/northern_lights.md) when loading failed.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Load file details

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
              AuroraSkeleton(width: 176, height: 14),
              AuroraSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        AuroraButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `width`: The width of the bar. Null fills the row.
- `height`: The height of the bar. `AuroraSkeleton.circle` makes a round one.
- `semanticLabel`: What is loading, for a screen reader.

API: [AuroraSkeleton](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
