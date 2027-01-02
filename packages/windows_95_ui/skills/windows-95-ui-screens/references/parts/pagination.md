# Pagination: `Win95Pagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`Win95PageDots`](page-dots.md) for a few pages people swipe through.
- [`Win95ScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`Win95Pagination(…)`

- `required int page`: The open page; the first is 0.
- `required int pageCount`: How many pages there are.
- `required ValueChanged<int>? onChanged`: Called with the page to open.
- `String? semanticLabel`: What a screen reader calls the row.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95Pagination(
          pageCount: titles.length,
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
