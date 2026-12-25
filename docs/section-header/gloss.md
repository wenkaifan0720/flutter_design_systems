# Section header in Gloss

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/gloss.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/gloss.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/gloss.md) for a break that needs no name.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Browse the agenda

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossSectionHeader(child: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `trailing`: Something at the end of the head.

API: [GlossSectionHeader](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
