# Disclosure in Fluent

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note that leaves the page as it is.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read pickup instructions

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Accordion(
        items: [
          Fluent2AccordionItem(
            value: 'pickup',
            title: 'Pickup instructions',
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `items`: The sections, in order.
- `multiple`: Whether several sections can be open at once.
- `collapsible`: Whether the last open section can be closed too.
- `expanded`: The values of the open sections; when null, the accordion remembers them itself.
- `initiallyExpanded`: The values of the sections that are open at first, without `expanded`.
- `onExpansionChanged`: Called with the value of the pressed section and whether it is now open.
- `size`: The size of the headers.
- `expandIconPosition`: Where the arrow is.

API: [Fluent2Accordion](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Accordion-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
