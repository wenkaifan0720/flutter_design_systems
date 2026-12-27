# Disclosure in Frosted Glass

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/frosted.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/frosted.md) for a note that leaves the page as it is.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read pickup instructions

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const FrostedDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The main heading or row label.
- `child`: Supplies the contents of the component.
- `initiallyExpanded`: Sets the initial open state for an uncontrolled disclosure.
- `expanded`: Sets the open state when the caller controls the disclosure.
- `onExpansionChanged`: Receives the updated open state.

API: [FrostedDisclosure](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
