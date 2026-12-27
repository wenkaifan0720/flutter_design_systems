# Page indicator dots in Material 3 Expressive

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/material_expressive.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material_expressive.md) for steps that have names.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Browse three pages

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(titles[page]),
      const SizedBox(height: 12),
      ExpressivePageDots(
        pageCount: titles.length,
        page: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: Total number of pages.
- `page`: Zero-based position of the current page.
- `onChanged`: Receives the position requested by a dot.

API: [ExpressivePageDots](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressivePageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
