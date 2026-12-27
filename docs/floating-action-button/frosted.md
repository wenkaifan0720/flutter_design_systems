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

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
