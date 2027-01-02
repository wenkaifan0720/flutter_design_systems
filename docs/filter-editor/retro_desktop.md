# Filter editor in Retro Desktop

A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list.

**Use it** above a list or a table with several facts about each item, where people look for something else each time.

**Use instead:**

- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/retro_desktop.md) for a few filters you know beforehand.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md) for one fact, such as the labels.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md) to find an item by its words.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Filter a task list

Not in Retro Desktop: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.

## Shared behaviour

- **Conditions.** Each has a field, a comparison and a value. It counts as soon as it has all three. For questions such as “due today, or long and in the field guide”, a second form shows the conditions open below each other, with groups of which all or any count.
- **Dates.** “Before Friday” or “this week” stays what it says. Next week it means other days.
- **Keyboard and focus.** The conditions are one Tab stop: the arrow keys go from one to the next, Enter opens one, and Delete or Backspace removes it. In an open condition Tab goes through its three controls, and Escape closes it. When a condition goes, the focus goes to the one after it.
- **Screen readers.** A condition is read as one sentence, and a removed one is announced. How many items are left, your app says, such as in a line above the list.
- **Phones.** A condition opens in a sheet.
- **Motion.** With Reduce Motion an open condition fades in and out, without sliding.
- **Direction and type.** The conditions run from the reading start and wrap onto more lines. The words of a condition stand in the order of the app’s language.
