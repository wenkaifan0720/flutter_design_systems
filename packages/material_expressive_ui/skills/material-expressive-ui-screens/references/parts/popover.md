# Popover: `ExpressivePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ExpressiveTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ExpressiveMenu`](menu.md) for a list of commands.
- [`ExpressiveDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ExpressivePopover(…)`

- `required WidgetBuilder content`: Builds the content.
- `Widget? child`: What the popover opens from.
- `Widget Function(BuildContext, ExpressiveMenuController)? builder`: Builds the button, which opens the popover with `popover.toggle`.
- `ExpressiveMenuTrigger trigger = ExpressiveMenuTrigger.tap`: What opens the popover from `child`.
- `ExpressiveMenuPosition position = ExpressiveMenuPosition.below`: Where the popover opens.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(ExpressiveSpacing.s16)`: The space around the content.
- `String? label`: The name for a screen reader.
- `ExpressiveMenuController? controller`: Opens and closes the popover; null creates one.

Has to be true: `(child == null) != (builder == null)`.

## Its pieces

`ExpressiveMenuController()`: Opens and closes an `ExpressiveMenu` or an `ExpressivePopover`.

`ExpressiveMenuPosition`: `below`, `above`, `start`, `end`

`ExpressiveMenuTrigger`: `tap`, `longPress`

Used with it: [`ExpressiveFilledButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressivePopover(
    label: 'Sharing details',
    builder: (_, popover) => ExpressiveFilledButton(
      onPressed: popover.toggle,
      child: Text('Sharing details'),
    ),
    content: (_) => const Text('Only invited people can read this file.'),
  );
}
```
