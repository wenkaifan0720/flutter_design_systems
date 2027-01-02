# Grouped list

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header.md) for a name above anything else.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/cupertino.md).

## Choose a delivery channel

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});

  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntList(
            bordered: true,
            header: const Text('Delivery'),
            children: [
              AntListItem(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                arrow: false,
                onPressed: () => setState(() => channel = 'Email'),
              ),
              AntListItem(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                arrow: false,
                onPressed: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `AntListItem`s.
- `header`: What is above the rows, such as a title.
- `footer`: What is below the rows.
- `bordered`: Whether it has a border on a desktop.
- `inset`: Whether it is a card with space around it on a phone.
- `split`: Whether a line is between two rows.
- `size`: The size of the rows on a desktop.
- `semanticLabel`: The name for a screen reader.

API: [AntList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntList-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
