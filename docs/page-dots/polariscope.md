# Page indicator dots in Polariscope

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/polariscope.md) for a long list.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/polariscope.md) for steps that have names.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Browse three pages

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopePageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: BrowsePages()),
  ),
);
```

## Parameters

- `pageCount`: The number of pages.
- `page`: The current page, counted from 0.
- `onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.
- `pageLabel`: The name of a dot for a screen reader; such as "Slide 2 of 5" in the app's language when null.

API: [PolariscopePageDots](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopePageDots-class.html)

## Shared behaviour

- **Keyboard and focus.** Where the dots can be pressed, the keyboard reaches them and opens another page.
- **Screen readers.** The dots are read with the page that is open. Give the pages headings, so that a turn can be heard.
- **Direction and type.** The first dot stands at the reading start. Dots keep their size when the text grows.
