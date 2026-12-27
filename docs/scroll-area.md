# Scroll area

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end.md) for rows that keep coming at the end, such as a chat.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/cupertino.md).

## Browse the stops

```dart
import 'package:appliance_ui/appliance_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});
  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 150,
      child: ApplianceScrollArea(
        controller: scroll,
        semanticLabel: 'Route stops',
        child: ListView(
          controller: scroll,
          children: [
            for (var stop = 1; stop <= 12; stop++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Stop $stop'),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: Controls the scroll position. Give the child scroll view the same controller.
- `child`: The scroll view.
- `axis`: Which way it scrolls.
- `semanticLabel`: Its name for a screen reader.

API: [ApplianceScrollArea](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
