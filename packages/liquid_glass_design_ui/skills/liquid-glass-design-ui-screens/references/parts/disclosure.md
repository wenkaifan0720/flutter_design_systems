# Disclosure: `GlassDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`GlassPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`GlassDisclosure(…)`

- `required Widget title`: What it holds.
- `required List<Widget> children`: The rows that show while it is open.
- `bool initiallyExpanded = false`: Whether it starts open, while `controller` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when a person opens or shuts it.
- `ExpansibleController? controller`: Opens and shuts it from outside.
- `bool enabled = true`: Whether it can be used.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassListSection`](grouped-list.md).

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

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
```
