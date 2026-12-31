# Empty state: `HyperStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`HyperSkeleton`](skeleton.md) while the content is loading.

## How it is made

`HyperStatusView(…)`

- `required Widget title`: What happened, in a short sentence.
- `Widget? message`: More text below the title.
- `Widget? icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `HyperTone tone = HyperTone.neutral`: What kind of message it is.
- `List<Widget> actions = const []`: The buttons, the main one first.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`HyperIcon(icon, …)`: Shows a `HyperIconData` in the size and colour of the `IconTheme`.

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

`HyperTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`HyperButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
                HyperButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HyperStatusView(
              icon: const HyperIcon(HyperIcons.folder),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HyperButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
