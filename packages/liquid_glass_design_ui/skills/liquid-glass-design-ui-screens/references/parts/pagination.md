# Pagination: `GlassPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`GlassPageDots`](page-dots.md) for a few pages people swipe through.

## How it is made

`GlassPagination(…)`

- `required int index`: The page shown, counted from 0: the first is 0, though its place says 1.
- `required int count`: How many pages there are.
- `required ValueChanged<int>? onChanged`: Called with the page a place, the menu or a step goes to; off when null.
- `RawPageWindow window = const RawPageWindow()`: Which pages have places around the one shown, and where "…" folds the rest.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `count >= 0`; `count == 0 || (index >= 0 && index < count)`.

## Its pieces

`RawPageWindow(…)`: Which pages a `RawPagination` shows: `boundaries` at each end, and `siblings` on both sides of the current page.

- `int siblings = 1`: How many pages show on each side of the current page.
- `int boundaries = 1`: How many pages show at each end.
- `RawPageWindowShape shape = RawPageWindowShape.stable`: Which pages show near the first and the last page.
- `bool fillSingleGaps = true`: Whether a gap for a single page shows that page.

Has to be true: `siblings >= 0`; `boundaries >= 0`.

`RawPageWindow.from(…)`: Shows the pages and gaps that `items` returns. Also takes `RawPageItemsBuilder items`. Without `siblings`, `boundaries`, `shape`, `fillSingleGaps`.

## Browse result pages

Move between three pages of notes. Each has a title of its own, shown with the number of the page.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassPagination(
          count: titles.length,
          index: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
