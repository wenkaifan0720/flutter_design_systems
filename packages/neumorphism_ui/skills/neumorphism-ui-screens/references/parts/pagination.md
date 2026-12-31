# Pagination: `NeumorphicPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`NeumorphicPageDots`](page-dots.md) for a few pages people swipe through.
- [`NeumorphicScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`NeumorphicPagination(…)`

- `required int count`: The number of pages.
- `required int page`: The index of the current page, from 0.
- `ValueChanged<int>? onChanged`: Called with the index of the page to show; null disables it.

Has to be true: `count > 0`; `page >= 0 && page < count`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicPagination(
          count: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
