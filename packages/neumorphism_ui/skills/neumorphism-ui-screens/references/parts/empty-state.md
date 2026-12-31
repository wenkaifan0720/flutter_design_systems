# Empty state: `NeumorphicEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`NeumorphicStatusView`](status-view.md) when something went wrong.
- [`NeumorphicSkeleton`](skeleton.md) while the content is loading.

## How it is made

`NeumorphicEmptyState(…)`

- `required Widget title`: The title.
- `Widget? body`: More text below the title, such as how something gets here.
- `Widget? icon`: An icon for what is empty; null shows a plain mark.

Used with it: [`NeumorphicButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
                NeumorphicButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeumorphicEmptyState(
                  title: Text('No books yet'),
                  body: Text('Books you save will appear here.'),
                ),
                const SizedBox(height: 12),
                NeumorphicButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
```
