# Tabs

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for sections people read one below the other.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cupertino.md).

## Switch sections

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntTabs(
        tabs: const [
          AntTab(label: 'Overview'),
          AntTab(label: 'Activity'),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order.
- `selectedIndex`: Which one shows.
- `onChanged`: Called with the tab chosen; null turns them off.
- `type`: How they look.
- `size`: How large they are.
- `centered`: Whether they stand in the middle of the row.
- `extra`: What stands at the row's end.
- `semanticLabel`: What a screen reader calls them.

API: [AntTabs](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTabs-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
