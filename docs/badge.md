# Count badge

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a figure that matters by itself.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cupertino.md).

## Read messages

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        AntBadge(count: unread, semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number.
- `overflowCount`: The highest number shown; for more, a plus follows it.
- `showZero`: Whether 0 is shown.
- `child`: The widget with the badge on its corner.
- `hue`: The colour, instead of red or that of `status`.
- `size`: The size of the number on a desktop: 14 high for `AntSize.small`, else 20.
- `semanticLabel`: The name for a screen reader, instead of the number.

API: [AntBadge](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge-class.html)

## Parameters of AntBadge.dot

- `shows`: Whether the dot is shown.
- `child`: The widget with the badge on its corner.

API: [AntBadge.dot](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/dot.html)

## Parameters of AntBadge.status

- `status`: The status, for a dot with a label.
- `label`: The label beside the dot.

API: [AntBadge.status](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/status.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge is at the end of its control, so it changes sides in right-to-left text.
