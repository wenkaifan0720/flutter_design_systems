# Empty state: `ClayStateView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`ClaySkeleton`](skeleton.md) while the content is loading.

## How it is made

`ClayStateView(…)`

- `required ClayState state`: The state.
- `required Widget title`: The title.
- `Widget? message`: More about it.
- `Widget? icon`: The icon; null uses the one of `state`.
- `List<Widget> actions = const []`: Buttons to go on.

## Its pieces

`ClayState`: `empty`, `error`, `loading`, `success`

Used with it: [`ClayButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:clay_ui/clay_ui.dart';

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
                ClayButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ClayStateView(
              state: ClayState.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                ClayButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
```
