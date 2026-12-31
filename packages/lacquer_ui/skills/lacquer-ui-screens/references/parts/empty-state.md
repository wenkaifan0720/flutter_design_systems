# Empty state: `LacquerStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`LacquerSkeleton`](skeleton.md) while the content is loading.

## How it is made

`LacquerStatusView(…)`

- `required LacquerStatus status`: What it says, which decides its colour and icon.
- `required Widget title`: The title.
- `Widget? message`: A text below the title, such as the reason or what to do.
- `Widget? icon`: The icon; null uses that of the `status`.
- `List<Widget> actions = const []`: The buttons below the text.

## Its pieces

`LacquerStatus`: `empty`, `error`, `loading`, `success`

Used with it: [`LacquerButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
                LacquerButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : LacquerStatusView(
              status: LacquerStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                LacquerButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
