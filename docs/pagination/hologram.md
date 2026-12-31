# Pagination in Hologram

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hologram.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hologram.md) for a list that scrolls in its own part of the page.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Browse result pages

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

void main() => runApp(
  const HologramApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The index of the current page, from 0.
- `pageCount`: The number of pages.
- `onPageChanged`: Called with the index of the chosen page; null disables it.
- `semanticLabel`: What a screen reader calls the pages.
- `style`: Its style, over `HologramThemeData.paginationStyle`.

API: [HologramPagination](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
