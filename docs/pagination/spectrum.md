# Pagination in Adobe Spectrum

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/spectrum.md) for a few pages people swipe through.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/spectrum.md) for a list that scrolls in its own part of the page.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Browse result pages

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumPagination(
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
  const SpectrumApp(
    home: Center(child: BrowseResults()),
  ),
);
```

## Parameters

- `page`: The current page, counted from 0.
- `count`: The number of pages.
- `onChanged`: Called with the chosen page. Null disables the buttons.
- `semanticLabel`: The name of the page buttons, for a screen reader.

API: [SpectrumPagination](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPagination-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the available page actions and activate another page. At either end, inspect which controls remain available.
- **Screen readers.** Read the available page numbers, current selection and result title.
- **Direction and type.** Compare the previous and next controls in RTL. Increase the text size to see how the page labels fit.
