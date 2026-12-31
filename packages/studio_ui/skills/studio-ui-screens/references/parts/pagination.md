# Pagination: `StudioPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`StudioPageDots`](page-dots.md) for a few pages people swipe through.
- [`StudioScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`StudioPagination(…)`

- `required int page`: The page that shows.
- `required int pageCount`: How many pages there are.
- `required ValueChanged<int>? onChanged`: Called with the page to show; null disables it.
- `String? semanticLabel`: The name for a screen reader; null uses `StudioLocalizations.paginationLabel`, "Page".

Has to be true: `pageCount > 0`; `page >= 1 && page <= pageCount`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioPagination(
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
