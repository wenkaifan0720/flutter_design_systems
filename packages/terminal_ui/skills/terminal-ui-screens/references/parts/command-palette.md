# Command palette: `TermCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`TermMenuBar`](menu-bar.md) for showing which commands there are.
- [`TermTextField`](search-field.md) for finding an item in a list.

## How it is made

`TermCommandPalette(…)`

- `required List<RawCommand> commands`: The commands, in the order they have before anything is typed.
- `ValueChanged<RawCommand>? onSelected`: Called with the command that is chosen; null calls its own `RawCommand.onPressed`.
- `String? hintText`: Shown while nothing is typed; null takes `TermLocalizations.commandHint`.
- `String? emptyText`: Shown when nothing is found; null takes `TermLocalizations.noCommandLabel`.
- `String? title`: The title in the frame; null takes `TermLocalizations.commandsLabel`.
- `int maxLines = 10`: The most lines it shows before the list scrolls.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool raised = false`: Whether it has the background and the shadow of something over the page.

Has to be true: `maxLines > 0`.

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

Used with it: [`TermButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton(
        label: Text('Commands'),
        onPressed: () => showTermCommandPalette(
          context: context,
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
