# Page indicator dots in Cyberdeck

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/cyberdeck.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cyberdeck.md) for steps that have names.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Browse three pages

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckPageDots(
        count: titles.length,
        selectedIndex: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `count`: Total page count.
- `selectedIndex`: Active zero-based index.
- `onChanged`: Optional tap callback to jump directly to a page.

API: [CyberdeckPageDots](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
