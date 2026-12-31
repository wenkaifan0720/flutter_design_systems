# Disclosure in Sketch

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/sketch.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/sketch.md) for a note that leaves the page as it is.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Read pickup instructions

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const SketchDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `child`: The content shown while it is open.
- `initiallyOpen`: Whether it is open at first.
- `onOpenChanged`: Called with the new state when it opens or closes.

API: [SketchDisclosure](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
