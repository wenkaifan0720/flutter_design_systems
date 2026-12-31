# Empty state: `NothingStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`NothingSkeleton`](skeleton.md) while the content is loading.

## How it is made

`NothingStatusView(…)`

- `required Widget title`: What happened, in a short sentence.
- `Widget? message`: More text below the title.
- `Widget? icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `Widget? picture`: A `NothingDotPicture` in place of the icon.
- `NothingTone tone = NothingTone.neutral`: What kind of message it is.
- `List<Widget> actions = const []`: The buttons, the main one first.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md), [`NothingIcon`](icons-and-pictures.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
                NothingButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : NothingStatusView(
              icon: const NothingIcon(NothingIcons.folder),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                NothingButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
