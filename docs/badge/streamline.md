# Count badge in Streamline

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/streamline.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/streamline.md) for a figure that matters by itself.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read messages

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `label`: The count, printed on an enamel disc in a chrome rim; null shows a lit pilot lamp.
- `child`: What the badge sits on, at its top end corner.
- `tone`: The glass: danger (red) by default, or neutral, info (blue), success (jade) or warning (amber).
- `semanticLabel`: What the badge says to a screen reader.

API: [StreamlineBadge](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
