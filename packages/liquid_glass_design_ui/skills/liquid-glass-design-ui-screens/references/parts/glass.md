# Glass

## `Glass`

One pane, for a control of your own that floats over the page.

`Glass(…)`

- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `GlassShape shape = const GlassShape.capsule()`: Its outline.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `Color? tint`: A colour to dye the glass in, for what matters most on a screen.
- `GlassTouch? touch`: How it answers a finger; not at all when null.
- `bool shown = true`: Whether it is there.
- `Key? from`: The glass this one comes out of and goes back into, by its key: a `Glass`, a `GlassButton` or a `GlassButtonGroup`, looked up in this one's `GlassGroup`, however far away.
- `Object? union`: Glass of one union in its `GlassGroup` is drawn as one glass, as Apple's glassEffectUnion does: in the shape of the first of it, fitted over the box around all of it as SwiftUI fits a shape to a frame, so that a capsule, round glass too, spans it with round ends and other corners keep theirs.
- `ValueListenable<GlassTail?>? tail`: Its tail, if any, which comes out of its box.
- `Widget? child`: What is on the glass.

## `GlassGroup`

Lets panes near each other flow together.

`GlassGroup(…)`

- `double spacing = 8`: How near glass has to be to other glass, in points, to reach for it.
- `Widget? child`: The widget below this widget in the tree.

`GlassGroup.melting(…)`: Glass that turns into other glass: where pieces overlap, their outlines run into each other over `melt` points. Also takes `required double melt`. Without `spacing`.

## `GlassText`

Large, bold words or a clock of glass over a picture. Tabular figures in the text `style` keep the digits in place.

`GlassText(data, …)`

- `String data`: The text.
- `TextAlign? textAlign`: As on `Text`.
- `TextDirection? textDirection`: As on `Text`.
- `Locale? locale`: As on `Text`.
- `bool? softWrap`: As on `Text`.
- `TextOverflow? overflow`: As on `Text`, but `TextOverflow.fade` clips.
- `TextScaler? textScaler`: As on `Text`.
- `int? maxLines`: As on `Text`.
- `String? semanticsLabel`: As on `Text`.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `Color? tint`: A colour to dye the glass in.
- `GlassShapeChange? change`: How another text comes out of this one.
- `Duration? duration`: How long that takes.
- `Curve? curve`: Along which curve it changes; `Curves.easeInOut` when null.
- `double legibility = 1`: How far it keeps itself easy to read, from 0 to 1; see `GlassSilhouette.legibility`.
- `double? stroke`: About how wide its strokes are, as a share of the font size.

## `GlassSilhouette`

A symbol, logo or drawing of glass. Change `value` with the drawing to let play flow into pause.

`GlassSilhouette(…)`

- `Object? value`: What the `child` stands for.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `Color? tint`: A colour to dye the glass in.
- `GlassShapeChange? change`: How it goes over into another shape; `GlassShapeChange.flow` when null.
- `Duration? duration`: How long that takes.
- `Curve? curve`: Along which curve it changes; `Curves.easeInOut` when null.
- `double legibility = 1`: How far it keeps itself easy to read, from 0 to 1.
- `double stroke = .2`: About how wide its strokes are, as a share of its shorter side.
- `required Widget child`: What is made of glass.

## `GlassStyle`

How all glass of an app looks and moves.

`GlassStyle(…)`

- `GlassOptics optics = GlassOptics.standard`: How the glass lets the page through, frosts it, bends it and catches the light.
- `GlassFeel feel = GlassFeel.standard`: How the glass moves under a finger.

## `GlassAccent`

The app's own accent, for light and dark.

`GlassAccent(…)`

- `required Color light`: Its colour in light mode.
- `required Color dark`: Its colour in dark mode.
- `required Color highContrastLight`: Its colour in light mode for more contrast.
- `required Color highContrastDark`: Its colour in dark mode for more contrast.

`GlassAccent.from(…)`: An accent of one `color`, in light and dark mode as it is. Also takes `Color color`. Without `light`, `dark`, `highContrastLight`, `highContrastDark`.

## `GlassSettings`

Another style, or no glass at all, for a part of the app.

`GlassSettings(…)`

- `double? tintAmount`: How tinted the glass in it is, from -1 to 1, as `GlassScope.tintAmount` has it.
- `bool? glass`: Whether the parts in it are glass.
- `required Widget child`: Where the glass is.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

## `DefaultGlassTextTone`

Words and icons on glass in a first, second or third strength.

`DefaultGlassTextTone(…)`

- `required GlassTextTone tone`: The tone of the words.
- `double opacity = 1`: How much of the tone there is, from 0 (none: the words don't show) to 1.
- `required Widget child`: What holds the words.

## `GlassTextStyles`

Sizes, weights and line heights for words, a phone's or a computer's.

## `GlassUnfold`

A button that opens into glass with anything on it. `GlassUnfold.pane` is a pill that opens while the page stays in use.

`GlassUnfold(…)`

- `required bool open`: Whether the content is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to open it, after a tap on the glass or while a finger rests on it, and to close it, after a tap beside it.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `GlassShape shape = const GlassShape.capsule()`: The outline of the glass that is always there.
- `GlassShape openShape = const GlassShape.rounded(34)`: The outline of the glass that opens.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `GlassTouch? touch = const GlassTouch()`: How the glass that is always there answers a finger.
- `double margin = 14`: How far the open glass stays away from the sides of the overlay, inside the screen's safe area.
- `String? semanticLabel`: What a screen reader calls the button, and the open glass: a menu when it holds `GlassRows`.
- `required WidgetBuilder content`: What lies on the open glass.
- `required Widget child`: What lies on the glass that is always there.

`GlassUnfold.pane(…)`: Creates glass that opens into a larger pane while the page beside it stays in use, as a player at the bottom of a page: a pill with the title and a play button, and out of it the pane with all the controls.

## `RawHoldRegion`

What is held, slid and let go, as a button that records.

`RawHoldRegion(…)`

- `required VoidCallback onHoldStart`: Called once the finger has been down for `delay`.
- `ValueChanged<Offset>? onHoldUpdate`: Called as the finger moves, with the distance from where it went down.
- `required VoidCallback onHoldEnd`: Called when the finger is lifted.
- `required VoidCallback onHoldCancel`: Called in place of `onHoldEnd` when the hold is broken off: by Escape, by the system, which takes the finger away for a call, or because `enabled` has become false.
- `Duration delay = const Duration(milliseconds: 150)`: How long the finger is down before it counts as held.
- `bool enabled = true`: Whether it can be held.
- `required Widget child`: The control.

## Its pieces

`GlassFeel(…)`: How glass moves under a finger: how quickly what moves on it settles, how far it swings past its place, how far glass stretches and clings to glass near it, and how much it grows.

- `double rigidity = 1`: How quickly what moves on glass settles: its springs run this many times as fast as Apple's.
- `double bounciness = 1`: How far what moves on glass swings past its place: 0 never, 1 as Apple's, more a little further.
- `double stickiness = 1`: How far glass stretches after a finger, gives past its ends and flows into glass near it in a `GlassGroup`: 0 never, 1 as Apple's.
- `double growth = 1`: How much glass grows under a finger: 0 not at all, 1 as Apple's.

Has to be true: `rigidity > 0`; `bounciness >= 0`; `stickiness >= 0`; `growth >= 0`.

`GlassKind`: `regular`, `clear`

`GlassOptics(…)`: How glass lets the page through, frosts it, bends it and catches the light.

- `double clarity = 0`: How much of the page shows through glass that no words are read on, from -1 to 1: 1 as through a window, 0 as through Apple's glass, -1 hidden behind the glass's own tone.
- `double frost = 1`: How blurred the page behind is, from 0 to 2: 0 sharp, 1 as behind Apple's glass, 2 only its colours.
- `double thickness = 1`: How strongly the rim bends the page behind it, from 0 to 3: 0 not at all, 1 as Apple's glass does.
- `double rimLight = 1`: How bright the light along the rim is: 0 none, 1 as on Apple's glass.
- `double shadow = 1`: How dark its shadow is: 0 none, 1 as Apple's glass casts.
- `double milk = 0`: How milky the glass is, from 0 to 1: 0 as Apple's, 1 one even tone of its own, light in light mode and dark in dark mode, whatever lies behind.
- `double rimSoftness = 0`: How soft the light along the rim is, from 0 to 1: 0 a fine bright line, as on Apple's glass, 1 a soft glow without one.
- `double rimFilm = 0`: How strongly the colours of a thin film show in the light along the rim while the glass is touched or moves, from 0 (not at all) to 1.

Has to be true: `clarity >= -1 && clarity <= 1`; `frost >= 0 && frost <= 2`; `thickness >= 0 && thickness <= 3`; `rimLight >= 0`; `shadow >= 0`; `milk >= 0 && milk <= 1`; `rimSoftness >= 0 && rimSoftness <= 1`; `rimFilm >= 0 && rimFilm <= 1`.

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassShapeChange`: `flow`, `fade`, `none`

`GlassTail(side, at)`: What comes out of a `Glass` and points at the thing it belongs to, as on a popover.

- `AxisDirection side`: The side it comes out of, and the way it points.
- `double at = 0`: How far from the middle of its side it is: to the right, or down.

`GlassTextTone`: `primary`, `secondary`, `tertiary`

`GlassTouch(…)`: How glass answers a finger.

- `double growth = 1`: How much the glass, with what is on it, grows under a finger.
- `double stretch = 1`: How far it stretches after a finger that pulls at it.
- `double light = 1`: How brightly it lights up around the finger.

`GlassTouch.bar(…)`: Answers as a bar does that has controls on it.
