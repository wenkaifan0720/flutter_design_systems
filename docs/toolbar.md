# Toolbar

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for the title and the actions of a page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cupertino.md).

## Format a note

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

  // A screen reader says "selected" for a letter that is on.
  Widget _letter(
    AntIconData icon,
    String name, {
    required bool on,
    required VoidCallback onPressed,
  }) => MergeSemantics(
    child: Semantics(
      selected: on,
      child: AntButton.icon(
        type: on ? AntButtonType.primary : AntButtonType.text,
        icon: AntIcon(icon),
        semanticLabel: name,
        onPressed: onPressed,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          _letter(
            AntIcons.boldOutlined,
            'Bold',
            on: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          _letter(
            AntIcons.italicOutlined,
            'Italic',
            on: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          _letter(
            AntIcons.underlineOutlined,
            'Underline',
            on: underline,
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

- `children`: The buttons and other controls, in order.
- `semanticLabel`: The name for a screen reader.
- `direction`: Whether the buttons are in a row or in a column.
- `overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`.
- `framed`: Whether it has a background and a border.

API: [AntToolbar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
