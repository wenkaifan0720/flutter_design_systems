# Pagination: `BrutalPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`BrutalPageDots`](page-dots.md) for a few pages people swipe through.
- [`BrutalScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`BrutalPagination(…)`

- `required int page`: The current page, counted from 1.
- `required int pageCount`: The number of pages.
- `required ValueChanged<int>? onPageChanged`: Called with the chosen page; null disables the buttons.
- `String? semanticLabel`: The name for a screen reader; null uses `BrutalLocalizations.paginationLabel`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  int page = 1;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrutalPagination(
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
