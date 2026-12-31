# Swap in Fluent

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/fluent2.md) for an answer that needs more words, or an Undo.
- [Counter](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/fluent2.md) for a number that goes up and down.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/fluent2.md) for the state of a piece of work.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Follow a maker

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: FollowMaker()),
  ),
);
```

## Parameters

- `value`: The current value; a new one starts the change.
- `builder`: Builds the widget for a value.
- `alignment`: Where the widgets are while the size changes; when null, where the old one was.

API: [Fluent2Swap](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Swap-class.html)

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
