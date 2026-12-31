# Pagination: `Fluent2Pagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`Fluent2PageDots`](page-dots.md) for a few pages people swipe through.
- [`Fluent2ScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`Fluent2Pagination(…)`

- `required int page`: The current page.
- `required int pages`: The number of pages.
- `ValueChanged<int>? onChanged`: Called with the page to show; null disables it.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `page >= 1 && page <= pages`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Pagination(
          pages: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
          semanticLabel: 'Result pages',
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}
```
