# Hover card: `Fluent2Popover`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a few words about a control.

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

Used with it: [`Fluent2Link`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2Popover(
        semanticLabel: 'Mara Chen',
        openOnHover: true,
        trigger: (_, toggle) => Fluent2Link(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
        content: const Text('Design lead in Toronto.'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
