# Empty state: `PixelStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`PixelSkeleton`](skeleton.md) while the content is loading.

## How it is made

`PixelStatusView(…)`

- `required Widget title`: The title.
- `Widget? message`: What to do about it.
- `PixelIconData? icon`: The icon; that of the `tone` when null.
- `PixelTone? tone`: What it means, which gives the icon its colour; null for grey.
- `List<Widget> actions = const []`: The buttons, in order.
- `bool compact = false`: Whether it is smaller, such as for a card.

## Its pieces

`PixelTone`: `info`, `success`, `warning`, `danger`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
                const PixelGapY(6),
                PixelButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : PixelStatusView(
              icon: PixelIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                PixelButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
