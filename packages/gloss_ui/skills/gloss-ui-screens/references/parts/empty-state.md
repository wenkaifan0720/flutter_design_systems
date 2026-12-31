# Empty state: `GlossStateView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`GlossSkeleton`](skeleton.md) while the content is loading.

## How it is made

`GlossStateView(…)`

- `required GlossState state`: The state.
- `required Widget title`: What it means.
- `Widget? message`: More about it.
- `Widget? icon`: The icon; the state's when null.
- `List<Widget> actions = const []`: Buttons, the main one first.

## Its pieces

`GlossState`: `empty`, `error`, `loading`, `success`

Used with it: [`GlossButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
                GlossButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : GlossStateView(
              state: GlossState.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                GlossButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
```
