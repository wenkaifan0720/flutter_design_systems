# Command palette: `FrostedCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`FrostedMenuBar`](menu-bar.md) for showing which commands there are.
- [`FrostedSearchField`](search-field.md) for finding an item in a list.

## How it is made

`FrostedCommand(…)`

- `required List<RawCommand> commands`: The commands.
- `ValueChanged<RawCommand>? onSelected`: Called with the command that runs, besides its own `onPressed`.
- `String? hintText`: The hint in the search field; null uses "Type a command or search".
- `double width = 520`: Its width.
- `double maxHeight = 360`: The greatest height of the matches, before they scroll.
- `String? labelText`: Its name for a screen reader.

`FrostedCommand.show(context, …)` gives `Future<void>`: Opens a list of `commands` over the whole app.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<RawCommand> commands`: The commands.
- `String? hintText`: The hint in the search field; null uses "Type a command or search".

## Its pieces

`RawCommand(…)`: A command in a palette.

- `required String label`: Its text, which the palette searches.
- `VoidCallback? onPressed`: Called when it is selected.
- `String? group`: The heading it is listed under; null for none.
- `List<String> keywords = const []`: More words that find it.
- `String? shortcut`: Its keyboard shortcut as text, such as "⌘S".
- `bool enabled = true`: Whether it can be selected.
- `Object? data`: Anything else your builder needs to draw it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.

Used with it: [`FrostedButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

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
