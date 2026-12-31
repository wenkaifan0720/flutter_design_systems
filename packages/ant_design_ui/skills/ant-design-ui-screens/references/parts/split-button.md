# Split button: `AntCompact`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`AntButton`](button.md) for an action without variants.
- [`AntDropdown`](menu.md) when no variant is wanted more than the others.

## How it is made

`AntCompact(…)`

- `required List<Widget> children`: The controls.

## Its pieces

`AntDropdownItem(…)`

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? icon`: An icon before the label.
- `String? extra`: A grey text at the end, usually the keyboard shortcut.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when the action is chosen.

`AntDropdownItem.header(…)`: A title above some actions. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

Used with it: [`AntButton`](icon-button.md), [`AntDropdown`](menu.md).

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Two buttons joined into one: the second opens the other actions.
      AntCompact(
        children: [
          AntButton(
            onPressed: () => setState(() => result = 'Draft saved'),
            child: const Text('Save'),
          ),
          AntDropdown(
            alignEnd: true,
            semanticLabel: 'Save options',
            items: [
              AntDropdownItem(
                label: 'Save a copy',
                onPressed: () => setState(() => result = 'Copy saved'),
              ),
            ],
            builder: (_, menu) => AntButton.icon(
              icon: const AntIcon(AntIcons.downOutlined),
              semanticLabel: 'Save options',
              onPressed: menu.toggle,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
