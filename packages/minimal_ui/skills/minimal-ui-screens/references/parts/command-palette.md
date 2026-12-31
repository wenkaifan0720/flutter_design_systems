# Command palette: `MinimalCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`MinimalMenuBar`](menu-bar.md) for showing which commands there are.
- [`MinimalSearchField`](search-field.md) for finding an item in a list.

## How it is made

`MinimalCommand(…)`

- `required List<MinimalCommandItem> actions`: The commands.
- `ValueChanged<MinimalCommandItem>? onSelected`: Called with the chosen command.
- `String? hintText`: Shown while the search field is empty; `MinimalLocalizations.commandHint` when null.
- `String initialQuery = ''`: The text in the search field at first.
- `bool autofocus = true`: Whether the search field takes the focus when it first appears.
- `FocusNode? focusNode`: The focus node of the search field; null creates one.
- `Widget? emptyTitle`: Shown when nothing is found; `MinimalLocalizations.noMatchingCommands` when null.

`MinimalCommand.show(context, …)` gives `Future<MinimalCommandItem?>`: Opens the palette over the app.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<MinimalCommandItem> actions`: The commands.
- `String? title`: `title` is its name for a screen reader.
- `String? subtitle`: `subtitle` is a text above the search field.
- `String? hintText`: Shown while the search field is empty; `MinimalLocalizations.commandHint` when null.
- `Widget? emptyTitle`: Shown when nothing is found; `MinimalLocalizations.noMatchingCommands` when null.

## Its pieces

`MinimalCommandItem(label, …)`: A command in a `MinimalCommand`.

- `String label`: The label.
- `Widget? icon`: An icon before the label.
- `String? group`: The heading it is listed under.
- `String? detail`: A second text after the label, such as an id.
- `String? shortcut`: The keys of its shortcut with spaces between them, such as `'⌘ K'`.
- `List<String> keywords = const <String>[]`: More words the search finds it by.
- `VoidCallback? onSelected`: Called when it is chosen; null disables it.

Used with it: [`MinimalButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('Commands'),
        onPressed: () => MinimalCommand.show(
          context,
          actions: [
            MinimalCommandItem(
              'Review note',
              onSelected: () => setState(() => reviewed = true),
            ),
            MinimalCommandItem(
              'Reset note',
              onSelected: () => setState(() => reviewed = false),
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
