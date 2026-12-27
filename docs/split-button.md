# Split button

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) when no variant is wanted more than the others.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/cupertino.md).

## Choose how to save

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          RawSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: Name of the primary action.
- `onPressed`: Saves the current draft.
- `actions`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [ApplianceSplitButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
