# Skeleton

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) when loading failed.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cupertino.md).

## Load file details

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

void main() => runApp(
  const AntApp(
    home: Center(child: LoadFileDetails()),
  ),
);
```

## Parameters

- `avatar`: Whether there is a circle before the lines.
- `title`: Whether there is a title above the lines.
- `rows`: The number of lines.
- `round`: Whether the corners are fully round.
- `active`: Whether a light moves over it.
- `semanticLabel`: The name for a screen reader, such as "Loading"; null says nothing.

API: [AntSkeleton](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSkeleton-class.html)

## Parameters of AntSkeleton.block

- `width`: The width.
- `height`: The height of a block.

API: [AntSkeleton.block](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSkeleton/block.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** The grey shapes say nothing. Say in words that something is loading.
- **Direction and type.** Give the shapes the size of what is coming, so that nothing moves when it is there.
