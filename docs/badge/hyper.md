# Count badge in HyperOS

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hyper.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md) for a figure that matters by itself.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read messages

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        HyperBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `label`: The number or word to show. Null shows a small dot.
- `child`: The widget the badge sits on, at its top corner.
- `tone`: The kind of message: `accent` for something new, success, warning or danger. A neutral badge is red.
- `semanticLabel`: What a screen reader says for the badge.
- `style`: The background, the text style and the corners of the badge.

API: [HyperBadge](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
