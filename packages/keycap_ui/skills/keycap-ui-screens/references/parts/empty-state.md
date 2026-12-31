# Empty state: `KeycapEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`KeycapStatusView`](status-view.md) when something went wrong.
- [`KeycapSkeleton`](skeleton.md) while the content is loading.

## How it is made

`KeycapEmptyState(…)`

- `required Widget title`: The title.
- `Widget? message`: The text below the title.
- `Widget? icon`: The icon; null shows an empty tray.
- `Widget? action`: A button below the text.

Used with it: [`KeycapButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
                KeycapButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : KeycapEmptyState(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              action: KeycapButton(
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}
```
