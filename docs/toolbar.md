# Toolbar

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for the title and the actions of a page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cupertino.md).

## Format a note

```dart
import 'package:appliance_ui/appliance_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ApplianceToolbar(
        semanticLabel: 'Text formatting',
        children: [
          ApplianceIconButton(
            icon: const Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ApplianceIconButton(
            icon: const Icon(LucideIcons.italic),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ApplianceIconButton(
            icon: const Icon(LucideIcons.underline),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ApplianceButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `direction`: Along a row, or down a column.

API: [ApplianceToolbar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group named Text formatting; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
