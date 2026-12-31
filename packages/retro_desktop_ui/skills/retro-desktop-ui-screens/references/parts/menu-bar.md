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
