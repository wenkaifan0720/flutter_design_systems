## 5.1.2

- `StreamlineListTile.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The title broke inside its word, and the
  value ran off the row. A row with room for both looks as it did. Asks for ui_core ^3.12.0.
- A key's legend that ends in an ellipsis keeps the accents of its capitals (É, Ü). Its line cut them off.

## 5.1.1

- `StreamlineFloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.0

- `StreamlineListTile`: a control at the row's end (a "more" key) keeps a node of its own, so Tab, a screen reader and,
  on the web, the browser's focus reach it apart from the row. It was merged into the row's node: Tab stopped on it
  while a screen reader and the browser stayed on the row.
- `StreamlineChatBubble` sets its sender's name and its time on the plaque text's edge; set 6 in, they stood 11 short of
  its words.
- `StreamlineTab.badge`: a count or lamp after a tab's name on its key, so it reads as that tab's rather than the whole
  bank's; a screen reader hears it after the tab's name.
- `StreamlineIcons.image` and `StreamlineIcons.document`: a picture (a frame round a sun over hills) and a page of text,
  for a file that is a photo or a document where `StreamlineIcons.file` would say only "a file".
- `StreamlineButton`: a key's ends narrow from 22 to 10 (a small key's 16 to 8) before its legend takes a second line,
  so "REMOVE FILE" keeps one line in half a phone's dialog.
- `StreamlineButton`: by day a key that takes no press sinks its legend toward its face (7:1 to 2.7:1 for a primary
  key), so it reads as unavailable as it does by night.
- `StreamlineListTile`: the chosen row latches fully in and takes the accent's tint, 1.4:1 off the rows round it by day
  and by night (was 1.1:1). Its subtitle takes the ink there, as the title does: the soft ink read 3.96:1 on the tint by
  day.
- `StreamlineDialog.maxWidth` (440 by default): a dialog that shows a picture or a wide form takes more; the window
  still bounds it.
- `StreamlineBadge`: a count keeps its own 22 high disc in a row taller than it, rather than stretching to the row's
  height.
- `StreamlineFileUpload.dragging`: an app that takes drops sets it while a file is over the plate, and the lamp in its
  corner, where an error's jewel stands, lights.
- `StreamlineFileUpload`: while a file is over it, the whole well answers: its rim takes the lamp's light as a focused
  part's does and the lamp pools in its face, beside the corner lamp, which alone was too small to see during a drag.
- `StreamlineScaffold`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the bar's
  title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding, out of
  line with the title.

## 5.0.0

Streamline joins the family's numbering: streamline_ui goes from 0.2.0 to 5.0.0, the major every look of the family
takes, so a Streamline app moves with the others from here on, and a change that breaks one waits for the family's next
major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `StreamlineSegmented` to `StreamlineSegmentedButton`. The old name stays,
deprecated, until the family's next major. Then:

- **Controls take a finger's reach, at Streamline's own size.** Streamline declares its tap targets round the app
  (`StreamlineTheme.tapTargets`, which `StreamlineHost` puts there): 36 by 36 for a finger, the height of its small
  button and its chips, and 24 by 24 for a pointer, unless the app puts its own `RawTapTargetScope` round it
  (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A chip's and a tag's delete key and a carousel's lamps take
  the floor; the lamps keep their spacing and stand a target apart, and a control drawn at least that size keeps its
  size and spacing. A layout that counted on a control's old size (a row of fixed height, a stack placed by hand) may
  need the room now. A typed date or time field's parts stay drawn touching, so a typed time reads as a picked one
  ("10:00"): a part is as wide as its figures, and a tap off the parts starts typing at the first empty one.

### Fixed

- A page row's gap (…) is printed in cream on its dark bank; it was engraved in the plate's dark ink, which could not be
  read there by day.
### Coming in 5.0.x

- A tap anywhere on a typed date or time field reaches its nearest part, so each part takes a finger's reach while the
  parts stay drawn touching.

## 0.2.0

- `StreamlineSeat` is public: a card, a dialog or a bar tells the parts inside it that they sit in seats cut in its
  enamel (`StreamlineSeat.maybeOf(context)`, `seated`), null on the page. An app's own enamel container wraps its
  content in a `StreamlineSeat`, and the parts inside sit in seats as on a card.
- Sitting in the seat is a choice, `StreamlineMerge`: `separate` keeps a part's own chrome bezel on any surface. Choose
  it with a `StreamlineMergeScope` over a subtree or one part, or by kind in `StreamlineThemeData.merges`
  (`StreamlineMerges`). The nearest choice wins. Words and marks keep the enamel's ink either way, for their contrast.
  Every default is as in 0.1.1, and nothing draws differently.

## 0.1.1

- On the web, an app no longer freezes for seconds as it starts. The renderer compiled about a hundred and fifty
  programs after the first frame, for the parts' shapes, gradients and shadows; they are drawn through one now, which
  the first frame waits for. They look the same, and nothing changes on the other platforms.

## 0.1.0

- First release: Streamline Chrome, controls in 1930s-50s streamline chrome. Polished bezels, vitreous enamel panels
  and cast catalin keys lit from behind by one warm lamp; cream and silver by day, navy and brass by the Space night.
- Keys travel into their bezels under a press and spring back on release; chrome shows one soft reflection under a
  mouse pointer, only while it hovers; keyboard focus lights the gap round the part with the lamp. Every state reads in
  greyscale, and colour changes ease.
- Painted on the canvas: no frames at rest, and a hover repaints only its own part. Light falls from the top start
  corner and mirrors in right-to-left apps.
- `StreamlineEffects` presets from `vivid` to `plain` (mirror, satin or brushed chrome), and
  `StreamlineThemeData.from` for a palette of your own.
- Set in Jost, with Noto Kufi Arabic for Arabic, Persian and Urdu: a geometric Kufi at Jost's weights whose lines are
  as tall as Jost's, so a key or a field holds its height in any of them.
