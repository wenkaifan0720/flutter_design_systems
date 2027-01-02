# Page indicator dots

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for steps that have names.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/cupertino.md).

## Browse three pages

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntPageIndicator(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `page`: The current page; the first is 0.
- `onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.
- `onPicture`: Whether it is over a picture.
- `pageLabel`: The name of a dot for a screen reader; such as "Page 2 of 5" in the app's language when null.

API: [AntPageIndicator](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPageIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot is at the reading start. Dots keep their size when the text grows.
