# Disclosure in Art Deco

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/lacquer.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md) for a note that leaves the page as it is.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read pickup instructions

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const LacquerDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: Its heading.
- `child`: What it holds.
- `subtitle`: A line under the heading.
- `expanded`: Whether it is open, when the caller keeps it; null: it keeps its own.
- `initiallyExpanded`: Whether it starts open when it keeps its own.
- `onExpansionChanged`: It opened (true) or closed.

API: [LacquerDisclosure](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
