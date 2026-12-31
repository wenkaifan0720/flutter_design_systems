# Command palette: `StudioCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`StudioMenuBar`](menu-bar.md) for showing which commands there are.
- [`StudioSearchField`](search-field.md) for finding an item in a list.

## How it is made

`StudioCommandPalette(…)`

- `required List<StudioCommand> commands`: The commands, in order.
- `ValueChanged<StudioCommand>? onSelected`: Called with the command the user chose.
- `String? hint`: The text in the empty search field; null uses `StudioLocalizations.commandPaletteHintText`, "Type a command or search".
- `String? emptyText`: The text of the list when nothing matches; null says "No commands match" in the user's language.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`StudioCommand(…)`: A command of a `StudioCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it stands below.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The keyboard shortcut to show at the end.
- `List<String> keywords = const []`: Other words that find it too.

Used with it: [`StudioButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton(
        Text('Commands'),
        onPressed: () => showStudioCommandPalette(
          context,
          commands: [
            StudioCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StudioCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
