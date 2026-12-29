# Pull to refresh in Neumorphism

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/neumorphism.md) on a desktop, where nobody pulls a page.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Update the board

Not in Neumorphism: its spinner sat over the list's first row, and a pull to refresh that opens a gap at the top of the list isn't built yet

## Shared behaviour

- **Keyboard and focus.** A pull needs a finger or a mouse. Give the page a button that does the same.
- **Screen readers.** The list offers an action named Refresh, and the start and the end of it are read out.
- **Direction and type.** The pull starts at the top in both reading directions.
