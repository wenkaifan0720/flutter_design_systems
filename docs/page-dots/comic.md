# Page indicator dots in Comic

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/comic.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/comic.md) for steps that have names.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Browse three pages

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicPageDots(
        pageCount: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: Total number of pages.
- `selectedIndex`: Zero-based position of the current page.
- `onPageChanged`: Receives the position requested by a dot.

API: [ComicPageDots](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
