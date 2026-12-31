# Count badge in Civic

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/civic.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/civic.md) for a figure that matters by itself.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read messages

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicBadge(
        count: unread,
        noun: 'message',
        nouns: 'messages',
        child: const Text('Inbox'),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? null : () => setState(() => unread--),
            child: const Text('Mark one read'),
          ),
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? () => setState(() => unread = 3) : null,
            child: const Text('Reset inbox'),
          ),
        ],
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number.
- `noun`: What is counted, for a screen reader and the number 1, such as "update".
- `nouns`: What is counted, for a screen reader and any other number, such as "updates".
- `child`: The text before the number; null shows the number alone.
- `needsAction`: Whether the user has to do something.
- `maxCount`: The largest number shown; above it, "99+".

API: [CivicBadge](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
