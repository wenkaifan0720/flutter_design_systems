# Popover: `Fluent2Popover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`Fluent2Menu`](menu.md) for a list of commands.
- [`Fluent2Dialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`Fluent2Popover(…)`

- `required String semanticLabel`: The name of the panel for a screen reader.
- `required Widget Function(BuildContext, void Function()) trigger`: Builds the button.
- `required Widget content`: The content.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button it opens on; the other side when there is no space.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which edges line up with the button.
- `double width = 288`: The width; less in a narrow window.
- `Fluent2FlyoutAppearance appearance = Fluent2FlyoutAppearance.neutral`: The colours: normal, the brand colour, or dark on light and light on dark.
- `Fluent2FlyoutSize size = Fluent2FlyoutSize.medium`: The space around the content.
- `bool openOnHover = false`: Whether it opens by hovering, by keyboard focus or by a long press, instead of a press.
- `Duration mouseLeaveDelay = const Duration(milliseconds: 500)`: How long it stays open after the pointer has left, with `openOnHover`.

## Its pieces

`Fluent2FlyoutAppearance`: `neutral`, `brand`, `inverted`

`Fluent2FlyoutSize`: `small`, `medium`, `large`

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`Fluent2Button`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Popover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        Fluent2Button(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}
```
