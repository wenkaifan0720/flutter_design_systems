# Page indicator dots in Liquid Glass

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/liquid_glass.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/liquid_glass.md) for steps that have names.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Browse three pages

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});

  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) {
    // The dots are white, for a photo under them; on a plain page they take the text's colour.
    final ink = DefaultTextStyle.of(context).style.color!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        GlassPageDots(
          count: titles.length,
          index: page,
          color: ink.withValues(alpha: 0.3),
          currentColor: ink,
          semanticLabel: 'Page',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    );
  }
}

void main() => runApp(
  const GlassApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `count`: How many pages there are.
- `index`: The current page, from 0.
- `onChanged`: Called with the page a finger or a key turns to; the dots only show pages when null.
- `background`: When the platter behind the dots shows.
- `color`: The colour of the dots of the other pages.
- `currentColor`: The colour of the current page's dot; white when null.
- `semanticLabel`: What a screen reader calls the dots, which it reads as their position ("2 of 5") and can turn up and down.

API: [GlassPageDots](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the dot controls, move to another position and activate it. Follow the page title to check which position opened.
- **Screen readers.** Inspect the page labels and selected state, then read the current page title.
- **Direction and type.** Switch to RTL to inspect the first and last dots. In larger type, compare the fixed marks with the page title.
