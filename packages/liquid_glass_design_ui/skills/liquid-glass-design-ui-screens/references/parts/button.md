# Button: `GlassButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`GlassLink`](link.md) to take people to another page.
- [`GlassButton.round`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`GlassSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`GlassButton(…)`

- `required VoidCallback? onPressed`: What a tap, Enter or Space does.
- `VoidCallback? onLongPress`: What a long press does.
- `bool repeats = false`: Whether it does `onPressed` again and again while it is held, as SwiftUI's `buttonRepeatBehavior(.enabled)`: for steps through pages, frames or numbers.
- `GlassButtonSize size = GlassButtonSize.medium`: How large it is.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `GlassShape shape = const GlassShape.capsule()`: Its outline.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `Color? tint`: A colour to dye it in, for the one thing that matters most on a screen.
- `Color? color`: The colour of what is on it, while it is on; when null it goes by the glass and the `tint`.
- `bool shown = true`: Whether it is there: see `Glass.shown`.
- `Key? from`: The glass it comes out of and goes back into, by its key: see `Glass.from`.
- `Object? union`: The glass it is drawn as one with in its `GlassGroup`: see `Glass.union`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isDefaultAction = false`: Whether Return presses it wherever the keyboard is in the `GlassSheet` or `GlassPopover` it lies in, as the default button on a Mac and on an iPad with a keyboard.
- `String? semanticLabel`: What a screen reader calls it; the words on it when null.
- `bool? expanded`: Whether what it opens is open, for a screen reader (a button that shows more); null leaves it out.
- `Widget? icon`: Comes before the `child`.
- `required Widget child`: What is on it.

Has to be true: `!repeats || onLongPress == null`.

`GlassButton.round(…)`: Creates a round button with an `icon` on it. Also takes `double? diameter`. Needs `semanticLabel`, `icon`. Without `size`, `shape`, `child`.

`GlassButton.plain(…)`: Creates a button without glass, for signs and words inside a page, as a row's key at its end or "Show all" over a list: an `icon`, words (`child`) or both. Without `kind`, `shape`, `tint`, `shown`, `from`, `union`. Has to be true: `icon != null || child != null`.

`GlassButton.onGlass(…)`: Creates a button that lies on glass that is already there, as on a `Glass` of an app's own: an `icon`, words (`child`) or both, without glass of its own. Also takes `bool? selected`, `double? diameter`. Without `kind`, `shape`, `brightness`, `tint`, `shown`, `from`, `union`. Has to be true: `icon != null || child != null`; `diameter == null || child == null`; `size == null || child != null`.

## Its pieces

`GlassButtonSize(…)`: How large a `GlassButton` is, at the usual size of text.

- `required double text`: The size of its words.
- `required EdgeInsetsGeometry padding`: The room around what is on it.

`GlassKind`: `regular`, `clear`

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});

  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      GlassButton(
        tint: GlassScope.accentOf(context),
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      GlassButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```

## Hold a button

Hold Zoom in: the number goes up, slowly at first and then quicker. A short press changes it once.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class HoldToZoom extends StatefulWidget {
  const HoldToZoom({super.key});

  @override
  State<HoldToZoom> createState() => _HoldToZoomState();
}

class _HoldToZoomState extends State<HoldToZoom> {
  int zoom = 100;

  void change(int by) => setState(() => zoom += by);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            repeats: true,
            onPressed: zoom > 50 ? () => change(-5) : null,
            child: const Text('Zoom out'),
          ),
          GlassButton(
            repeats: true,
            onPressed: zoom < 200 ? () => change(5) : null,
            child: const Text('Zoom in'),
          ),
        ],
      ),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
