# Toolbar

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for the title and the actions of a page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cupertino.md).

## Format a note

It is one stop for Tab; the arrow keys move from tool to tool.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          AntButton.icon(
            type: bold ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.boldOutlined),
            semanticLabel: 'Bold',
            onPressed: () => setState(() => bold = !bold),
          ),
          AntButton.icon(
            type: italic ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.italicOutlined),
            semanticLabel: 'Italic',
            onPressed: () => setState(() => italic = !italic),
          ),
          AntButton.icon(
            type: underline ? AntButtonType.primary : AntButtonType.text,
            icon: const AntIcon(AntIcons.underlineOutlined),
            semanticLabel: 'Underline',
            onPressed: () => setState(() => underline = !underline),
          ),
          const AntToolbarDivider(),
          AntButton(
            type: AntButtonType.text,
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
  const AntApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The tools.
- `semanticLabel`: The bar's name for a screen reader.
- `direction`: Along the page, or down it.
- `overflowBuilder`: Builds what holds the tools that have left the row, given their places in `children`.
- `framed`: Whether it stands on a piece of its own, or on the page.

API: [AntToolbar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group named Text formatting; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
