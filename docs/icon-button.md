# Icon button

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for a whole set of tools.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/cupertino.md).

## Add a day

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: Plus symbol for extending the loan.
- `semanticLabel`: Accessible name for the icon-only action.
- `onPressed`: Adds one day to the current loan period.

API: [ApplianceIconButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
