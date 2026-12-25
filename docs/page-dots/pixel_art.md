# Page indicator dots in Pixel

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/pixel_art.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/pixel_art.md) for steps that have names.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Browse three pages

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      const PixelGapY(6),
      PixelPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: How many pages.
- `page`: The page showing, from 0.
- `onPageChanged`: Goes to a page; the dots only show when null.

API: [PixelPageDots](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
