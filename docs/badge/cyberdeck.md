# Count badge in Cyberdeck

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cyberdeck.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cyberdeck.md) for a figure that matters by itself.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read messages

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckBadge(count: unread),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: Numeric count to display.
- `label`: Optional custom short text overriding `count`.
- `tone`: Semantic color tone.
- `style`: Overrides, over `CyberdeckThemeData.tagStyle`.

API: [CyberdeckBadge](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
