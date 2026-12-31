# Swap: `AntSwap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showAntMessage`](toast.md) for an answer that needs more words, or an Undo.
- [`AntCounter`](counter.md) for a number that goes up and down.
- [`AntWorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`AntSwap<T>(…)`

- `required T value`: The value.
- `required RawSwapBuilder<T> builder`: Builds the content for a value.
- `AlignmentGeometry? alignment`: Where the content is while its size changes; when null, where the old one was.

Used with it: [`AntButton`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntButton(
            onPressed: () => setState(() => following = !following),
            child: AntSwap(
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
