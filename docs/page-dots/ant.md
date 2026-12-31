# Page indicator dots in Ant Design

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/ant.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/ant.md) for steps that have names.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Browse three pages

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntPageIndicator(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `page`: The current page; the first is 0.
- `onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.
- `onPicture`: Whether it is over a picture.
- `pageLabel`: The name of a dot for a screen reader; such as "Page 2 of 5" in the app's language when null.

API: [AntPageIndicator](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPageIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
