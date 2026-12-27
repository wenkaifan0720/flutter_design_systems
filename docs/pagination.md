# Pagination

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area.md) for a list that scrolls in its own part of the page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/cupertino.md).

## Browse result pages

```dart
import 'package:appliance_ui/appliance_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  int page = 1;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppliancePagination(
          pageCount: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `pageCount`: Total number of result pages.
- `page`: Current page, counted from 1.
- `onChanged`: Receives the requested page.

API: [AppliancePagination](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the available page actions and activate another page. At either end, inspect which controls remain available.
- **Screen readers.** Read the available page numbers, current selection and result title.
- **Direction and type.** Compare the previous and next controls in RTL. Increase the text size to see how the page labels fit.
