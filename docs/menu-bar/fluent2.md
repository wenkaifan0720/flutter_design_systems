# Menu bar in Fluent 2

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/fluent2.md) for finding a command by its name.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Run an editing command

Not in Fluent 2: Fluent 2's web, iOS and Android kits have no menu bar; its Windows kit has one (WinUI's MenuBar), planned here. Until then a window's commands are its Toolbar and menu buttons (Fluent2Toolbar, Fluent2MenuButton)

## Shared behaviour

- **Keyboard and focus.** Tab to Edit and open its menu. Move to a command, press Enter to run it or Escape to dismiss the menu.
- **Screen readers.** Read the menu name, then the commands available while it is open. The note’s status records the result.
- **Direction and type.** In RTL, inspect where the menu opens relative to Edit. Try both commands with larger text at a phone’s width.
