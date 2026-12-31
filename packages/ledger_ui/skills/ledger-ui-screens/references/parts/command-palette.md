# Command palette: `LedgerCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`LedgerSearchField`](search-field.md) for finding an item in a list.

## How it is made

`LedgerCommandPalette(…)`

- `required List<RawCommand> commands`: The commands.
- `ValueChanged<LedgerCommand>? onSelected`: Called with the chosen command, in place of its own action; null runs that.
- `String? hintText`: Shown while it is empty; null takes `LedgerLocalizations.commandHint`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`LedgerCommandPalette.show(context, …)` gives `Future<void>`: Opens a palette of `commands` over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<RawCommand> commands`: The commands.
- `String? hint`: `hint` is shown while nothing is typed; null takes a text in the app's language.

Used with it: [`LedgerButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton(
        Text('Commands'),
        onPressed: () => LedgerCommandPalette.show(
          context,
          commands: [
            LedgerCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            LedgerCommand(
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
