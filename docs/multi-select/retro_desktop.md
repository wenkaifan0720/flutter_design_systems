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

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
