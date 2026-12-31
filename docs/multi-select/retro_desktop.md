# Multi-select in Retro Desktop

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/retro_desktop.md) for a few filters above a list.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Tag a draft

Not in Retro Desktop: Tags with close boxes inside a field aren't of the period; several choices are check rows in a sunken list.

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
