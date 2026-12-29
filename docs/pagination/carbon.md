# Pagination in IBM Carbon

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/carbon.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/carbon.md) for a list that scrolls in its own part of the page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Browse result pages

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  // Carbon numbers its pages from 1, as its PaginationNav does.
  int page = 1;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonPagination(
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
  const CarbonApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page, from 1.
- `pageCount`: How many pages there are.
- `onPageChanged`: A page chosen; null turns the keys off.
- `itemsShown`: The most page keys between the carets, overflow keys among them.
- `style`: Overrides, over `CarbonThemeData.paginationStyle`, for each key's state (selected for the current page, hovered, pressed, focused, disabled): its overlay (`RawStyle.overlayColor`), its figure (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its size (48 square of its own) and its pointer (`RawStyle.mouseCursor`); the carets' colour (`RawStyle.iconColor`).

API: [CarbonPagination](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
