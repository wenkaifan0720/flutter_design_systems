# Swap in Gloss

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/gloss.md) for an answer that needs more words, or an Undo.
- [Counter](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/gloss.md) for a number that goes up and down.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/gloss.md) for the state of a piece of work.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Follow a maker

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossButton.filled(
            onPressed: () => setState(() => following = !following),
            child: GlossSwap(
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
  const GlossApp(
    home: Center(child: FollowMaker()),
  ),
);
```

## Parameters

- `value`: What is shown; changing it plays the transition.
- `builder`: Builds the widget for a value.
- `alignment`: Where both stand while the size changes; where the old one stood when null.

API: [GlossSwap](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSwap-class.html)

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
