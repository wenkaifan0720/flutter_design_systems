# Disclosure in HyperOS

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hyper.md) for a note that leaves the page as it is.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read pickup instructions

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: HyperListGroup(
        children: [
          HyperDisclosure(
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The heading, usually a `Text`.
- `child`: The content that shows when it is open.
- `leading`: An icon before the heading.
- `trailing`: A count or a status after the heading.
- `value`: Identifies the section inside a `HyperAccordion`.
- `expanded`: Whether it is open, when your code keeps that. Null lets the disclosure keep it.
- `initiallyExpanded`: Whether it is open at first.
- `onExpansionChanged`: Called with true when it opens and false when it closes.
- `enabled`: Whether the heading can be pressed.
- `maintainState`: Whether the content keeps its state while it is closed.
- `headingLevel`: The level of the heading for a screen reader, from 1 to 6.
- `style`: The feel for this row: `press` is how dark it gets under a finger. Its text style, icon and padding can change too.

API: [HyperDisclosure](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
