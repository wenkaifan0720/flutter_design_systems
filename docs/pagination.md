# Pagination

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area.md) for a list that scrolls in its own part of the page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/cupertino.md).

## Browse result pages

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  int page = 0;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntPagination(
          pageCount: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page; the first is 0.
- `pageCount`: The number of pages.
- `onChanged`: Called with the page to open; null disables it.
- `size`: The size of the buttons.
- `semanticLabel`: The name for a screen reader.

API: [AntPagination](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
