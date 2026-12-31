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

- `title`: The title.
- `child`: What it opens.
- `leading`: What is before the title.
- `trailing`: What is after the title, before the arrow.
- `value`: What identifies it in an accordion.
- `expanded`: Whether it is open, if you keep the state yourself; null lets it keep its own.
- `initiallyExpanded`: Whether it is open at first, if you don't give `expanded`.
- `onExpansionChanged`: Called with whether it is open now.
- `enabled`: Whether it can be used.
- `maintainState`: Whether what it opens keeps its state while it is closed.
- `headingLevel`: The level of its heading for a screen reader, from 1 to 6; null for none.
- `style`: Its style, over `HyperThemeData.disclosureStyle`: the background of the row, the text, the icons, the corners, the space inside, the smallest size and the mouse cursor.

API: [HyperDisclosure](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
