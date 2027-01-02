# Making a component of your own in Liquid Glass

For what is pressed, dragged or opened and is missing in [parts.md](parts.md). What only shows figures is painted:
[drawing.md](drawing.md). Take the first of these that does:

1. **A part of liquid_glass_design_ui with other settings**: its style, shape, colour, padding, or a builder that it takes.
2. **Parts put together** in a row, a column or a stack.
3. **The package's own surface** with your content on it. This page is mostly about that.
4. **A surface of your own**, painted as [drawing.md](drawing.md) says. Rare: first look for what 3 can't do.

## What it is made of

`Glass` is the surface. Clip nothing, blur nothing and put no shadow round it: it brings its own.

| | A phone | A computer |
| --- | --- | --- |
| A pill, a row of tools, a round button | 48 high | 36 high |
| A button on a pane | 36, a finger reaches 44 | 28 |
| The main `GlassButton.onGlass` on an open pane | `diameter: 72` | `diameter: 48` |
| A `GlassButton.onGlass` beside it | `diameter: 48` | `diameter: 32` |
| An open pane | `GlassShape.rounded(34)`, padding 24 | `GlassShape.rounded(20)`, padding 16 |
| Between two panes | 12 | 12 |
| To the edges of the screen, the bottom too | 20 | 20 |

`GlassDevice.of(context)` says which: it goes by the device, not by the window's width. In a wide window what floats
keeps to the edge of the content it belongs to, not to the edge of the window. At the bottom of a page it lies in a
`SafeArea` with `minimum: const EdgeInsets.all(20)`; only over a `GlassTabBar` it lies higher, 12 above that. A `GlassList`
leaves no room at its sides and none between its children: give it `GlassListSection.marginOf(context)` in its `padding:`,
and 12 below each picture. The bubbles of a chat need the same.

- **Shape**: `GlassShape.capsule()` for one line, `GlassShape.rounded(…)` for more. A pane is as wide as what is on it: its
  `Row` has `MainAxisSize.min` and what may be long lies in a `Flexible`, not in an `Expanded`. A picture on a pane is cut
  with `GlassClipRSuperellipse`.
- **Words**: `GlassTextStyles.of(context)` has the sizes. Give no colour: words and icons take it from the pane, and an icon
  its size from its button. What is read second goes into a `DefaultGlassTextTone` with `GlassTextTone.secondary`.
- **A button on a pane** is a `GlassButton.onGlass`, with `selected:` where it can be chosen. Glass never lies on glass. Only
  the one button that finishes something is filled, because a word alone on glass looks like a label: a `GlassButton` with a
  `tint:` in a `GlassSettings` with `glass: false`, which takes its glass away.
- **A round button by itself** is a `GlassButton.round`, with `diameter: 48` beside a pill.
- **Colour**: `tint:` of a `GlassButton` or a `Glass`, for one thing on the screen: `GlassScope.accentOf(context)`, or red
  for what records or deletes, `0xFFFF383C`, and `0xFFFF4245` where `MediaQuery.platformBrightnessOf(context)` is dark.
- **Over a photograph, a film or a map**: `GlassKind.regular` keeps words readable over anything. `GlassKind.clear` is for
  large signs alone, on a `Glass` with `brightness: Brightness.dark`. A `GlassNavigationBar` over a picture that doesn't
  scroll has `scrollEdge: false`, so that no band lies on the picture, and over a dark one `brightness: Brightness.dark`.

## How a pane is put together

A small title in a corner and three small signs in the middle look like something unfinished. On an open pane:

1. **One thing leads**, at the top and at the start: a picture (72, on a computer 48) with the title beside it, or the title
   alone. The title is `title3` with `FontWeight.w600`, and under it one line in `subheadline`, secondary. The button that
   closes is at the end of this row.
2. **What is set** goes over the whole width: a `GlassSlider`, with `showThumb: false` for a place in a song or a film. Its
   figures lie in the same row, before and behind it, in `footnote`, secondary.
3. **What is pressed** is the last row, over the whole width: `MainAxisAlignment.spaceEvenly`, the main button in the middle
   and half as large again as those beside it. Its icon grows with the `diameter:` of the `GlassButton.onGlass`: give no
   `Icon` a `size:`, here and in a `GlassSwap`.

Between the rows 16, on a computer 12. No row is empty but for one small sign, and no more than four rows. The closed pill
says what is there (a small picture and the title) and has the one button that is needed most. A pill with two lines, as
words over a progress line, is higher than one with one: 12 above and below them, on a computer 8.

## How it answers

`GlassButton`, `GlassUnfold.pane` and `GlassButtonGroup` do all of it: they shade under a mouse, light up and stretch under a
finger, show the keyboard's ring and go pale when they are off. Add no scale, no shadow, no line and no grey disc. On a
`Glass` of your own, `touch: const GlassTouch()` does it, for one that is a control. A card with buttons on it has none: the
buttons answer, not the card.

While something works, a `GlassSpinner` takes the place of the icon, the words stay, and it can't be pressed.

## Which kind

- **A pill that opens into something that stays** while the page is used, as a player: `GlassUnfold.pane`. Its `child:` is
  the pill's row with `GlassButton.onGlass`es, one of which sets `open:`; its `content:` is the open pane. A picture in the
  pill is the `icon:` of the button that opens it, so that a press on it opens too: 28, on a computer 20, and as far from the
  pill's end as from its top.
- **A button that opens until a press beside it**: `GlassUnfold`. For commands it is a `GlassMenu`, for words a
  `GlassPopover`.
- **A button that opens into tools**, of which one stays chosen: in a `GlassGroup`, a `Stack` of a `GlassButton.round` with a
  `key:` and `shown: !open`, and a `GlassButtonGroup` with `from:` that key, `shown: open` and `place: GlassBarPlace.bottom`.
  Its last `GlassBarItem` closes it. Commands that close it at once are a `GlassFab`.
- **A button that is held**, to record or to talk: a `RawHoldRegion`, which comes with the package, round a
  `GlassButton.round` that is red all the time. A hold is no press: `onPressed:` isn't called after it. What `onHoldUpdate:`
  gets counts towards the end of the line in every language: slid towards the start, its `dx` is below 0. Both lie in a
  `GlassGroup` with `spacing: 0`, in a `Row` with `spacing: 12` and `MainAxisAlignment.end`, which ends where the page's
  content ends: first a `Glass` in a `Flexible`, with `from:` the button's key and `shown:` while it records, then the
  button. The `Glass` is as high as the button and as wide as the `Row` on it, `MainAxisSize.min`: a `GlassButton.onGlass`
  that cancels, the time, `GlassSoundBars.recording` with the level, 64 wide, and "Slide to cancel" in `subheadline`,
  secondary, 14 before the end of the pane, which fades as the finger nears the point where it cancels. The button doesn't
  follow the finger: it stretches by itself. Who uses a keyboard or a screen reader can't hold: for them `onPressed:` starts,
  and the next press sends. So while it records the button shows a send icon, and its `semanticLabel:` says so. The button
  that cancels, and Escape, end the recording at once, and nothing is sent. The time comes from a `Ticker` (`createTicker`,
  with `SingleTickerProviderStateMixin`), which tells how long it has run: ticks of a `Timer`, added up, fall behind.
- **Buttons in a row on one pane**: a `GlassButtonGroup` with a `GlassBarItem` for each, `selected:` for what is on. Its
  `kind:` stays regular: on clear glass small icons get lost in what is behind them. It is as wide as its buttons. On a
  picture it lies 12 from the edges, on a computer 8.
- **A scrubber or a dial**: `GlassSlider` or `GlassRulerPicker` on a pane.
- **A card over a photograph or a map**: a `Glass` without `touch:`.
- **A clock or a sign over a photograph** can itself be glass. Use `GlassText` for large, bold figures and `GlassSilhouette`
  for a drawing. Put them in one `GlassGroup` so that they turn light or dark together. Keep small words plain.

You are free in the shape, the size, the tint, in how many panes flow together (`GlassGroup`, and `union:` of a `Glass`) and,
with `GlassSettings`, in how much the glass bends and frosts (`GlassOptics`). A pane has one radius for all corners.

## How it moves

- **A `Glass` that comes and goes** is always built, and gets `shown:`. While it isn't shown, no finger, key or screen reader
  finds it, but it keeps its room: put what turns into each other in a `Stack`.
- **Out of other glass**: both lie in one `GlassGroup`, and the `Glass` that comes has `from:` the key of the other. Where
  that one stays, set `spacing: 0` on the group: otherwise the two flow into each other as the held one grows.
- **One icon turns into another**, play into pause: `GlassSwap.symbol`.
- **What a pane says changes, and its size with it**: the `child:` of the `Glass` is a `GlassSwap`, with `value:` the state
  and `style: GlassSwapStyle.blur`. The old blurs away, the new clears, and the glass goes over to its size.
  `GlassShape.rounded(34)`, on a computer 20, is a capsule by itself while the pane is low.
- Never an `AnimatedSize` or a `FadeTransition` round glass: the first cuts it into a box on its way. No `if` round glass
  that comes or goes.

## Foreign here

- Glass under what is read or scrolled. It is for what floats over the content and controls it.
- Glass on glass, a line round it, a gradient or a shine painted on it, a shadow of your own.
- Two tinted panes on one screen.
- More than ten panes on one screen: a phone's browser no longer keeps up. The tools of a dock share one.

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

A price that floats over a map, on a pill with two buttons: the price opens into a card, the heart keeps the place.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The price of a place, on a pill over a map, with a heart that keeps it.
/// The price opens into a card with the button that books it, while the map
/// can still be moved.
class FloatingPrice extends StatefulWidget {
  const FloatingPrice({
    super.key,
    required this.place,
    required this.price,
    required this.photo,
    required this.isKept,
    required this.onKept,
    required this.onBook,
    this.isBooking = false,
  });

  final String place, price;
  final ImageProvider photo;
  final bool isKept, isBooking;
  final ValueChanged<bool> onKept;
  final VoidCallback? onBook; // null: booked out

  @override
  State<FloatingPrice> createState() => _FloatingPriceState();
}

class _FloatingPriceState extends State<FloatingPrice> {
  bool _open = false;

  void _show(bool open) => setState(() => _open = open);

  @override
  Widget build(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop;
    final full = widget.onBook == null;
    return GlassUnfold.pane(
      open: _open,
      onOpenChanged: _show,
      margin: 20,
      semanticLabel: widget.place,
      content: _card,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: desk ? 36 : 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: GlassButton.onGlass(
                  onPressed: full ? null : () => _show(true),
                  expanded: _open,
                  child: Text(full ? 'Booked out' : widget.price),
                ),
              ),
              GlassButton.onGlass(
                onPressed: () => widget.onKept(!widget.isKept),
                selected: widget.isKept,
                semanticLabel: 'Keep',
                icon: const Icon(LucideIcons.heart),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop;
    final text = GlassTextStyles.of(context);
    final gap = desk ? 12.0 : 16.0, photo = desk ? 48.0 : 72.0;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desk ? 320 : 400),
      child: Padding(
        padding: EdgeInsets.all(desk ? 16 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Row(
              spacing: gap,
              children: [
                GlassClipRSuperellipse(
                  borderRadius: BorderRadius.circular(desk ? 10 : 16),
                  child: Image(
                    image: widget.photo,
                    width: photo,
                    height: photo,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.place,
                        style: text.title3.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      DefaultGlassTextTone(
                        tone: GlassTextTone.secondary,
                        child: Text(widget.price, style: text.subheadline),
                      ),
                    ],
                  ),
                ),
                GlassButton.onGlass(
                  onPressed: () => _show(false),
                  semanticLabel: 'Close',
                  icon: const Icon(LucideIcons.x),
                ),
              ],
            ),
            GlassSettings(
              glass: false,
              child: GlassButton(
                size: GlassButtonSize.large,
                tint: GlassScope.accentOf(context),
                onPressed: widget.isBooking ? null : widget.onBook,
                icon: widget.isBooking ? const GlassSpinner() : null,
                child: const Text('Book'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## See whether it belongs

Put it on a page beside three parts of liquid_glass_design_ui and draw that page at 402 and 1280 wide, in light and dark, as
[assets/screens_test.dart](../assets/screens_test.dart) does, which loads what a drawing needs. Hold it
(`tester.startGesture`, then `tester.pump` for 300 ms), reach it with Tab, open it, and stop half-way. It belongs when:

- [ ] nobody could tell which of the four is yours: the same height, corners, distances and strength of the words;
- [ ] every word and every icon can be read, over the dark and the bright parts of a picture too, in light and in dark;
- [ ] held and focused it changes as the three do, and in nothing else;
- [ ] it goes back the way it came, also when it is pressed again half-way;
- [ ] closed, nothing of what was open is left to be seen, and open, nothing of what was closed;
- [ ] Tab reaches every button on it once, and none on what is closed.
