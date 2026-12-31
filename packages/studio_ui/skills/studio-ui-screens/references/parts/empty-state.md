# Empty state: `StudioStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`StudioSkeleton`](skeleton.md) while the content is loading.

## How it is made

`StudioStatusView(…)`

- `required Widget title`: The title.
- `Widget? message`: A text below the title, as the reason or what to do.
- `Widget? icon`: The icon; null uses Studio's own.
- `Widget? actionLabel`: The label of the button.
- `VoidCallback? onAction`: Called when the button is pressed.

`StudioStatusView.error(…)`: A message that something failed.

`StudioStatusView.loading(…)`: A message that something is loading, with a spinner in place of the icon. Without `icon`, `actionLabel`, `onAction`.

Used with it: [`StudioButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:studio_ui/studio_ui.dart';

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
                StudioButton(
                  Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : StudioStatusView(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
