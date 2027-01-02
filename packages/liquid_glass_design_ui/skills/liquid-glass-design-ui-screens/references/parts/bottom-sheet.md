# Bottom sheet: `GlassSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`GlassInspector`](side-sheet.md) for details beside the page on a wide window.
- [`GlassConfirmationDialog`](action-sheet.md) for a few commands on one item.
- [`showGlassAlert`](dialog.md) for a question that has to be answered.

## How it is made

`GlassSheet(…)`

- `required bool open`: Whether it is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to close it, after a tap beside it, when a finger has pulled it away, after Escape or the system's back.
- `Key? from`: The key of what it comes out of on the page: a `GlassButton` or a `GlassButtonGroup`, or a `GlassSource` round a card, a picture or a row.
- `GlassKind kind = GlassKind.regular`: What it is made of.
- `GlassShape? shape`: Its outline.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `GlassTouch? touch = const GlassTouch()`: How the glass answers a finger.
- `double margin = 8`: How far it stays away from the sides of the overlay.
- `Size cardSize = const Size(580, 660)`: The room it has in the middle of a screen that is wider.
- `Color? barrierColor`: What lies over the page under it.
- `Offset? anchorPoint`: On a folding screen held like a book, the sheet stands in the half nearest to this point; null uses the half where reading starts, as Apple's does.
- `String? semanticLabel`: The name for a screen reader.
- `List<double>? heights`: The heights the sheet can stop at: up to 1 as a fraction of the room on the screen, and from 40 in points.
- `double? height`: The one of `heights` it is at.
- `ValueChanged<double>? onHeightChanged`: Asks for another of `heights`, after a finger has let the sheet go near that, or its grabber was pressed.
- `double? undimmedUpTo`: Up to which of `heights` the page keeps its light and answers: it can be scrolled and pressed beside the sheet, the keyboard and a screen reader reach it, and only a pull or the app closes the sheet, not a tap beside it.
- `bool? dismissible`: Whether a tap beside it, a pull, Escape and the system's back ask to close it.
- `bool? grabber`: Whether a grabber shows at its top: a button that takes it to its next height, from the highest back to the lowest, and closes one of a single height.
- `bool? opaque`: Whether it is opaque at every height, or glass at every one.
- `bool grouped = false`: Whether the content is a grouped list of `GlassListSection`s, as in a form.
- `required WidgetBuilder content`: The content of the sheet.
- `required Widget child`: What is there before.

Has to be true: `undimmedUpTo == null || heights != null`; `height == null || heights != null`.

## Its pieces

`GlassKind`: `regular`, `clear`

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassTouch(…)`: How glass answers a finger.

- `double growth = 1`: How much the glass, with what is on it, grows under a finger.
- `double stretch = 1`: How far it stretches after a finger that pulls at it.
- `double light = 1`: How brightly it lights up around the finger.

`GlassTouch.bar(…)`: Answers as a bar does that has controls on it.

Used with it: [`GlassButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadDeliveryNote extends StatefulWidget {
  const ReadDeliveryNote({super.key});

  @override
  State<ReadDeliveryNote> createState() => _ReadDeliveryNoteState();
}

class _ReadDeliveryNoteState extends State<ReadDeliveryNote> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassSheet(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Delivery note',
    content: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Delivery note',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Text('Leave the parcel at the side door.'),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GlassButton(
              onPressed: () => setState(() => open = false),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    ),
    child: Center(
      child: GlassButton(
        onPressed: () => setState(() => open = true),
        child: const Text('Delivery note'),
      ),
    ),
  );
}
```
