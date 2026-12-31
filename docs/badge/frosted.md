# Count badge in Frosted Glass

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/frosted.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/frosted.md) for a figure that matters by itself.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read messages

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        const SizedBox(height: 12),
        FrostedBadge(unread, label: '$unread unread messages'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number; null for the dot.
- `max`: The highest number that is written.
- `label`: What a screen reader reads with the child; null reads the number.
- `child`: What it is on; null for a badge on its own.

API: [FrostedBadge](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
