# Empty state: `WeStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`WeSkeleton`](skeleton.md) while the content is loading.

## How it is made

`WeStatusView(…)`

- `required Widget title`: The title.
- `Widget? message`: A text below the title.
- `Widget? icon`: The icon; that of the `tone` when null.
- `Widget? picture`: A picture instead of the icon.
- `WeTone tone = WeTone.neutral`: Whether it is a success, an error or something else.
- `List<Widget> actions = const []`: The buttons, in order.
- `bool compact = false`: Whether it is smaller, such as for a card.

## Its pieces

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md), [`WeIcon`](page.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
                WeButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : WeStatusView(
              icon: const WeIcon(WeIcons.folder),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                WeButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
