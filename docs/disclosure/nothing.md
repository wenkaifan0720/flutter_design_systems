# Disclosure in Nothing OS

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/nothing.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/nothing.md) for a note that leaves the page as it is.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read pickup instructions

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: NothingDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The heading, usually a `Text`.
- `child`: The content that shows when it is open.
- `leading`: An icon before the heading.
- `trailing`: A count or a status after the heading.
- `value`: Identifies the section inside a `NothingAccordion`.
- `expanded`: Whether it is open, when your code keeps that. Null lets the disclosure keep it.
- `initiallyExpanded`: Whether it is open at first.
- `onExpansionChanged`: Called with true when it opens and false when it closes.
- `enabled`: Whether the heading can be pressed.
- `maintainState`: Whether the content keeps its state while it is closed.
- `headingLevel`: The level of the heading for a screen reader, from 1 to 6.

API: [NothingDisclosure](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
