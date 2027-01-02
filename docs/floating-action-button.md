# Floating action button

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for an action on the page itself, such as saving it.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/cupertino.md).

## Create a note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: SizedBox(
      height: 184,
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Text('Notes: $notes'),
          ),
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: AntFloatButton(
              primary: true,
              icon: const AntIcon(AntIcons.plusOutlined),
              semanticLabel: 'Add note',
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon.
- `onPressed`: Called when pressed; null disables it.
- `label`: A short text below the icon.
- `primary`: Whether it has the main colour, as it always has on a phone.
- `square`: Whether it is a rounded square.
- `semanticLabel`: The name for a screen reader.

API: [AntFloatButton](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntFloatButton-class.html)

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It is at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
