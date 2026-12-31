# Pagination: `PolariscopePagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`PolariscopePageDots`](page-dots.md) for a few pages people swipe through.
- [`PolariscopeScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`PolariscopePagination(…)`

- `required int page`: The current page; the first is 0.
- `required int count`: How many pages there are.
- `required ValueChanged<int>? onChanged`: Called with the page to open; null disables it.
- `String? semanticLabel`: The name for a screen reader.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopePagination(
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
