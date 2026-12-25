# Command palette: `FrostedCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`FrostedMenuBar`](menu-bar.md) for showing which commands there are.
- [`FrostedSearchField`](search-field.md) for finding an item in a list.

## How it is made

`FrostedCommand(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<RawCommand>? onSelected`: Called with the command run (as well as its own `onPressed`).
- `String? hintText`: Prompt in the search field.
- `double width = 520`: The palette's width.
- `double maxHeight = 360`: The tallest the matches stand before they scroll.
- `String? labelText`: What a screen reader calls the palette.

`FrostedCommand.show(context, …)` gives `Future<void>`: Raises a palette of `commands` over the whole app, a third of the way down, over the scrim; running a command closes it and runs it.

- `BuildContext context`
- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `String? hintText`: Prompt in the search field.

Used with it: [`FrostedButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedButton(
        onPressed: () => FrostedCommand.show(
          context,
          commands: [
            RawCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            RawCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
