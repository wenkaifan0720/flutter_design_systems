# Section header in Neumorphism

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/neumorphism.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/neumorphism.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/neumorphism.md) for a break that needs no name.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Browse the agenda

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `title`: The heading, usually a `Text`.
- `subtitle`: A second text at the end of the line, or below the title if there is no space.
- `trailing`: A widget at the end, such as a "See all" button, in place of the `subtitle`.
- `style`: The style; it overrides `NeumorphicThemeData.headingStyle`.

API: [NeumorphicSectionHeader](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading takes no focus. An action beside it is a Tab stop.
- **Screen readers.** In most design systems it is read as a heading, so people can go from section to section.
- **Direction and type.** The heading is at the reading start and an action at the end.
