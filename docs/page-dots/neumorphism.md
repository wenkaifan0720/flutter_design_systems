# Page indicator dots in Neumorphism

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/neumorphism.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/neumorphism.md) for steps that have names.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Browse three pages

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicPageDots(
        count: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `count`: How many pages there are.
- `selectedIndex`: The index of the current page.
- `onChanged`: Called with the index of the page to show; null only shows the dots.

API: [NeumorphicPageDots](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
