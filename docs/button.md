# Button

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button.md) for an action that comes in a few variants.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cupertino.md).

## Save a draft

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ApplianceButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Runs the action. Pass null to disable it.
- `icon`: Adds an icon beside the legend.
- `style`: Overrides the key.
- `isDestructiveAction`: Applies the destructive action treatment.
- `focusNode`: Supplies the FocusNode owned by the caller.
- `autofocus`: Requests keyboard focus when the control first appears.

API: [ApplianceButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves focus to an enabled button. Enter or Space activates it. A disabled action leaves the focus order.
- **Screen readers.** The button exposes its label, role and enabled state. The visible label changes when the draft is saved.
- **Direction and type.** The actions follow reading order in RTL. At larger text sizes they can wrap onto separate lines.
