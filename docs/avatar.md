# Avatar

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media.md) for a picture of anything else.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cupertino.md).

## Switch reviewers

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});

  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;

  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const AntApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: One or two letters, shown when there is no picture.
- `child`: The picture, which fills the circle.
- `icon`: The icon, shown when there are no picture and no letters; a person when null.
- `hue`: The colour behind the letters or the icon; grey when null.
- `square`: Whether it is a rounded square, such as for a team or an agent.
- `size`: The size: 24, 32 or 40 wide; on a phone 32, 44 or 56.
- `dimension`: The width, instead of that of `size`.
- `semanticLabel`: The name of the person for a screen reader.

API: [AntAvatar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
