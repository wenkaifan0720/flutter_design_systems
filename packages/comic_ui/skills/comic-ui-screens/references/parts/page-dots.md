# Page indicator dots: `ComicPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`ComicPagination`](pagination.md) for a long list.
- [`ComicStepProgress`](step-progress.md) for steps that have names.

## How it is made

`ComicPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int selectedIndex`: The index of the current page.
- `required String semanticLabel`: The name for a screen reader.
- `ValueChanged<int>? onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.

Has to be true: `pageCount >= 0`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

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
```
