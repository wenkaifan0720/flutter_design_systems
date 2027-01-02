# Action sheet

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cupertino.md).

## Choose a file action

The sheet closes first, then the action runs.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntButton(
        onPressed: () => showAntActionSheet(
          context: context,
          extra: const Text('File actions'),
          actions: [
            AntAction('Pin', onPressed: () => setState(() => pinned = true)),
            AntAction('Unpin', onPressed: () => setState(() => pinned = false)),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `actions`: The actions to choose from.
- `extra`: A text above the actions.
- `cancelLabel`: The label of the cancel button.
- `semanticLabel`: The name of the sheet for a screen reader.

API: [showAntActionSheet](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its label, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
