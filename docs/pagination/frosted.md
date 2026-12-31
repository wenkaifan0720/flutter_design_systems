# Pagination in Frosted Glass

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/frosted.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/frosted.md) for a list that scrolls in its own part of the page.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Browse result pages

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `pageCount`: How many pages there are.
- `selectedIndex`: The index of the selected page, from 0.
- `onChanged`: Called with the index of the pressed page; null disables it.

API: [FrostedPagination](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
