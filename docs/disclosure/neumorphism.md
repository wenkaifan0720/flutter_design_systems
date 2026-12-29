# Disclosure in Neumorphism

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/neumorphism.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/neumorphism.md) for a note that leaves the page as it is.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read pickup instructions

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const NeumorphicDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `autofocus`: Whether the control takes focus when it first appears.
- `title`: The primary heading.
- `subtitle`: Supporting text displayed with the primary content.
- `child`: The content placed inside this component.
- `initiallyExpanded`: The initial open state when expanded is not controlled.
- `expanded`: The controlled open state, or null to keep local state.
- `onExpansionChanged`: Reports when the user requests a different open state.
- `enabled`: Whether the control accepts user interaction.
- `isFirst`: Whether this is the first row, without a preceding separator.
- `focusNode`: An optional externally owned focus node.

API: [NeumorphicDisclosure](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
