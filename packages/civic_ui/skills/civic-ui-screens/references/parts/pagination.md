# Pagination: `CivicPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`CivicPageDots`](page-dots.md) for a few pages people swipe through.
- [`CivicScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`CivicPagination(…)`

- `required int pageCount`: The number of pages.
- `required int selectedIndex`: The index of the current page.
- `required ValueChanged<int>? onPageChanged`: Called with the index of the page to show; null disables it.
- `Uri Function(int)? urlOf`: The address of a page, such as `(i) => Uri.parse('/streets?page=${i + 1}')`.
- `String? previousLabel`: The label of the link back; "Previous page" in the app's language when null.
- `String? nextLabel`: The label of the link forward; "Next page" in the app's language when null.

Has to be true: `pageCount > 0`; `selectedIndex >= 0 && selectedIndex < pageCount`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicPagination(
          pageCount: titles.length,
          selectedIndex: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
