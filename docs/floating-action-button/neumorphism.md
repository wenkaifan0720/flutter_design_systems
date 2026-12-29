# Floating action button in Neumorphism

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/neumorphism.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/neumorphism.md) for an action on the page itself, such as saving it.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Create a note

Not in Neumorphism: a button floating over the page would stack one raised part on others; give the page's main action its own place instead, at the end of its column, the foot of the screen or the side bar

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
