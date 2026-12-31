# Pagination in Ledger

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/ledger.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/ledger.md) for a list that scrolls in its own part of the page.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Browse result pages

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerPagination(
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
  const LedgerApp(
    currency: 'USD',
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `pageCount`: How many pages there are.
- `page`: The current page, from 1.
- `onChanged`: Called with the page that is pressed; null disables it.

API: [LedgerPagination](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
