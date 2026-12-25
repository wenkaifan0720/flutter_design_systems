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

- `title`: The heading displayed above the content.
- `subtitle`: Supporting text shown with the main content.
- `child`: The widget displayed inside this part.
- `initiallyExpanded`: Whether the disclosure starts expanded when uncontrolled.
- `expanded`: The controlled disclosure state, or null to manage it internally.
- `onExpansionChanged`: Reports a request to expand or collapse the disclosure.
- `style`: Overrides the component’s themed appearance for this instance.
- `enabled`: Whether the part accepts user interaction.

API: [RetroDesktopDisclosure](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
