# Pagination: `CarbonPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`CarbonPageDots`](page-dots.md) for a few pages people swipe through.
- [`CarbonScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`CarbonPagination(…)`

- `required int page`: The current page; the first one is 1.
- `required int pageCount`: How many pages there are.
- `required ValueChanged<int>? onPageChanged`: Called with the number of the page that is chosen; null disables it.
- `int itemsShown = 10`: How many numbers show at most.

Has to be true: `pageCount >= 1`; `page >= 1 && page <= pageCount`; `itemsShown >= 4`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  // Carbon numbers its pages from 1, as its PaginationNav does.
  int page = 1;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonPagination(
          pageCount: titles.length,
          page: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}
```
