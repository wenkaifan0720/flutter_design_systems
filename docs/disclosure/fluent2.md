# Disclosure in Fluent 2

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note that leaves the page as it is.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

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
- `multiple`: Whether more than one section may be open.
- `collapsible`: Whether the open section may be shut again (with none open after).
- `expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `initiallyExpanded`: The sections open at first, by value.
- `onExpansionChanged`: Told the section pressed and whether it is now open.
- `size`: Selects the size of the component.
- `expandIconPosition`: Places the expansion indicator at the start or end.

API: [Fluent2Accordion](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Accordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
