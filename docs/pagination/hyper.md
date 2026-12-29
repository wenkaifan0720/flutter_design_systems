# Pagination in HyperOS

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hyper.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hyper.md) for a list that scrolls in its own part of the page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Browse result pages

A grey pill lies under the current page. On a narrow screen fewer page numbers show, so the buttons stay on one line.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperPagination(
          pageCount: titles.length,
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
  const HyperApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page, counted from 0.
- `pageCount`: The number of pages.
- `onChanged`: Called with the chosen page. Null disables the buttons.
- `semanticLabel`: The name of the page buttons, for a screen reader.
- `style`: The feel for the pages: `corners: 0` makes the background of the current one square, and `press` is how dark one gets under a finger.

API: [HyperPagination](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Each page and each step is a Tab stop, and Enter or Space goes there. At either end the step that leads nowhere is off.
- **Screen readers.** Each page is read with its number, and the current one as chosen. The steps are read as "Previous page" and "Next page".
- **Direction and type.** The pages run from the reading start, and the arrows of the steps turn with them.
