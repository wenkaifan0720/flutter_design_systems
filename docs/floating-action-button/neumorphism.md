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

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
