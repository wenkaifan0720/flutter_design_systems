# Disclosure: `ApplianceDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ApplianceAccordion`](accordion.md) for several of them in a row.
- [`AppliancePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ApplianceDisclosure(…)`

- `required Widget title`: The title of the row.
- `required Widget child`: What shows when it is open.
- `Widget? subtitle`: A second line under the title.
- `bool? open`: Whether it is open; null keeps the state inside.
- `ValueChanged<bool>? onChanged`: Called with true when it opens and false when it closes.
- `bool initiallyOpen = false`: Whether it is open at first, when `open` is null.
- `Object? value`: What stands for it in an `ApplianceAccordion`; null for one on its own.
- `int? headingLevel`: The level of its title as a heading for a screen reader, from 1 to 6.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ApplianceDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
