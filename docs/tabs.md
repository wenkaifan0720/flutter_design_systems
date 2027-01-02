# Tabs

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for sections people read one below the other.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cupertino.md).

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
- `selectedIndex`: The index of the selected tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `type`: How they look on a desktop.
- `size`: The size on a desktop.
- `centered`: Whether they are in the middle of the row instead of at the start.
- `extra`: What is at the end of the row, such as a button.
- `semanticLabel`: The name for a screen reader.

API: [AntTabs](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTabs-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
