# Section header in Frosted Glass

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/frosted.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/frosted.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/frosted.md) for a break that needs no name.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Browse the agenda

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `title`: The main heading or row label.
- `aside`: Places supporting text alongside the heading.
- `trailing`: Places content at the reading end.

API: [FrostedSectionHeader](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
