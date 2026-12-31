# Empty state: `LedgerEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`LedgerErrorState`](status-view.md) when something went wrong.
- [`LedgerSkeleton`](skeleton.md) while the content is loading.

## How it is made

`LedgerEmptyState(…)`

- `required Widget title`: What isn't there.
- `Widget? titleItalic`: A word after `title`, in italics.
- `Widget? body`: More about it.
- `LedgerSeal? seal`: A stamp at the top.
- `Widget? actionLabel`: The label of the button; null shows none.
- `Widget? actionIcon`: The icon of the button.
- `VoidCallback? onActionPressed`: Called when the button is pressed.
- `Key? actionKey`: The key of the button.

## Its pieces

`LedgerSeal(…)`: A stamp with three lines of text, such as for a goal that is reached.

- `required Widget kicker`: The first line.
- `required Widget value`: The line in the middle, which is the largest.
- `required Widget foot`: The last line.
- `LedgerSealTone tone = LedgerSealTone.success`: What it means, which sets its colour.
- `LedgerSealSize size = LedgerSealSize.regular`: Its size.
- `LedgerStamp? stamp`: Its outline, colour and wear; null takes `LedgerMarks.stamp` of the theme.

Used with it: [`LedgerButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                LedgerButton(
                  Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : LedgerEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onActionPressed: () => setState(() => added = true),
            ),
    ),
  );
}
```
