# Section header in Retro Desktop

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/retro_desktop.md) for a name that comes with its rows.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/retro_desktop.md) for the title of the whole page.
- [Divider](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/retro_desktop.md) for a break that needs no name.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Browse the agenda

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopSectionHeader(Text(tomorrow ? 'Tomorrow' : 'Today')),
            const SizedBox(height: 12),
            Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(tomorrow ? 'Show today' : 'Show tomorrow'),
              onPressed: () => setState(() => tomorrow = !tomorrow),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: BrowseDays()),
  ),
);
```

## Parameters

- `title`: The heading displayed above the content.
- `subtitle`: Supporting text shown with the main content.
- `trailing`: Optional content after the main content in reading order.
- `leading`: Places a widget before the main label.

API: [RetroDesktopSectionHeader](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the day switch and activate it. The section title and its content are read together in document order.
- **Screen readers.** Read the day followed by its appointment. After switching days, check the new title in the same place.
- **Direction and type.** The heading follows the reading direction. Larger type shows how much room the title leaves for its content.
