# Pagination in Appliance

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/appliance.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/appliance.md) for a list that scrolls in its own part of the page.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Browse result pages

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        AppliancePagination(
          pageCount: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page $page · ${titles[page - 1]}'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `pageCount`: Total number of result pages.
- `page`: Current page, counted from 1.
- `onChanged`: Receives the requested page.

API: [AppliancePagination](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the available page actions and activate another page. At either end, inspect which controls remain available.
- **Screen readers.** Read the available page numbers, current selection and result title.
- **Direction and type.** Compare the previous and next controls in RTL. Increase the text size to see how the page labels fit.
