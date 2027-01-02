# Chart overview in Material 3 Expressive

A chart overview is a small chart of everything, with a window on the part that the charts above it show.

**Use it** for charts that people zoom in, such as a year of days.

**Use instead:**

- [Sparkline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/material_expressive.md) for the direction alone, beside a figure.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material_expressive.md) to choose the days before the data loads.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Look into a year of visits

Not in Material 3 Expressive: only Minimal has it so far.

## Shared behaviour

- **One range.** Charts and overview with the same controller show the same part. Where people point in one of the charts, the others show the same place. Whoever gives a chart a range also gives it an overview or a few spans to choose from like those above, as a finger doesn’t find the way back to everything by itself.
- **Mouse.** In a chart, drag over a part to zoom to it, and double-click for everything. Control or Command with the wheel zooms, and a sideways wheel or a drag on the labels moves the chart. The wheel alone scrolls the page.
- **Touch.** Two fingers zoom. Then one finger moves the chart, and reads it after a short hold. At the end of the data the drag goes on to the page around it.
- **Keyboard and focus.** In a chart + and − zoom, 0 shows everything, and Shift with an arrow key moves it. In the overview the window and its two ends are Tab stops, which the arrow keys move.
- **Height.** The scale fits what is in view. It grows at once as a higher value comes in, and gets smaller when the hand lets go.
- **Screen readers.** A chart is read with the part in view, and has actions to zoom. The window and its two ends are sliders.
- **Direction and type.** In right-to-left text the newest values are on the left, in the charts and below them. The labels on the axes grow with larger text.
