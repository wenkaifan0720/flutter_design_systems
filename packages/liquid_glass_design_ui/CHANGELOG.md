## 0.1.2

- `GlassTabBar.rail` in a place that makes it higher than what it holds, as along a whole window, has a card's corners. With up to three
  tabs its ends were far too round there. `shape` gives a rail another outline.
- Where a tab lies at an end of a `GlassTabBar.rail`, the glass is round about it, with the same room all the way round. With two or three
  tabs and nothing above or under them, the mark of the chosen tab ran into the glass's edge.
- Glass under a finger or a mouse's click brightens and goes back evenly. It turned lighter in one frame, stayed so for half a second and
  dropped back. `GlassTouch.lingers`, which said how long, does nothing any more and is deprecated.
- Words on glass of a tint that lets light through, such as an accent at 16 percent, are black or white by the glass it makes: on tab bars,
  buttons, button groups and chips. They were white on pale glass.
- A tab bar of an opaque tint marks its chosen tab in every colour. On the system's blue, and on others where white reads on no lighter step
  of the colour, there was no mark; it is a darker step now.

## 0.1.1

- `GlassTabBar.rail`: tabs one under another, upright at the side of a tablet's or a desktop's window, with an app's mark above them and a
  button at their foot. Its lens goes up and down the tabs as the bar's goes along them, and presses against the ends. Its chosen name and
  icon read at 4.5:1 on what lies under them, over a photo too.
- `GlassTabBar` and `GlassTabBar.strip` take a `tint` as the rail does: the names white, or black on a light colour, and the chosen tab
  on a lighter step of the colour.
- A mouse's press on a tab bar or a strip of tabs raises the lens at once, as a finger's does, on every platform. On a desktop a click on a
  segmented control still moves its choice without one.
- The mouse shows the hand over everything that answers a click, menu rows included, and the arrow over what is off. A slider's knob shows an
  open hand, and a closed one while it is dragged.
- `GlassHeatmap`: the names under its colour key no longer run together at large text; the two ends are always named.
- `GlassSheet` with `grouped: true`: on a wide screen it has the grouped page's grey at its full height. In the dark it was faintly green.
- In a browser, words in a font that arrives after the first frame, such as Japanese, are whole: segments and tabs were too narrow for them, and
  charts kept empty boxes in their place.
- Tabs and segments may come and go at any time. A `GlassTabBar.strip` failed where a tab was added and chosen at once, and tab bars and
  `GlassSegmentedControl` where the one under a finger was taken away.

## 0.1.0

- First release: a glass surface for Flutter that bends, scatters and lights the page behind it, and the parts of a whole app on it.
- The material: `Glass`, regular and clear, light, dark or tinted, and `GlassGroup` for panes that flow together and part.
- `GlassApp`, or `GlassHost` in an app of your own, with an accent of your own (`GlassAccent`).
- Controls, bars, navigation, dialogs, menus, fields, pickers, progress, lists, tables, charts and toasts. The documentation site shows
  every part.
- Every part works with a finger, a pointer, the keyboard and a screen reader, right to left and at large text sizes, and follows Reduce
  Transparency, Increase Contrast and Reduce Motion.
- Tested on iPhone and iPad simulators and in Chrome. It also builds for Android and macOS, where it has not been tested on devices yet;
  Windows and Linux are untested. In a browser, build with `--wasm`: without it glass is a plain fill.
