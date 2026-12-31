# Disclosure: `Fluent2Accordion`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note that leaves the page as it is.

## How it is made

`Fluent2Accordion(…)`

- `required List<Fluent2AccordionItem> items`: The sections, in order.
- `bool multiple = false`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed too.
- `Set<Object>? expanded`: The values of the open sections; when null, the accordion remembers them itself.
- `Set<Object> initiallyExpanded = const <Object>{}`: The values of the sections that are open at first, without `expanded`.
- `void Function(Object, bool)? onExpansionChanged`: Called with the value of the pressed section and whether it is now open.
- `Fluent2AccordionSize size = Fluent2AccordionSize.medium`: The size of the headers.
- `Fluent2ExpandIconPosition expandIconPosition = Fluent2ExpandIconPosition.start`: Where the arrow is.
- `int? headingLevel`: The heading level of the titles for a screen reader, from 1 to 6; none when null.

Has to be true: `headingLevel == null || (headingLevel >= 1 && headingLevel <= 6)`.

## Its pieces

`Fluent2AccordionItem(…)`: A section of a `Fluent2Accordion`.

- `Widget? titleWidget`: Shown instead of `title`, which still names it for a screen reader.
- `required Object value`: The value that identifies the section.
- `required String title`: The title.
- `required Widget child`: The content, shown while the section is open.
- `Widget? icon`: An icon before `title`.
- `bool enabled = true`: Whether it can be opened and closed.

`Fluent2AccordionSize`: `small`, `medium`, `large`, `extraLarge`

`Fluent2ExpandIconPosition`: `start`, `end`

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Accordion(
        items: [
          Fluent2AccordionItem(
            value: 'pickup',
            title: 'Pickup instructions',
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```
