# Resizable panels in Liquid Glass

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/liquid_glass.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for one view at a time.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Resize the panes

Not in Liquid Glass: On a desktop the edge of the sidebar in Liquid Glass’s split view can be dragged (see Navigation drawer). Its other columns keep the system’s widths.

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane is at the reading start, on the right in right-to-left text.
