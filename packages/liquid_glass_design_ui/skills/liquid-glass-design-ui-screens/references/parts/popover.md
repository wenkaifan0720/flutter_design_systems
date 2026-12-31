# Popover: `GlassPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`GlassTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`GlassMenu`](menu.md) for a list of commands.
- [`showGlassAlert`](dialog.md) when the app needs an answer before anything else.

## How it is made

`GlassPopover(…)`

- `required bool open`: Whether it is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to close it, after a tap beside it, Escape or the system's back.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `GlassShape? shape`: The outline of the glass without its tail; corners of 34 when null, and of 20 with a Mac's sizes (`GlassSizes`).
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `double margin = 7`: How far it stays away from the sides of the overlay and from what covers those, such as a notch.
- `GlassPopoverPlace? place`: Your own function for where the popover goes.
- `GlassPopoverFeel feel = const GlassPopoverFeel()`: How it comes and goes.
- `String? semanticLabel`: The name for a screen reader.
- `required WidgetBuilder content`: The content of the popover.
- `required Widget child`: What it points at.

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

Used with it: [`GlassButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadSharingDetails extends StatefulWidget {
  const ReadSharingDetails({super.key});

  @override
  State<ReadSharingDetails> createState() => _ReadSharingDetailsState();
}

class _ReadSharingDetailsState extends State<ReadSharingDetails> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Sharing details',
    content: (_) => const Padding(
      padding: EdgeInsets.all(20),
      child: Text('Only invited people can read this file.'),
    ),
    child: GlassButton(
      onPressed: () => setState(() => open = true),
      expanded: open,
      child: const Text('Sharing details'),
    ),
  );
}
```
