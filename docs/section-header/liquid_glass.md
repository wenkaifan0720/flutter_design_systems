# Section header in Liquid Glass

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/liquid_glass.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/liquid_glass.md) for a break that needs no name.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Browse the agenda

A header is the title of a section, above its card. Liquid Glass has none apart from a section.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: Text(tomorrow ? 'Tomorrow' : 'Today'),
                children: [
                  GlassListRow(
                    title: Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => tomorrow = !tomorrow),
                  child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `header`: A short title above the rows, in semibold grey; a screen reader hears it as a heading.
- `footer`: Words under the rows, in small grey.
- `children`: The rows.

API: [GlassListSection](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading takes no focus. An action beside it is a Tab stop.
- **Screen readers.** In most design systems it is read as a heading, so people can go from section to section.
- **Direction and type.** The heading is at the reading start and an action at the end.
