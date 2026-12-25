# Pagination: `FrostedPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`FrostedPageDots`](page-dots.md) for a few pages people swipe through.
- [`FrostedScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`FrostedPagination(…)`

- `required int pageCount`: Total number of result pages.
- `required int selectedIndex`: Current page, counted from 0.
- `ValueChanged<int>? onChanged`: Receives the requested page.
- `String? semanticLabel`: What a screen reader calls it.

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedPagination(
          pageCount: titles.length,
          selectedIndex: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
