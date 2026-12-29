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

- `title`: The row's words.
- `child`: What it opens.
- `leading`: What stands before the words.
- `trailing`: What stands after them, before the arrow.
- `value`: What the accordion round it calls it.
- `expanded`: Whether it is open; its own state when null.
- `initiallyExpanded`: Whether it is open at first, while it keeps its own state.
- `onExpansionChanged`: Called with whether it opens or closes.
- `enabled`: Whether it can be used.
- `maintainState`: Whether what it opens keeps its state while it is closed.
- `headingLevel`: The level of the heading its row is, from 1 to 6; none is said when null.

API: [WeDisclosure](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
