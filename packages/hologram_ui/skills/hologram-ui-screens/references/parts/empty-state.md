# Empty state: `HologramStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`HologramSkeleton`](skeleton.md) while the content is loading.

## How it is made

`HologramStatusView(…)`

- `required Widget title`: What happened, as a short title.
- `Widget? message`: What the user can do.
- `Widget? icon`: The icon; null uses that of `tone`, or none without one.
- `HologramTone? tone`: The status whose colour the ring and the icon have; null uses the accent colour.
- `List<Widget> actions = const []`: Buttons below the text.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                HologramButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HologramStatusView(
              icon: const Icon(LucideIcons.bookOpen),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HologramButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
