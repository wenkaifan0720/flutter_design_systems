# Floating action button in Frosted Glass

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/frosted.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/frosted.md) for an action on the page itself, such as saving it.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Create a note

Not in Frosted Glass: Frosted Glass's one act stands in the navigation bar's middle (FrostedNavAction) or at the page's foot, never floating over the content.

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
