# Disclosure: `FrostedDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`FrostedAccordion`](accordion.md) for several of them in a row.
- [`FrostedPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`FrostedDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What opens.
- `Widget? meta`: The text below the title.
- `Widget? leading`: What is before the title, such as an icon.
- `bool initiallyExpanded = false`: Whether it is open at first, when your app doesn't keep the state.
- `bool? expanded`: Whether it is open, when your app keeps the state.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state at every press.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `Object? value`: What it is recognised by in a `FrostedAccordion`; null keeps its own state.
- `int? headingLevel`: The level of the heading for a screen reader, from 1 to 6.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const FrostedDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
