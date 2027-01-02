# Floating action button in Windows 95

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/windows_95.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/windows_95.md) for an action on the page itself, such as saving it.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Create a note

Not in Windows 95: Nothing floats over a page here: its main action is the default button, or a button in the toolbar.

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It is at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
