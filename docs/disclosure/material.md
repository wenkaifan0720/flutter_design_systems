# Disclosure in Material (Flutter)

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material.md) for a note that leaves the page as it is.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read pickup instructions

```dart
import 'package:material_ui/material_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 440,
    child: SingleChildScrollView(
      child: ExpansionTile(
        title: Text('Pickup instructions'),
        expandedAlignment: AlignmentDirectional.centerStart,
        childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [Text('Collect your parcel at the front desk.')],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ReadPickup())),
  ),
);
```

## Parameters

- `title`: The row's heading; a tap on it opens and closes the section.
- `children`: The content shown while it is open.
- `initiallyExpanded`: Whether it starts open.
- `onExpansionChanged`: Called with whether it is now open.
- `controller`: Opens and closes it from code.
- `childrenPadding`: The space around the content.

API: [ExpansionTile](https://pub.dev/documentation/material_ui/latest/material_ui/ExpansionTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
