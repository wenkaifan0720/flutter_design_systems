# Section header in Pixel

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/pixel_art.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/pixel_art.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/pixel_art.md) for a break that needs no name.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Browse the agenda

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const PixelGapY(6),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `text`: The heading, such as a `Text`.
- `trailing`: Something at the end, such as a count or a button.
- `ruled`: Whether it has a dotted line under it.

API: [PixelSectionHeader](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading takes no focus. An action beside it is a Tab stop.
- **Screen readers.** In most design systems it is read as a heading, so people can go from section to section.
- **Direction and type.** The heading is at the reading start and an action at the end.
