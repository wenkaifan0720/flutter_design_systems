# Section header in WeUI

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/weui.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/weui.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/weui.md) for a break that needs no name.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Browse the agenda

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 8),
          WeListGroup(
            children: [
              WeListTile(
                title: Text(tomorrow ? 'Walk' : 'Workshop'),
                trailing: Text(tomorrow ? '10 am' : '2 pm'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: WeButton(
              onPressed: () => setState(() => tomorrow = !tomorrow),
              child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `title`: The section's name.
- `trailing`: What stands at its end.

API: [WeSectionHeader](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
