# Icon button

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for a whole set of tools.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/cupertino.md).

## Add a day

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntButton.icon(
        icon: const AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: An icon beside them.
- `semanticLabel`: What a screen reader says in place of the words.
- `onPressed`: Called on a press; null turns the button off.
- `type`: How much it stands out.
- `shape`: Its outline.
- `size`: How large it is.
- `danger`: Whether it destroys something.
- `loading`: Whether its work goes on.

API: [AntButton.icon](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntButton/icon.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
