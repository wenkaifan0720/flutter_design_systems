# Action sheet

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cupertino.md).

## Choose a file action

The sheet closes first, then the chosen action runs.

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

- `context`: The context of the page it opens over.
- `actions`: What it offers, each an `AntAction`.
- `extra`: A quiet line over the actions.
- `cancelLabel`: The words of the row that closes it.
- `semanticLabel`: Its name for a screen reader.

API: [showAntActionSheet](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
