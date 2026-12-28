# Side sheet

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) for a question that has to be answered.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/cupertino.md).

## Inspect a file

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntDrawer<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: The context of the page it opens over.
- `builder`: Builds what is in it.
- `title`: Its name, at the top.
- `extra`: What stands at the end of the title: a button.
- `footer`: What stands at its foot and does not scroll.
- `edge`: The edge of the window it comes from.
- `width`: How wide it is on a computer.
- `barrierDismissible`: Whether a press outside closes it.

API: [showAntDrawer](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntDrawer.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
