# Swap: `Fluent2Swap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showFluent2Toast`](toast.md) for an answer that needs more words, or an Undo.
- [`Fluent2Counter`](counter.md) for a number that goes up and down.
- [`Fluent2StatusGlyph`](work-mark.md) for the state of a piece of work.

## How it is made

`Fluent2Swap<T>(…)`

- `required T value`: The current value; a new one starts the change.
- `required RawSwapBuilder<T> builder`: Builds the widget for a value.
- `AlignmentGeometry? alignment`: Where the widgets are while the size changes; when null, where the old one was.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ButtonAppearance`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});
  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text('Ada Moreau, ceramics'),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => setState(() => following = !following),
            child: Fluent2Swap(
              value: following,
              builder: (context, following) =>
                  Text(following ? 'Following' : 'Follow'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
