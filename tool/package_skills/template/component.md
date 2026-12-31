# Making a component of your own in {{name}}

For what is pressed, dragged or opened and is missing in [parts.md](parts.md). What only shows figures is painted:
[drawing.md](drawing.md). Take the first of these that does:

1. **A part of {{package}} with other settings**: its style, shape, colour, padding, or a builder that it takes.
2. **Parts put together** in a row, a column or a stack.
3. **The package's own surface** with your content on it. This page is mostly about that.
4. **A surface of your own**, painted as [drawing.md](drawing.md) says. Rare: first look for what 3 can't do.

{{component}}

## How it behaves

The behaviour comes from ui_core (`flutter pub add ui_core`): keys, focus, screen readers and the hand of a mouse.

```dart
import 'package:ui_core/ui_core.dart';
```

| It is | Take |
| --- | --- |
| pressed | `RawButton`: its `builder:` gets the states to draw. An icon alone needs `semanticLabel:` |
| on or off | `RawButton` with `semanticSelected:` |
| dragged to a value | `RawSlider`; over a scale, `RawDialPicker` |
| opened until a press beside it | `RawPopover` |
| opened in its place | `expanded:` on the `RawButton` that opens it. What is closed takes no finger and no key, and isn't read |
| held | `RawHoldRegion` round the button |

- **One button in another** can't be reached with the keyboard. A pill that opens and has a play button on it is a row of
  two buttons on one surface, each as high as the pill.
- **What opens** takes the focus, and gives it back when it closes. Escape closes it, and so does a press beside it, unless it
  stays while the page is used.
- **What is held** has a second way, for the keyboard, a screen reader and a tired hand: a press starts it, another press
  ends it, and a button cancels it.
- **A key of your own**, such as Escape, is caught with `CallbackShortcuts`. A bare `Focus` is one more stop for Tab, and
  nothing shows that the keyboard is there.
- **Heights are the least**, `minHeight:` of `BoxConstraints`, so that text at 200 % has room. Text
  that can be long goes into a `Flexible`.
- **From right to left** all is mirrored: `EdgeInsetsDirectional`, `AlignmentDirectional`, and "slide to the start" is to
  the right.
- **Room for a finger**: 44 wide and high, also where less is drawn: `RawTapTargetPadding` round it.

## One, whole

{{whole}}

## See whether it belongs

Put it on a page beside three parts of {{package}} and draw that page at 402 and 1280 wide, in light and dark, as
[assets/screens_test.dart](../assets/screens_test.dart) does, which loads what a drawing needs. Hold it
(`tester.startGesture`, then `tester.pump` for 300 ms), reach it with Tab, open it, and stop half-way. It belongs when:

- [ ] nobody could tell which of the four is yours: the same height, corners, distances and strength of the words;
- [ ] every word and every icon can be read, over the dark and the bright parts of a picture too, in light and in dark;
- [ ] held and focused it changes as the three do, and in nothing else;
- [ ] it goes back the way it came, also when it is pressed again half-way;
- [ ] closed, nothing of what was open is left to be seen, and open, nothing of what was closed;
- [ ] Tab reaches every button on it once, and none on what is closed.
