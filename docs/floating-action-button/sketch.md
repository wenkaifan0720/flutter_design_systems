# Floating action button in Sketch

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/sketch.md) for an action on the page itself, such as saving it.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Create a note

Not in Sketch: Sketch floats nothing over its page: a screen’s one main action stays on the page, as the primary button or in the app bar.

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
