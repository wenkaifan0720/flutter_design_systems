# Section header in Studio

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/studio.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/studio.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/studio.md) for a break that needs no name.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Browse the agenda

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          StudioButton(
            Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `text`: Supplies the displayed text.
- `trailing`: An action at its end ("See all").
- `style`: Its style, over StudioThemeData.sectionHeaderStyle.

API: [StudioSectionHeader](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
