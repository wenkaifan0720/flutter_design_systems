# Disclosure in Retro Desktop

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/retro_desktop.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note that leaves the page as it is.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read pickup instructions

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: const RetroDesktopDisclosure(
          title: Text('Pickup instructions'),
          child: Text('Collect your parcel at the front desk.'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The heading.
- `subtitle`: The text below the heading.
- `child`: What opens.
- `initiallyExpanded`: Whether it is open at first, if you don't give `expanded`.
- `expanded`: Whether it is open, if you keep the state yourself; null lets it keep its own.
- `onExpansionChanged`: Called when it opens or closes.
- `style`: Its style, over the theme's.
- `enabled`: Whether it can be used.

API: [RetroDesktopDisclosure](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
