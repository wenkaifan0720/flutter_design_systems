# Page indicator dots in Civic

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/civic.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/civic.md) for steps that have names.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Browse three pages

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  static const pages = ['Cover', 'Notes', 'Credits'];
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Text(pages[page], style: context.civicText.headingM),
      CivicPageDots(
        pageCount: pages.length,
        selectedIndex: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `selectedIndex`: The index of the current page.
- `onPageChanged`: Called with the index of a pressed mark; null makes the marks no buttons.
- `pageLabel`: The name of a mark for a screen reader, from its number and the number of pages; "Page 2 of 5" in the app's language when null.

API: [CivicPageDots](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
