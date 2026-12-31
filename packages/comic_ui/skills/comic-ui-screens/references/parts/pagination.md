# Pagination: `ComicPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`ComicPageDots`](page-dots.md) for a few pages people swipe through.
- [`ComicScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`ComicPagination(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The current page; the first is 0.
- `ValueChanged<int>? onPageChanged`: Called with the page to go to; null disables it.
- `int window = 1`: How many page numbers show on each side of the current one.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `pageCount >= 1`; `page >= 0 && page < pageCount`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicPagination(
          pageCount: titles.length,
          page: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
