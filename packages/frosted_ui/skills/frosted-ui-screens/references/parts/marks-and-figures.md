# Marks and figures

## `FrostedCardHeader`

A pane's title, with a note or a small control at its end.

`FrostedCardHeader(title, …)`

- `Widget title`: The title.
- `Widget? trailing`: What is at the end.

## `FrostedMonogram`

A name's initials on a tinted square, before a row.

`FrostedMonogram(name, …)`

- `String name`: The name.
- `FrostedHue? hue`: The colour; null is grey.
- `FrostedMarkSize size = FrostedMarkSize.regular`: Its size.
- `String? label`: What a screen reader reads; null for nothing.

## `FrostedIconMark`

An icon on a tinted square, before a row.

`FrostedIconMark(icon, …)`

- `Widget icon`: The icon.
- `FrostedHue? hue`: The colour; null is grey.
- `FrostedMarkSize size = FrostedMarkSize.regular`: Its size.
- `bool quiet = false`: Whether it is grey, without a border.
- `String? label`: What a screen reader reads; null for nothing.

## `FrostedHueDot`

A dot in a category's colour.

`FrostedHueDot(color)`

- `Color color`: The colour.

## `FrostedAmount`

Money in a row or a column, green with a plus when it comes in.

`FrostedAmount(amount, …)`

- `num amount`: The amount in dollars.
- `bool signed = true`: Whether it shows with a plus or a minus which way the money moved.
- `FrostedAmountSize size = FrostedAmountSize.regular`: Its size.
- `bool cents = true`: Whether it has cents; false rounds to dollars.
- `Color? color`: The colour of the dollars; null uses the text colour.
- `TextAlign? textAlign`: The alignment; null is at the end.

## `FrostedMoney`

The one large sum of a page; leave FrostedSpacing.s8 between it and a line under it.

`FrostedMoney(amount, …)`

- `num amount`: The amount in dollars.
- `FrostedMoneyFlow flow = FrostedMoneyFlow.balance`: Which way the money moved.
- `FrostedMoneySize size = FrostedMoneySize.large`: Its size.
- `bool sign = false`: Whether a positive amount has a plus and is green.
- `bool cents = true`: Whether it has cents; false rounds to dollars.
- `bool fit = true`: Whether it becomes smaller when it doesn't fit.
- `Color? color`: The colour of the number; null uses that of the `flow`.
- `bool unsigned = false`: Whether a negative amount has no minus, as for a balance that is owed.
- `bool tabular = false`: Whether all digits have the same width, as for a number that changes.

## `FrostedStats`

Two or three small figures together in a pane, each a FrostedFigure.

`FrostedStats(…)`

- `required List<FrostedFigure> children`: The statistics.
- `FrostedStatVariant variant = FrostedStatVariant.lines`: The layout.

## `FrostedPercent`

A percentage as a figure.

`FrostedPercent(percent, …)`

- `int percent`: The percentage.
- `FrostedPercentSize size = FrostedPercentSize.regular`: Its size.
- `Color? color`: The colour; null uses that of the size.

## `FrostedTrack`

One bar cut into parts of a whole.

`FrostedTrack(…)`

- `required List<FrostedBand> bands`: The segments, from the start.
- `FrostedTrackSize size = FrostedTrackSize.large`: Its height.
- `double? pace`: Where the mark for the expected value is, as a share of the whole; null for none.
- `String? paceLabel`: The label of that mark.
- `Widget? scaleStart`: The label at the start, below the bar.
- `Widget? scaleEnd`: The label at the end, below the bar.
- `double scaleGap = FrostedChromeMetrics.frostedScaleGap`: The space between the bar and its labels.
- `String? label`: What a screen reader reads; null reads the names with their shares.
- `bool legend = false`: Whether the names and values are below the bar.
- `String Function(double)? formatValue`: Writes the value of a segment, as "84.2 GB", for the legend and a screen reader; null uses its share.
- `ValueChanged<int?>? onActiveBandChanged`: Called with the index of the highlighted segment, or null for none, as to show its value elsewhere.

## Its pieces

`FrostedAmountSize`: `extraSmall`, `small`, `regular`, `large`, `extraLarge`

`FrostedBand(weight, …)`: A segment of a `FrostedTrack`, as wide as its `weight` compared with the others.

- `num weight`: The amount that it stands for.
- `FrostedHue? hue`: Its colour; null uses the default.
- `FrostedBandVariant variant = FrostedBandVariant.hue`: Its kind.
- `String? name`: Its name, for the legend and a screen reader.
- `Widget? label`: What is inside it, usually a `FrostedSegmentLabel`.

`FrostedFigure(amount, …)`: A statistic: a `caption` with an `amount`, or with any other number as `value`, and perhaps a `note`.

- `num amount`: The amount in dollars.
- `required Widget caption`: The label.
- `bool signed = false`: Whether it shows with a plus or a minus which way the money moved.
- `bool cents = true`: Whether it has cents.
- `Widget? note`: The text below the number.
- `FrostedMoneyFlow flow = FrostedMoneyFlow.balance`: Which way the money moved.
- `Widget? value`: Another number instead of the amount.

`FrostedHue`: The colours of one hue, for a category or a series in a chart: a gradient of two colours (`a` and `b`), text colours that can be read on it, and pale backgrounds. The theme has them: `context.frostedTheme.hue(i)`.

`FrostedMarkSize`: `small`, `regular`, `large`

`FrostedMoneyFlow`: `balance`, `outflow`, `inflow`, `transfer`

`FrostedMoneySize`: `extraLarge`, `large`, `regular`, `small`

`FrostedPercentSize`: `regular`, `small`

`FrostedStatVariant`: `lines`, `columns`, `cells`

`FrostedTrackSize`: `large`, `small`, `extraSmall`
