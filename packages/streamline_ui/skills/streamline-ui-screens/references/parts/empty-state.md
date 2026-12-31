# Empty state: `StreamlineStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`StreamlineSkeleton`](skeleton.md) while the content is loading.

## How it is made

`StreamlineStatusView(…)`

- `required Widget title`: What happened, in short.
- `Widget? message`: More about it, and what to do.
- `Widget? icon`: The icon; null uses the one of `tone`, or none without a `tone`.
- `StreamlineTone? tone`: What the status means, which gives the icon its colour; null uses the soft text colour.
- `List<Widget> actions = const []`: Buttons below the text.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`StreamlineTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`StreamlineButton`](button.md), [`StreamlineIcon`](instruments.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
                StreamlineButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : StreamlineStatusView(
              icon: const StreamlineIcon(StreamlineIcons.book),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                StreamlineButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
