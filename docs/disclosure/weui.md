# Disclosure in WeUI

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/weui.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/weui.md) for a note that leaves the page as it is.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read pickup instructions

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: WeListGroup(
        children: [
          WeDisclosure(
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: The content.
- `leading`: What is before the title, such as an icon.
- `trailing`: What is after the title, before the arrow.
- `value`: The value of the row in a `WeAccordion`.
- `expanded`: Whether it is open; when null, it keeps this itself.
- `initiallyExpanded`: Whether it is open at first, when `expanded` is null.
- `onExpansionChanged`: Called with the new value when it is opened or closed.
- `enabled`: Whether it can be used.
- `maintainState`: Whether the content keeps its state while it is closed.
- `headingLevel`: The heading level of the title for a screen reader, from 1 to 6; null for a heading without one.

API: [WeDisclosure](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
