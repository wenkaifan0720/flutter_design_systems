# Count badge

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a figure that matters by itself.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cupertino.md).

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

- `count`: How many.
- `overflowCount`: The most it says; more is this with a plus.
- `showZero`: Whether it shows a 0.
- `child`: What it stands on.
- `hue`: Its colour in place of red, or of what `status` says.
- `size`: How large the figure is: 14 high when small, else 20.
- `semanticLabel`: What a screen reader says for the figure or the dot.

API: [AntBadge](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge-class.html)

## Parameters of AntBadge.dot

- `shows`: Whether the dot shows.
- `child`: What it stands on.

API: [AntBadge.dot](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/dot.html)

## Parameters of AntBadge.status

- `status`: How something stands, for a dot with words.
- `label`: The words beside that dot.

API: [AntBadge.status](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/status.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
