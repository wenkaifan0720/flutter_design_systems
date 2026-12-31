# Disclosure: `CyberdeckDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`CyberdeckAccordion`](accordion.md) for several of them in a row.
- [`CyberdeckPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`CyberdeckDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it opens.
- `bool initiallyExpanded = false`: Whether it is open at first, if you don't give `expanded`.
- `bool? expanded`: Whether it is open, if you keep the state yourself; null lets it keep its own.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is open now.
- `Object? value`: What identifies it in an accordion.
- `int? headingLevel`: The level of its heading for a screen reader, from 1 to 6.
- `String? semanticLabel`: The name for a screen reader; null reads the `title`.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CyberdeckDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
