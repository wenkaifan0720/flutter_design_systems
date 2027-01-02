# Empty state: `Win95StatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`Win95Skeleton`](skeleton.md) while the content is loading.

## How it is made

`Win95StatusView(…)`

- `Widget? picture`: The picture above the title, usually a `Win95Picture`, which is twice as large here with a finger; null for none.
- `required Widget title`: What happened, in short.
- `Widget? message`: More text below the title.
- `List<Widget> actions = const []`: The buttons, one below the other, the main one first.

Used with it: [`Win95Button`](button.md), [`Win95Picture`](page.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
                Win95Button(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : Win95StatusView(
              picture: const Win95Picture(Win95Pictures.inbox),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                Win95Button(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
