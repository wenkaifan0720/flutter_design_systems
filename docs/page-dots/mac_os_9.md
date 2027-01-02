# Page indicator dots in Mac OS 9

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/mac_os_9.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/mac_os_9.md) for steps that have names.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Browse three pages

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9PageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: How many pages there are.
- `page`: The open page; the first is 0.
- `onPageChanged`: Called with the page whose dot is pressed.
- `pageLabel`: What a screen reader calls a page; "Page 1 of 3" without it.

API: [MacOs9PageDots](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9PageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot is at the reading start. Dots keep their size when the text grows.
