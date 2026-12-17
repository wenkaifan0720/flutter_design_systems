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
