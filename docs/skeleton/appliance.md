# Skeleton in Appliance

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/appliance.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/appliance.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/appliance.md) when loading failed.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Load file details

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
              const ApplianceSkeleton(width: 176, height: 16),
              const ApplianceSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        ApplianceButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `width`: The width; null fills the available width, or is 160 where that has no limit, as in a `Row`.
- `height`: The height.

API: [ApplianceSkeleton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** The grey shapes say nothing. Say in words that something is loading.
- **Direction and type.** Give the shapes the size of what is coming, so that nothing moves when it is there.
