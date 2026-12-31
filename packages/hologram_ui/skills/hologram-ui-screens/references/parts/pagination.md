# Pagination: `HologramPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`HologramPageDots`](page-dots.md) for a few pages people swipe through.
- [`HologramScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`HologramPagination(…)`

- `required int page`: The index of the current page, from 0.
- `required int pageCount`: The number of pages.
- `required ValueChanged<int>? onPageChanged`: Called with the index of the chosen page; null disables it.
- `String? semanticLabel`: What a screen reader calls the pages.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});

  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];
  int page = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramPagination(
          semanticLabel: 'Result pages',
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
