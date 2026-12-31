# Command palette: `ComicCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`ComicMenuBar`](menu-bar.md) for showing which commands there are.
- [`ComicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`ComicCommand(…)`

- `required List<RawCommand> commands`: The commands, in the order they have before a search.
- `String? hintText`: The hint in the field; `ComicLocalizations.searchCommands` when null.
- `String? semanticLabel`: The name for a screen reader; ui_core's when null.
- `ValueChanged<RawCommand>? onRun`: Called with the chosen command, in place of its own `onPressed`.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node of the search field; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `double maxHeight = 320`: The most height of the list.

Used with it: [`ComicButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButton(
        child: Text('Commands'),
        onPressed: () => showComicCommand(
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
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
