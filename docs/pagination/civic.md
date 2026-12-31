# Pagination in Civic

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/civic.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/civic.md) for a list that scrolls in its own part of the page.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Browse result pages

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicPagination(
          pageCount: titles.length,
          selectedIndex: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `selectedIndex`: The index of the current page.
- `onPageChanged`: Called with the index of the page to show; null disables it.

API: [CivicPagination](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
