# Disclosure in Claymorphism

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/clay.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/clay.md) for a note that leaves the page as it is.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Read pickup instructions

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ClayDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: Its title.
- `child`: What it holds.
- `subtitle`: A line under the title.
- `expanded`: Whether it is open, when the caller keeps it; null: it keeps its own.
- `initiallyExpanded`: Whether it starts open, when it keeps its own.
- `onExpansionChanged`: It opened (true) or closed.
- `style`: This disclosure's own style, over ClayThemeData.disclosureStyle: `backgroundColor` the card.

API: [ClayDisclosure](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
