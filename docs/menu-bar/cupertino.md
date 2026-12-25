# Menu bar in Cupertino (Flutter)

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cupertino.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cupertino.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cupertino.md) for finding a command by its name.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Run an editing command

Cupertino has no menu bar.

## Shared behaviour

- **Keyboard and focus.** Tab to Edit and open its menu. Move to a command, press Enter to run it or Escape to dismiss the menu.
- **Screen readers.** Read the menu name, then the commands available while it is open. The note’s status records the result.
- **Direction and type.** In RTL, inspect where the menu opens relative to Edit. Try both commands with larger text at a phone’s width.
