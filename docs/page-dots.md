# Page indicator dots

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for steps that have names.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/cupertino.md).

## Browse three pages

```dart
import 'package:appliance_ui/appliance_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(titles[page]),
      const SizedBox(height: 12),
      AppliancePageDots(
        count: titles.length,
        index: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `count`: Total number of pages.
- `index`: Zero-based position of the current page.
- `onChanged`: Receives the position requested by a dot.

API: [AppliancePageDots](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
