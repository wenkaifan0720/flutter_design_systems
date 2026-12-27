# Count badge in Northern Lights

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/northern_lights.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/northern_lights.md) for a figure that matters by itself.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Read messages

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AuroraButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `label`: The number or word to show. Null shows a small dot.
- `child`: The widget the badge sits on, at its top corner.
- `tone`: The kind of message: neutral, success, warning or danger.
- `semanticLabel`: What a screen reader says for the badge.
- `active`: Whether something is going on now. An active badge lights up.

API: [AuroraBadge](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
