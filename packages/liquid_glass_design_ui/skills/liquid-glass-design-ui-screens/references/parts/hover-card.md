# Hover card: `GlassHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`GlassTooltip`](tooltip.md) for a few words about a control.
- [`GlassPopover`](popover.md) for something people open with a press.

## How it is made

`GlassHoverCard(…)`

- `required WidgetBuilder content`: The content of the card.
- `required Widget child`: The text of the link, in semibold.
- `VoidCallback? onPressed`: What following the link does; nothing when null.
- `Duration openDelay = const Duration(milliseconds: 500)`: How long a pointer rests on the link before the card comes; then `feel`'s `GlassPopoverFeel.delay` passes before it moves.
- `Duration closeDelay = const Duration(milliseconds: 300)`: How long after the pointer has left the link and the card the card goes; then `feel`'s `GlassPopoverFeel.closeDelay` passes before it moves.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `GlassShape? shape`: The outline of the glass without its tail; as a `GlassPopover`'s when null.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `double margin = 7`: How far the card stays away from the sides of the overlay and from what covers those, such as a notch.
- `GlassPopoverFeel feel = const GlassPopoverFeel()`: How the card comes and goes.
- `String? semanticLabel`: What a screen reader calls the card.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

`GlassPopoverFeel(…)`: How a `GlassPopover` comes and goes: how long after it is asked it sets off, and the spring it moves by then, given by its duration and its bounce.

- `Duration delay = const Duration(milliseconds: 18)`: How long after it is asked to open it sets off.
- `Duration duration = const Duration(milliseconds: 345)`: How long it takes to open, as a spring's duration.
- `double bounce = .2`: How far it swings past its size at rest as it opens, from 0 for not at all.
- `Duration closeDelay = const Duration(milliseconds: 42)`: How long after it is asked to close it sets off.
- `Duration closeDuration = const Duration(milliseconds: 380)`: How long it takes to close, as a spring's duration.
- `double closeBounce = .157`: How much it bounces as it closes.

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassHoverCard(
        semanticLabel: 'Mara Chen',
        content: (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Design lead in Toronto.'),
        ),
        onPressed: () => setState(() => showProfile = !showProfile),
        child: const Text('Mara Chen'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
