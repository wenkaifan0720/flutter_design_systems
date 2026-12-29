# Pagination in Polariscope

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/polariscope.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/polariscope.md) for a list that scrolls in its own part of the page.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Browse result pages

The current page is printed. In a narrow space fewer pages stand beside it, so the keys keep one row.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopePagination(
          count: titles.length,
          page: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page, counted from 0.
- `count`: How many pages there are.
- `onChanged`: Receives the chosen page; null turns the keys off.
- `semanticLabel`: Names the pages for a screen reader.

API: [PolariscopePagination](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopePagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
