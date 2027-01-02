# Button

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button.md) for an action that comes in a few variants.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cupertino.md).

## Save a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      AntButton(
        type: AntButtonType.primary,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      AntButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when pressed; null disables it.
- `child`: The label; null for a button that is only an icon.
- `icon`: An icon beside the label.
- `iconAtEnd`: Whether the icon is after the label.
- `type`: The type.
- `danger`: Whether the action is destructive, such as deleting.
- `ghost`: Whether it has no background, such as on a picture or a coloured area.
- `shape`: The shape.
- `size`: The size.
- `loading`: Whether it shows a spinner and can't be pressed.
- `block`: Whether it fills the width.
- `onLongPress`: Called on a long press.

API: [AntButton](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its label, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
