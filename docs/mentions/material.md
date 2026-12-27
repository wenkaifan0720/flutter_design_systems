# Mentions in Material (Flutter)

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/material.md) to choose one value from a list.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material.md) to choose several.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material.md) for commands anywhere in the app.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Mention a teammate

Material has no mentions.

## Shared behaviour

- **Keyboard and focus.** The caret stays in the field. The arrow keys move through the list, Enter or Tab chooses, and Escape closes it for this word.
- **Editing.** A mention is one piece: one Backspace deletes it, and the caret never stops inside it.
- **Screen readers.** The list says how many choices there are, and each one is read as the arrow keys reach it.
- **Direction and type.** The list opens at the line of the caret, on the side the text comes from, and above the line when there is no room below.
