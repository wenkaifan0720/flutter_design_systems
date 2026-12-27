# Skeleton

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) when loading failed.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cupertino.md).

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

- `width`: Width of one placeholder line.
- `height`: Thickness of that line.

API: [ApplianceSkeleton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSkeleton-class.html)

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
