# Section header in Material 3 Expressive

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/material_expressive.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material_expressive.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/material_expressive.md) for a break that needs no name.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Browse the agenda

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `label`: The heading.
- `trailing`: Something at the end, such as a button "See all".

API: [ExpressiveSectionHeader](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading takes no focus. An action beside it is a Tab stop.
- **Screen readers.** In most design systems it is read as a heading, so people can go from section to section.
- **Direction and type.** The heading is at the reading start and an action at the end.
