# Page indicator dots in IBM Carbon

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/carbon.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md) for steps that have names.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Browse three pages

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: How many pages.
- `page`: The current page, from 0.
- `onPageChanged`: A page chosen; null: the dots only show.
- `style`: Overrides, over `CarbonThemeData.pageDotsStyle`, for each dot's state (selected for the current page, hovered, pressed, focused): its fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`; a circle of its own), `RawStyle.shadows`, its size (`RawStyle.fixedSize`, at least `RawStyle.minimumSize`, at most `RawStyle.maximumSize`; 8, the current 12, of its own), the spring it grows on (`RawStyle.motion`) and its pointer (`RawStyle.mouseCursor`).

API: [CarbonPageDots](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonPageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
