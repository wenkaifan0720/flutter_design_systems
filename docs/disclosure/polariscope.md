# Disclosure in Polariscope

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/polariscope.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/polariscope.md) for a note that leaves the page as it is.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read pickup instructions

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: PolariscopeDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The heading, usually a `Text`.
- `child`: What it shows when open.
- `leading`: Before the heading: an icon.
- `trailing`: After the heading: a count, a status.
- `value`: Its value inside a `PolariscopeAccordion`.
- `expanded`: Whether it is open, for a caller that keeps it; null: it keeps its own.
- `initiallyExpanded`: Whether it starts open, when it keeps its own.
- `onExpansionChanged`: Called with whether it is open after a press.
- `enabled`: Whether the header takes presses.
- `maintainState`: Whether the body stays built while closed.

API: [PolariscopeDisclosure](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
