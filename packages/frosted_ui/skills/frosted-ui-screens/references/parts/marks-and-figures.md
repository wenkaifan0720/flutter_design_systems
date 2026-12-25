# Marks and figures

## `FrostedCardHeader`

A pane's title, with a note or a small control at its end.

`FrostedCardHeader(title, …)`

- `Widget title`: The head's words.
- `Widget? trailing`: What stands at the head's end.

## `FrostedMonogram`

A name's initials on a tinted square, before a row.

`FrostedMonogram(name, …)`

- `String name`: Whose monogram it is: the merchant's or the payer's name.
- `FrostedHue? hue`: The hue it is set in; null is the quiet mark on the tint.
- `FrostedMarkSize size = FrostedMarkSize.regular`: How large it stands.
- `String? label`: What a screen reader says; null leaves it out as decoration.

## `FrostedIconMark`

An icon on a tinted square, before a row.

`FrostedIconMark(icon, …)`

- `Widget icon`: The glyph, from the Lucide set.
- `FrostedHue? hue`: The hue it is set in; null is the mark on the tint.
- `FrostedMarkSize size = FrostedMarkSize.regular`: How large it stands.
- `bool quiet = false`: The plain token: the tint, the tertiary text colour, no hairline.
- `String? label`: What a screen reader says; null leaves it out as decoration.

## `FrostedHueDot`

A dot in a category's colour.

`FrostedHueDot(color)`

- `Color color`: The dot's colour.

## `FrostedAmount`

Money in a row or a column, green with a plus when it comes in.

`FrostedAmount(amount, …)`

- `num amount`: The amount in dollars; negative is money out.
- `bool signed = true`: Whether the amount carries its direction (a plus and the green for money in, a minus for money out).
- `FrostedAmountSize size = FrostedAmountSize.regular`: How large the figure stands.
- `bool cents = true`: Whether the cents are shown; false rounds to whole dollars.
- `Color? color`: The dollars' colour; null takes the page text colour.
- `TextAlign? textAlign`: Where the line sits in its space; null is the end (`text-align: right`).

## `FrostedMoney`

The one large sum of a page; leave FrostedSpacing.s8 between it and a line under it.

`FrostedMoney(amount, …)`

- `num amount`: The amount in dollars; negative is money out (or owed).
- `FrostedMoneyFlow flow = FrostedMoneyFlow.balance`: Which way the money moved: inflow sets the figure in the green.
- `FrostedMoneySize size = FrostedMoneySize.large`: How large the figure stands.
- `bool sign = false`: Whether a positive amount carries its plus (and the green).
- `bool cents = true`: Whether the cents are shown; false rounds to whole dollars.
- `bool fit = true`: Whether a figure wider than its space shrinks to fit it.
- `Color? color`: The dollars' colour; null takes the flow's text colour.
- `bool unsigned = false`: Whether a negative amount drops its minus (a card's balance owed is printed as what is owed).
- `bool tabular = false`: Whether the digits are set at one width (a figure that rolls).

## `FrostedStats`

Two or three small figures together in a pane, each a FrostedFigure.

`FrostedStats(…)`

- `required List<FrostedFigure> children`: The figures, in order.
- `FrostedStatVariant variant = FrostedStatVariant.lines`: How they stand.

## `FrostedPercent`

A percentage as a figure.

`FrostedPercent(percent, …)`

- `int percent`: The whole percentage.
- `FrostedPercentSize size = FrostedPercentSize.regular`: How large the figure stands.
- `Color? color`: The figure's colour; null takes the size's text colour.

## `FrostedTrack`

One bar cut into parts of a whole.

`FrostedTrack(…)`

- `required List<FrostedBand> bands`: The bands, start to end.
- `FrostedTrackSize size = FrostedTrackSize.large`: How tall the track is.
- `double? pace`: Where the pace tick stands, as a fraction of the bands' whole; null draws none.
- `String? paceLabel`: The pace's caption under the track, its end before the tick.
- `Widget? scaleStart`: The caption at the scale's start.
- `Widget? scaleEnd`: The caption at the scale's end.
- `double scaleGap = FrostedChromeMetrics.frostedScaleGap`: The space between the track and its scale: 10, 8 in Activity's flow.
- `String? label`: What a screen reader says; the named bands and their shares when null.

## Its pieces

`FrostedAmountSize`: `extraSmall`, `small`, `regular`, `large`, `extraLarge`

`FrostedBand(weight, …)`

- `num weight`: The amount the band stands for; its share of the track's width.
- `FrostedHue? hue`: The band's hue; the prism's when none (a left or kept band needs none).
- `FrostedBandVariant variant = FrostedBandVariant.hue`: What the band is made of.
- `String? name`: What the band is called, for the track's semantics.
- `Widget? label`: Words laid inside the band: a `FrostedSegmentLabel`.

`FrostedFigure(amount, …)`

- `num amount`: The amount in dollars.
- `required Widget caption`: The text over the figure.
- `bool signed = false`: Whether the figure carries its direction.
- `bool cents = true`: Whether the cents are shown.
- `Widget? note`: A second caption under the figure.
- `FrostedMoneyFlow flow = FrostedMoneyFlow.balance`: Which way the money moved: inflow sets the figure in the green.
- `Widget? value`: Any figure in the amount's place.

`FrostedHue(…)`

- `required Color a`: The first stop of the hue's marks.
- `required Color b`: The second stop of the hue's marks.
- `required Color foreground`: The hue's text colour for words and figures on its tint.
- `required Color foregroundDeep`: The deeper text colour for labels set on the marks themselves.
- `required Color tint`: The hue's fill.
- `required Color tintSolid`: The hue's small solid: a monogram, a token, a legend dot.
- `required Color edge`: The hue's hairline.
- `Color? foregroundQuiet`: A share's figures on the hue's pane, quieter than `foreground`.
- `Color? foregroundNote`: A note or a due day on the hue's pane.

`FrostedHue.turned(…)`: A hue of the spectrum turned to `degrees` on the wheel, at Frosted's pastel lightness, for a record that names no spectrum: its marks at 74% and 72% lightness fifteen degrees apart, its text colour at 36% (80% when `dark`), its deep text colour (on the marks themselves, a share's plate) at 24%. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

`FrostedMarkSize`: `small`, `regular`, `large`

`FrostedMoneyFlow`: `balance`, `outflow`, `inflow`, `transfer`

`FrostedMoneySize`: `extraLarge`, `large`, `regular`, `small`

`FrostedPercentSize`: `regular`, `small`

`FrostedStatVariant`: `lines`, `columns`, `cells`

`FrostedTrackSize`: `large`, `small`, `extraSmall`
