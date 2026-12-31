# Disclosure: `AntCollapse`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`AntPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`AntCollapse<T>(…)`

- `required List<AntCollapsePanel<T>> panels`: The panels.
- `Set<T>? expanded`: The values of the open ones; when null, it keeps them itself.
- `Set<T> initiallyExpanded = const {}`: The values of those that are open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values that should be open when a title is pressed.
- `bool accordion = false`: Whether opening one closes the others.
- `bool bordered = true`: Whether it has a border, and a white background behind open content.
- `bool ghost = false`: Whether it has no background and no lines.
- `bool arrowAtEnd = false`: Whether the arrow is at the end of the title, as it always is on a phone.
- `AntSize size = AntSize.middle`: The size on a desktop.
- `int? headingLevel`: The heading level of the titles, for a screen reader.

## Its pieces

`AntCollapsePanel<T>(…)`: A panel of an `AntCollapse`.

- `required T value`: The value it stands for in `AntCollapse.expanded`.
- `required Widget title`: The title.
- `required Widget child`: The content.
- `Widget? extra`: A widget at the end of the title, which can have its own button.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` keeps its state while it is hidden.

`AntSize`: `small`, `middle`, `large`

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: AntCollapse<String>(
        ghost: true,
        panels: [
          AntCollapsePanel(
            value: 'pickup',
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```
