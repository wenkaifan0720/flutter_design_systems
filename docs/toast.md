# Toast or snackbar

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap.md) for an answer of a word or two, where it was made.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cupertino.md).

## Confirm a save

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ApplianceToaster(
    child: Center(
      child: Builder(
        builder: (context) => ApplianceButton(
          child: Text('Save draft'),
          onPressed: () =>
              showApplianceToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation shown after a save.
- `actionLabel`: Text for an optional action.
- `onAction`: Handles that action.
- `duration`: How long a confirmation remains visible.
- `title`: Optional heading for the notice.

API: [showApplianceToast](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/showApplianceToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
