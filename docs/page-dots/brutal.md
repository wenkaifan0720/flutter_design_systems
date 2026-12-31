# Page indicator dots in Brutalism

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/brutal.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/brutal.md) for steps that have names.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Browse three pages

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `page`: The index of the current page, from 0.
- `onPageChanged`: Called with the index of a page on a tap; null when the squares are no buttons.

API: [BrutalPageDots](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
