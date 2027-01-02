# Toast or snackbar

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap.md) for an answer of a word or two, where it was made.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cupertino.md).

## Confirm a save

It shows at the top of the window, on a phone in the middle.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Center(
    child: Builder(
      builder: (context) => AntButton(
        onPressed: () =>
            showAntMessage(context, Text('Revision ${++revision} saved')),
        child: const Text('Save draft'),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context inside the app.
- `message`: The text of the toast.
- `type`: The kind of message, which sets the icon.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.
- `duration`: How long the message stays: by default 3 seconds, or with a button until that is pressed.
- `persist`: Whether the toast stays until it is closed.

API: [showAntMessage](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntMessage.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
