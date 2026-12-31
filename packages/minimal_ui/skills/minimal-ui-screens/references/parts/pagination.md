# Pagination: `MinimalPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`MinimalPageDots`](page-dots.md) for a few pages people swipe through.
- [`MinimalScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`MinimalPagination(…)`

- `required int page`: The current page, counted from 0.
- `required int pageCount`: How many pages there are.
- `ValueChanged<int>? onPageChanged`: Called with the page that is pressed, counted from 0; null disables it.
- `int siblings = 1`: How many numbers show on each side of the current one.

Has to be true: `pageCount > 0`; `page >= 0 && page < pageCount`; `siblings >= 0`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalPagination(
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
