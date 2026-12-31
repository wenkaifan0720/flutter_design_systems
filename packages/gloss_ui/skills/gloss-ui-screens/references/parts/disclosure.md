# Disclosure: `GlossDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`GlossAccordion`](accordion.md) for several of them in a row.
- [`GlossPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`GlossDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: The content, shown while it is open.
- `Widget? subtitle`: A line under the title.
- `bool? expanded`: Whether it is open; null keeps the state inside.
- `bool initiallyExpanded = false`: Whether it is open at first, while `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is now open.
- `Object? value`: Its value in a `GlossAccordion`.
- `int? headingLevel`: The title's heading level for a screen reader, 1 to 6.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const GlossDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
