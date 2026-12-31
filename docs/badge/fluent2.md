# Count badge in Fluent

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/fluent2.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md) for a figure that matters by itself.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read messages

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Badge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number.
- `semanticLabel`: The name for a screen reader, such as "3 unread messages"; when null the number, or "New" for a dot.
- `child`: What the badge is on; null shows the badge alone.
- `overflowCount`: The largest number shown.
- `showZero`: Whether it is shown for 0.
- `color`: The colour.
- `appearance`: Whether it is `Fluent2BadgeAppearance.filled` or `Fluent2BadgeAppearance.ghost`.
- `size`: The size.
- `shape`: The corners.

API: [Fluent2Badge](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Badge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
