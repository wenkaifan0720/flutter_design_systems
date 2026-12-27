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

- `count`: The number displayed by the badge.
- `max`: The largest count shown before a plus sign is used.
- `label`: The label exposed to a screen reader.
- `child`: Supplies the contents of the component.

API: [FrostedBadge](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
