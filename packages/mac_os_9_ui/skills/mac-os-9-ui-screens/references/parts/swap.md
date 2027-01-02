# Swap: `MacOs9Swap`

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [`showMacOs9Toast`](toast.md) for an answer that needs more words, or an Undo.
- [`MacOs9Counter`](counter.md) for a number that goes up and down.
- [`MacOs9WorkMark`](work-mark.md) for the state of a piece of work.

## How it is made

`MacOs9Swap<T>(…)`

- `required T value`: What `builder` shows.
- `required RawSwapBuilder<T> builder`: Builds the widget for a value.
- `AlignmentGeometry? alignment`: Where the two stand while they change, if one is larger.

Used with it: [`MacOs9Button`](button.md).

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Button(
            onPressed: () => setState(() => following = !following),
            child: MacOs9Swap(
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
