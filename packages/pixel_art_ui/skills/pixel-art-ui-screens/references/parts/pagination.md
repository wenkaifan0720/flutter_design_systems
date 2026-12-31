# Pagination: `PixelPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`PixelPageDots`](page-dots.md) for a few pages people swipe through.
- [`PixelScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`PixelPagination(…)`

- `required int page`: The current page, from 0.
- `required int pageCount`: The number of pages.
- `required ValueChanged<int>? onPageChanged`: Called with the page to go to; null disables it.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `pageCount >= 0`; `pageCount == 0 || (page >= 0 && page < pageCount)`.

Used with it: [`PixelGapY`](page.md).

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelPagination(
          pageCount: titles.length,
          page: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const PixelGapY(6),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
