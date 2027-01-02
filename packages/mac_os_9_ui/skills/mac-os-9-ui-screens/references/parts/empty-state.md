# Empty state: `MacOs9StatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`MacOs9Skeleton`](skeleton.md) while the content is loading.

## How it is made

`MacOs9StatusView(…)`

- `Widget? picture`: The picture above the title, of any size; null for none.
- `required Widget title`: What happened, in short.
- `Widget? message`: More text below the title.
- `List<Widget> actions = const []`: The buttons, one below the other, the main one first.

Used with it: [`MacOs9Button`](button.md), [`MacOs9Icon`](page.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
                MacOs9Button(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : MacOs9StatusView(
              picture: const MacOs9Icon(MacOs9Icons.inbox),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                MacOs9Button(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
