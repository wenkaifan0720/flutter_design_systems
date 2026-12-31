# Pagination in Art Deco

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/lacquer.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/lacquer.md) for a list that scrolls in its own part of the page.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Browse result pages

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerPagination(
          pageCount: titles.length,
          page: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page.
- `pageCount`: The number of pages.
- `onPageChanged`: Called with the number of the page that is chosen; null disables it.

API: [LacquerPagination](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
