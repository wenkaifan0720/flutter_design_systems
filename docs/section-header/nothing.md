# Section header in Nothing OS

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/nothing.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/nothing.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/nothing.md) for a break that needs no name.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Browse the agenda

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `title`: The name of the section.
- `trailing`: What stands at the end of the line: a number, a small button.

API: [NothingSectionHeader](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
