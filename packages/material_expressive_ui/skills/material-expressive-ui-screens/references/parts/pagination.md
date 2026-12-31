# Pagination: `ExpressivePagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`ExpressivePageDots`](page-dots.md) for a few pages people swipe through.
- [`ExpressiveScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`ExpressivePagination(…)`

- `required int page`: The current page, counted from 1.
- `required int pageCount`: The number of pages.
- `required ValueChanged<int> onChanged`: Called with the page to open.
- `int siblings = 1`: How many pages it shows on each side of the current one.
- `String? semanticLabel`: The name for a screen reader; "Pagination" in the app's language when null.

Has to be true: `pageCount >= 1`; `page >= 1 && page <= pageCount`; `siblings >= 0`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressivePagination(
          pageCount: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}
```
