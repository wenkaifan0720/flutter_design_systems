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

- `title`: The title.
- `child`: What it shows when it is open.
- `leading`: What is before the title, such as an icon.
- `trailing`: Something at the end of the title, such as a count or a status.
- `value`: Its value in a `PolariscopeAccordion`, different for each row.
- `expanded`: Whether it is open; when null, it keeps this itself.
- `initiallyExpanded`: Whether it is open at first, when `expanded` is null.
- `onExpansionChanged`: Called when it opens or closes.
- `enabled`: Whether it can be opened and closed.
- `maintainState`: Whether `child` keeps its state while it is hidden.

API: [PolariscopeDisclosure](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
