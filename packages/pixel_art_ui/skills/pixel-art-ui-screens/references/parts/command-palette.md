# Command palette: `PixelCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`PixelMenuBar`](menu-bar.md) for showing which commands there are.
- [`PixelSearchField`](search-field.md) for finding an item in a list.

## How it is made

`PixelCommandPalette(…)`

- `required List<PixelCommand> commands`: The commands.
- `ValueChanged<PixelCommand>? onSelected`: Called with the command the user chose, in place of its own `PixelCommand.onPressed`.
- `String? hintText`: Shown while the field is empty; "Search" in the app's language when null.
- `String? emptyText`: The text when nothing matches; "No results" in the app's language when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelCommand(…)`: A command of a `PixelCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the command is chosen; null disables it.
- `String? group`: The heading above it, shared by the commands of a group.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The keyboard shortcut to show at the end.
- `List<String> keywords = const []`: Other words that find it.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});

  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelButton(
        onPressed: () => showPixelCommandPalette(
          context,
          commands: [
            PixelCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PixelCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const PixelGapY(6),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
