# Count badge

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a figure that matters by itself.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cupertino.md).

## Read messages

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        const SizedBox(height: 12),
        ApplianceBadge(Text('$unread')),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `text`: The figure.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceBadge](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
