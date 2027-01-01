# Menu bar: `RetroDesktopMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`RetroDesktopMenuAnchor`](menu.md) for the commands of one thing.
- [`RetroDesktopToolbar`](toolbar.md) for the few tools people need all the time.

## How it is made

`RetroDesktopMenuBar(…)`

- `required List<RawMenuEntry> menus`: The menus.
- `String? semanticLabel`: The name for a screen reader; null takes one in the app's language.
- `Widget? leading`: What is before the menus, such as the app's logo.
- `Widget? trailing`: What is at the end, such as a button.

## Its pieces

`RawMenuEntry(…)`: An item of a menu: a command, a submenu with `children`, or a line between items.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `Object? data`: Anything else your builder needs to draw it.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? accessKey`: The letter that chooses it at once while its menu is open, such as "N" for New.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.

Has to be true: `accessKey == null || accessKey.length == 1`.

`RawMenuEntry.divider(…)`: A line between items. Without `label`, `onPressed`, `children`, `shortcut`, `checked`, `data`, `isDestructiveAction`, `labelWidget`, `leading`, `accessKey`, `isRadio`.

Used with it: [`RetroDesktopSurface`](page.md).

## Run an editing command

Open Edit and choose Mark reviewed. Open Edit again and choose Clear review to make it a draft again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopMenuBar(
            menus: [
              RawMenuEntry(
                label: 'Edit',
                children: [
                  RawMenuEntry(
                    label: 'Mark reviewed',
                    onPressed: () => setState(() => reviewed = true),
                  ),
                  RawMenuEntry(
                    label: 'Clear review',
                    onPressed: () => setState(() => reviewed = false),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(reviewed ? 'Reviewed' : 'Draft'),
        ],
      ),
    ),
  );
}
```
