# Swap in Streamline

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/streamline.md) for an answer that needs more words, or an Undo.
- [Counter](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/streamline.md) for a number that goes up and down.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/streamline.md) for the state of a piece of work.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Follow a maker

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineButton.primary(
            onPressed: () => setState(() => following = !following),
            child: StreamlineSwap(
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

void main() => runApp(
  const StreamlineApp(
    home: Center(child: FollowMaker()),
  ),
);
```

## Parameters

- `value`: What it shows now. A new value changes what stands here.
- `builder`: Builds what a value looks like.
- `alignment`: Where the old and the new meet while the size changes.

API: [StreamlineSwap](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineSwap-class.html)

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
