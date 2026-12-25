# Disclosure: `FrostedDisclosure`

A disclosure lets readers open a short detail where they need it. Put enough information in the closed label for them to decide whether to expand it.

## How it is made

`FrostedDisclosure(…)`

- `required Widget title`: The main heading or row label.
- `required Widget child`: Supplies the contents of the component.
- `Widget? meta`: A quiet line under the title.
- `Widget? leading`: What stands before the title (a glyph).
- `bool initiallyExpanded = false`: Sets the initial open state for an uncontrolled disclosure.
- `bool? expanded`: Sets the open state when the caller controls the disclosure.
- `ValueChanged<bool>? onExpansionChanged`: Receives the updated open state.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Object? value`: Its name in a `FrostedAccordion`'s open set; null keeps its own state.
- `int? headingLevel`: The heading's level to a screen reader, 1 to 6, where the page's outline places it.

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
