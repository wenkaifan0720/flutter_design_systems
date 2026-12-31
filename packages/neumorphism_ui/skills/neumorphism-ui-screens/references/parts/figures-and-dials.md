# Figures and dials

## `NeumorphicFigure`

The one large number of a card.

`NeumorphicFigure(…)`

- `required Widget value`: The number, usually a `Text`.
- `Widget? unit`: The unit after the number, such as "kWh".
- `Widget? delta`: How much the number has changed, as a text below it.
- `Widget? icon`: An icon before `delta`.

## `NeumorphicStats`

A few small figures, each in a well.

`NeumorphicStats(items, …)`

- `List<NeumorphicStat> items`: The numbers, in order.
- `double gap = 10`: The space between them.
- `double side = 14`: The space at the sides of each number.

Has to be true: `gap >= 0`; `side >= 0`.

## `NeumorphicDial`

The knob a page is about: something is set on it.

`NeumorphicDial(…)`

- `required double value`: The value that is set, and the ends of the scale.
- `double min = 0`: The value that is set, and the ends of the scale.
- `double max = 100`: The value that is set, and the ends of the scale.
- `double? now`: The current value, as a long line on the scale; null shows none.
- `double? step`: The distance between two lines of the scale, and between two of its numbers.
- `double? major`: The distance between two lines of the scale, and between two of its numbers.
- `String? label`: A short text above the number, such as "Heating".
- `Widget? labelIcon`: An icon beside the label.
- `required String figure`: The number in the middle, as a text.
- `String? sub`: A short text below the number.
- `String? caption`: A text below the dial, such as what it will do and when, and a second one below that.
- `String? captionDetail`: A text below the dial, such as what it will do and when, and a second one below that.
- `VoidCallback? onDecrease`: Called when the button for less is pressed; null disables it.
- `VoidCallback? onIncrease`: Called when the button for more is pressed; null disables it.
- `bool compact = false`: Whether it is small on a phone, with its text beside it.

## `NeumorphicSpanDial`

The same dial, counting time.

`NeumorphicSpanDial(…)`

- `required String start`: The start as a text, such as "09:00".
- `required String end`: The end as a text, such as "10:30".
- `required double elapsed`: How much is over, and how much there is in all, in minutes or in another unit.
- `required double total`: How much is over, and how much there is in all, in minutes or in another unit.
- `String? tag`: A short text above the number, such as the current time.
- `required String figure`: The number in the middle, as a text.
- `String? unit`: The text below the number, such as "min left".
- `String? title`: What the time is for, and a second text, below the dial.
- `String? note`: What the time is for, and a second text, below the dial.
- `Widget? noteMark`: A mark before `note`.
- `bool compact = false`: Whether it is small on a phone, with its text beside it.

## `NeumorphicMiniDial`

The small dial, to show or set one value beside others.

`NeumorphicMiniDial(…)`

- `required double value`: The value.
- `double min = 0`: The smallest value of the scale.
- `double max = 100`: The largest value of the scale.
- `double? now`: A second value to mark on the scale, such as the current one; null marks none.
- `required String figure`: The text in the middle.
- `bool live = false`: Whether it has the accent colour, for something that is on.
- `double size = 104`: The width and height.

Has to be true: `min < max`; `size > 0`.

## `NeumorphicColumnBars`

A few periods as bars in a well, the current one in the accent.

`NeumorphicColumnBars(…)`

- `required List<double> values`: The values, one for each column.
- `List<String> labels = const []`: The labels of the columns.
- `int? now`: The index of the current column; null marks none.
- `double? forecast`: The value that the current column is expected to reach; null shows none.
- `String? nowLabel`: The label of the current column in the legend; null says "Now".
- `String? forecastLabel`: The label of the forecast in the legend; null says "Forecast".
- `String Function(double)? format`: Writes a value; null writes the number in the user's language.
- `String? semanticLabel`: The name for a screen reader, which also says what the values are.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null says which column is the current one, with its forecast.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

Has to be true: `(now ?? 0) >= 0`.

## `NeumorphicShareBars`

How a total splits, a bar for each part.

`NeumorphicShareBars(…)`

- `required List<NeumorphicShare> rows`: The rows, in order.
- `String? title`: The title.
- `String? semanticLabel`: The name for a screen reader; null uses the `title`.
- `String? semanticSummary`: What a screen reader hears after the name: the whole they split.
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: What a press and a drag on the rows do.

## `NeumorphicShapeMark`

Three shapes that tell kinds apart without a colour.

`NeumorphicShapeMark(shape, …)`

- `NeumorphicMarkShape shape`: The shape.
- `double size = 10`: The width and height.

Has to be true: `size > 0`.

## `NeumorphicMonogram`

Initials on a raised cap: a person.

`NeumorphicMonogram(initials, …)`

- `String initials`: The initials.
- `double size = 36`: The width and height.
- `bool led = false`: Whether it has an LED, such as for a person who is online.

Has to be true: `size > 0`.

## `NeumorphicLed`

A small lit point: this is on.

`NeumorphicLed(…)`

- `double size = 8`: The width and height.

Has to be true: `size > 0`.

## Its pieces

`NeumorphicMarkShape`: `solid`, `ring`, `half`

`NeumorphicShare(label, figure, share)`: A row of a `NeumorphicShareBars`.

- `String label`: The label.
- `String figure`: The value as a text.
- `double share`: Its share of the whole, from 0 to 1.

`NeumorphicStat(…)`: A number in a `NeumorphicStats`.

- `required Widget label`: What the number is.
- `required Widget value`: The number, usually a `Text`.
- `Widget? unit`: The unit after the number.

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`
