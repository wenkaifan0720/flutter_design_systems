# Disclosure: `ComicDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ComicAccordion`](accordion.md) for several of them in a row.
- [`ComicPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ComicDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `bool? expanded`: Whether it is open; when null, it keeps this itself.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when the user opens or closes it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Object? value`: Its value in a `ComicAccordion`.
- `int? headingLevel`: The title's heading level for a screen reader, 1 to 6.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ComicDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
