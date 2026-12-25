# Menu bar in Ledger

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ledger.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ledger.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/ledger.md) for finding a command by its name.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Run an editing command

Not in Ledger: The side bar goes between pages and the green act acts on one; a desktop menu bar is the platform's own, above the window.

## Shared behaviour

- **Keyboard and focus.** Tab to Edit and open its menu. Move to a command, press Enter to run it or Escape to dismiss the menu.
- **Screen readers.** Read the menu name, then the commands available while it is open. The note’s status records the result.
- **Direction and type.** In RTL, inspect where the menu opens relative to Edit. Try both commands with larger text at a phone’s width.
