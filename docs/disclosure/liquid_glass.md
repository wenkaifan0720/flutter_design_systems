# Disclosure in Liquid Glass

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note that leaves the page as it is.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read pickup instructions

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          const GlassListSection(
            children: [
              GlassDisclosure(
                title: Text('Pickup instructions'),
                children: [
                  GlassListRow(
                    title: Text('Collect your parcel at the front desk.'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: What it holds.
- `children`: The rows that show while it is open.
- `initiallyExpanded`: Whether it starts open, while `controller` is null.
- `onExpansionChanged`: Called with the new state when a person opens or shuts it.
- `controller`: Opens and shuts it from outside.
- `enabled`: Whether it can be used.

API: [GlassDisclosure](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
