# Disclosure: `BrutalDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`BrutalAccordion`](accordion.md) for several of them in a row.
- [`BrutalPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`BrutalDisclosure(…)`

- `required Widget title`: The heading.
- `required Widget child`: The content that is shown when it is open.
- `Widget? subtitle`: A second line below the heading, in the colour of secondary text.
- `bool? expanded`: Whether it is open; null keeps its own state.
- `bool initiallyExpanded = false`: Whether it is open at first, when it keeps its own state.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state on a tap.
- `Object? value`: The value of this one in a `BrutalAccordion`; null keeps its own state there.
- `int? headingLevel`: The level of the heading for a screen reader, 1 to 6.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const BrutalDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
