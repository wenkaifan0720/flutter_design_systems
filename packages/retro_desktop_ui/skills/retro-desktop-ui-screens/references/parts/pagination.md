# Pagination: `RetroDesktopPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`RetroDesktopPageDots`](page-dots.md) for a few pages people swipe through.
- [`RetroDesktopScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`RetroDesktopPagination(…)`

- `required int count`: How many pages there are.
- `required int page`: The open page; the first is 0.
- `ValueChanged<int>? onChanged`: Called with the page that is pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader; null says "Pages" in the app's language.

Has to be true: `count > 0`; `page >= 0 && page < count`.

`RetroDesktopPagination.shown(count, page, …)` gives `List<int?>`: The pages that get a button, with null where some are left out.

- `int count`: How many pages there are.
- `int page`: The open page; the first is 0.
- `int most = 7`: `most` is how many places there are.

Used with it: [`RetroDesktopSurface`](page.md).

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopPagination(
            count: titles.length,
            page: page,
            onChanged: (next) => setState(() => page = next),
          ),
          const SizedBox(height: 12),
          Text('Page ${page + 1} · ${titles[page]}'),
        ],
      ),
    ),
  );
}
```
